import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/supabase_config.dart';

enum UserRole { student, teacher }

/// Logged-in user. [identifier] is the value the user typed at login;
/// [lrn] and [email] are the identifiers stored on the student record.
class AppUser {
  final String id;
  final String name;
  final UserRole role;
  final String? lrn;
  final String? email;
  final String identifier;

  AppUser({
    required this.id,
    required this.name,
    required this.role,
    this.lrn,
    this.email,
    required this.identifier,
  });

  /// Backwards-compatible alias used by the older screens.
  String get emailOrLrn => identifier;
}

/// Result wrapper so callers can show a specific error message.
class AuthResult {
  final AppUser? user;
  final String? error;

  AuthResult._({this.user, this.error});

  factory AuthResult.success(AppUser user) => AuthResult._(user: user);
  factory AuthResult.failure(String error) => AuthResult._(error: error);

  bool get isSuccess => user != null;
}

/// Backend-backed authentication service.
///
/// Students are rows in the `students` table and may log in with either their
/// LRN or their Gmail address. Teachers authenticate through Supabase Auth.
class AuthService {
  static final SupabaseClient _client = Supabase.instance.client;

  static const String _activeStudentKey = 'active_student_id';
  static const String _studentCachePrefix = 'cached_student_';

  AppUser? _currentUser;
  AppUser? get currentUser => _currentUser;

  // ---------------------------------------------------------------------------
  // Session restore / cache
  // ---------------------------------------------------------------------------

  /// Restores a previously cached student session, or the Supabase teacher
  /// session. Call once from `main()` before `runApp`.
  Future<AppUser?> restoreSession() async {
    final supabaseUser = _client.auth.currentUser;
    if (supabaseUser != null) {
      final data = await _client
          .from('teachers')
          .select()
          .eq('id', supabaseUser.id)
          .maybeSingle();
      _currentUser = AppUser(
        id: supabaseUser.id,
        name: data?['full_name'] as String? ?? supabaseUser.email ?? 'Teacher',
        role: UserRole.teacher,
        email: supabaseUser.email,
        identifier: supabaseUser.email ?? '',
      );
      return _currentUser;
    }

    final prefs = await SharedPreferences.getInstance();
    final cachedId = prefs.getString(_activeStudentKey);
    if (cachedId == null) return null;

    final raw = prefs.getString('$_studentCachePrefix$cachedId');
    if (raw == null) return null;

    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      _currentUser = AppUser(
        id: map['id'] as String,
        name: map['full_name'] as String? ?? 'Student',
        role: UserRole.student,
        lrn: map['lrn'] as String?,
        email: map['email'] as String?,
        identifier: (map['lrn'] as String?) ?? (map['email'] as String?) ?? '',
      );
    } catch (_) {
      return null;
    }
    return _currentUser;
  }

  Future<void> _cacheStudent(Map<String, dynamic> row) async {
    final prefs = await SharedPreferences.getInstance();
    final id = row['id'] as String;
    await prefs.setString('$_studentCachePrefix$id', jsonEncode(row));
    await prefs.setString(_activeStudentKey, id);
  }

  // ---------------------------------------------------------------------------
  // Student login — LRN **or** Gmail
  // ---------------------------------------------------------------------------

  /// Looks up a student by LRN first, then by Gmail. The plaintext password
  /// is compared on the matching row. Falls back to the offline cache when the
  /// network call fails.
  Future<AuthResult> studentLogin(String identifier, String password) async {
    final input = identifier.trim();
    if (input.isEmpty) {
      return AuthResult.failure('Please enter your LRN or Gmail');
    }

    Map<String, dynamic>? row;
    try {
      row = await _findStudentByIdentifier(input);
    } catch (_) {
      row = await _findCachedStudentByIdentifier(input);
      if (row == null) {
        return AuthResult.failure(
            'No internet connection and no cached account found.');
      }
    }

    if (row == null) {
      return AuthResult.failure('Invalid LRN/Gmail or password.');
    }

    if ((row['password'] as String?) != password) {
      return AuthResult.failure('Invalid LRN/Gmail or password.');
    }

    final user = AppUser(
      id: row['id'] as String,
      name: row['full_name'] as String? ?? 'Student',
      role: UserRole.student,
      lrn: row['lrn'] as String?,
      email: row['email'] as String?,
      identifier: input,
    );
    _currentUser = user;
    await _cacheStudent(row);
    return AuthResult.success(user);
  }

  Future<Map<String, dynamic>?> _findStudentByIdentifier(String input) async {
    // Try LRN first.
    var row = await _client
        .from('students')
        .select()
        .eq('lrn', input)
        .maybeSingle();
    if (row != null) return row;

    // Then Gmail/email.
    row = await _client
        .from('students')
        .select()
        .eq('email', input.toLowerCase())
        .maybeSingle();
    return row;
  }

  Future<Map<String, dynamic>?> _findCachedStudentByIdentifier(
      String input) async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where((k) => k.startsWith(_studentCachePrefix));
    for (final key in keys) {
      final raw = prefs.getString(key);
      if (raw == null) continue;
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        final lrn = map['lrn'] as String?;
        final email = map['email'] as String?;
        if (lrn == input ||
            (email != null && email.toLowerCase() == input.toLowerCase())) {
          return map;
        }
      } catch (_) {
        // Ignore malformed cache entries.
      }
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // Teacher login / registration
  // ---------------------------------------------------------------------------

  Future<AuthResult> teacherLogin(String email, String password) async {
    try {
      await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      final authUser = _client.auth.currentUser;
      if (authUser == null) {
        return AuthResult.failure('Invalid email or password.');
      }

      final data = await _client
          .from('teachers')
          .select()
          .eq('id', authUser.id)
          .maybeSingle();

      final user = AppUser(
        id: authUser.id,
        name: data?['full_name'] as String? ??
            authUser.email ??
            'Teacher',
        role: UserRole.teacher,
        email: authUser.email,
        identifier: authUser.email ?? email.trim(),
      );
      _currentUser = user;
      return AuthResult.success(user);
    } on AuthException catch (e) {
      return AuthResult.failure(_friendlyAuthError(e.message));
    } catch (_) {
      return AuthResult.failure('Unable to sign in. Check your connection.');
    }
  }

  Future<AuthResult> registerTeacher({
    required String fullName,
    required String email,
    required String password,
    String schoolName = 'East Bunawan Central Elementary',
    String section = 'Grade 6',
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email.trim(),
        password: password,
      );
      final authUser = response.user;
      if (authUser == null) {
        return AuthResult.failure('Could not create the account.');
      }

      await _client.from('teachers').insert({
        'id': authUser.id,
        'email': email.trim(),
        'full_name': fullName.trim(),
        'school_name': schoolName,
        'section': section,
      });

      final user = AppUser(
        id: authUser.id,
        name: fullName.trim(),
        role: UserRole.teacher,
        email: email.trim(),
        identifier: email.trim(),
      );
      _currentUser = user;
      return AuthResult.success(user);
    } on AuthException catch (e) {
      return AuthResult.failure(_friendlyAuthError(e.message));
    } catch (e) {
      return AuthResult.failure(e.toString());
    }
  }

  String _friendlyAuthError(String message) {
    final lower = message.toLowerCase();
    if (lower.contains('email not confirmed')) {
      return 'Please confirm your email before signing in.';
    }
    if (lower.contains('duplicate') || lower.contains('already registered')) {
      return 'An account with this email already exists.';
    }
    if (lower.contains('invalid login credentials')) {
      return 'Invalid email or password.';
    }
    if (lower.contains('weak password')) {
      return 'Password is too weak. Use at least 6 characters.';
    }
    if (lower.contains('example') || lower.contains('test')) {
      return 'Please use a real email address.';
    }
    return message;
  }

  // ---------------------------------------------------------------------------
  // Teacher creates a student (LRN and/or Gmail — at least one is required)
  // ---------------------------------------------------------------------------

  /// Creates a student row. Either [lrn] or [email] must be provided; the
  /// other is optional. Returns an error string on failure, null on success.
  Future<String?> createStudent({
    required String fullName,
    String? lrn,
    String? email,
    required String password,
    String? teacherId,
    String section = 'Grade 6',
  }) async {
    final normalizedLrn = lrn?.trim();
    final normalizedEmail = email?.trim().toLowerCase();

    if (normalizedLrn == null || normalizedLrn.isEmpty) {
      if (normalizedEmail == null || normalizedEmail.isEmpty) {
        return 'Provide an LRN or a Gmail address (at least one is required).';
      }
    }
    if (normalizedLrn != null &&
        normalizedLrn.isNotEmpty &&
        !RegExp(r'^\d{12}$').hasMatch(normalizedLrn)) {
      return 'LRN must be exactly 12 digits.';
    }
    if (normalizedEmail != null &&
        normalizedEmail.isNotEmpty &&
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(normalizedEmail)) {
      return 'Enter a valid Gmail address.';
    }
    if (password.length < 6) {
      return 'Password must be at least 6 characters.';
    }

    final ownerId = teacherId ?? _client.auth.currentUser?.id;
    if (ownerId == null) {
      return 'Teacher session not found. Please sign in again.';
    }

    // Duplicate checks for whichever identifiers were supplied.
    if (normalizedLrn != null && normalizedLrn.isNotEmpty) {
      final existing = await _client
          .from('students')
          .select('id')
          .eq('lrn', normalizedLrn)
          .maybeSingle();
      if (existing != null) {
        return 'A student with this LRN already exists.';
      }
    }
    if (normalizedEmail != null && normalizedEmail.isNotEmpty) {
      final existing = await _client
          .from('students')
          .select('id')
          .eq('email', normalizedEmail)
          .maybeSingle();
      if (existing != null) {
        return 'A student with this Gmail already exists.';
      }
    }

    try {
      await _client.from('students').insert({
        'teacher_id': ownerId,
        'lrn': (normalizedLrn == null || normalizedLrn.isEmpty)
            ? null
            : normalizedLrn,
        'email': (normalizedEmail == null || normalizedEmail.isEmpty)
            ? null
            : normalizedEmail,
        'full_name': fullName.trim(),
        'password': password,
        'grade_level': 'Grade 6',
        'section': section,
        'total_xp': 0,
        'current_rank': 'Scholar',
      });
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  /// Returns the students owned by the currently signed-in teacher.
  Future<List<Map<String, dynamic>>> fetchStudents() async {
    final teacherId = _client.auth.currentUser?.id;
    if (teacherId == null) return [];
    final rows = await _client
        .from('students')
        .select()
        .eq('teacher_id', teacherId)
        .order('full_name');
    return List<Map<String, dynamic>>.from(rows as List);
  }

  Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_activeStudentKey);
    await _client.auth.signOut();
  }

  /// Initializes Supabase. Must be called before [AuthService] is used.
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      publishableKey: SupabaseConfig.publishableKey,
    );
  }
}
