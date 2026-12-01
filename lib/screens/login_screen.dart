import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();
  bool _isLoading = false;
  bool _obscurePassword = true;
  UserRole _selectedRole = UserRole.student;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool get _isStudent => _selectedRole == UserRole.student;

  String? _validateIdentifier(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return _isStudent
          ? 'Please enter your LRN or Gmail'
          : 'Please enter your email';
    }
    if (_isStudent) {
      final isLrn = RegExp(r'^\d{12}$').hasMatch(text) ||
          RegExp(r'^LRN-\d{4}-\d{4}$', caseSensitive: false).hasMatch(text);
      final isEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text);
      if (!isLrn && !isEmail) {
        return 'Use your 12-digit LRN or Gmail address';
      }
    } else if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final identifier = _identifierController.text.trim();
    final password = _passwordController.text;

    final result = _isStudent
        ? await _authService.studentLogin(identifier, password)
        : await _authService.teacherLogin(identifier, password);

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result.isSuccess) {
      Navigator.pushReplacementNamed(
        context,
        _isStudent ? '/student-home' : '/teacher-dashboard',
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.error ?? 'Login failed'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('bg1.jpg'),
            fit: BoxFit.cover,
            opacity: 1.0, // Full 100% opacity for true original image colors
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // SmartSpark Logo Image
                  Image.asset(
                    'smartspark_logo.png',
                    height: 110,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return const Text(
                        'SMART SPARK',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w900,
                          fontStyle: FontStyle.italic,
                          letterSpacing: 2.0,
                          color: Color(0xFFFFD700),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'LEVEL UP YOUR LITERACY',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2.5,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Main Arcade Card (Purple Theme)
                  Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(maxWidth: 420),
                    padding: const EdgeInsets.all(24.0),
                    decoration: BoxDecoration(
                      color: const Color(0xFF21113D).withOpacity(0.92),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: const Color(0xFFB5179E), // Vibrant purple border
                        width: 2.0,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFB5179E).withOpacity(0.4),
                          blurRadius: 22,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Role Segment Selection
                          SegmentedButton<UserRole>(
                            style: ButtonStyle(
                              backgroundColor: WidgetStateProperty.resolveWith((states) {
                                if (states.contains(WidgetState.selected)) {
                                  return const Color(0xFFB5179E); // Neon magenta/purple
                                }
                                return const Color(0xFF2C154C);
                              }),
                              foregroundColor: WidgetStateProperty.resolveWith((states) {
                                if (states.contains(WidgetState.selected)) {
                                  return Colors.white;
                                }
                                return Colors.white70;
                              }),
                            ),
                            segments: const [
                              ButtonSegment(
                                value: UserRole.student,
                                label: Text('STUDENT', style: TextStyle(fontWeight: FontWeight.bold)),
                                icon: Icon(Icons.school),
                              ),
                              ButtonSegment(
                                value: UserRole.teacher,
                                label: Text('TEACHER', style: TextStyle(fontWeight: FontWeight.bold)),
                                icon: Icon(Icons.work),
                              ),
                            ],
                            selected: {_selectedRole},
                            onSelectionChanged: (Set<UserRole> newSelection) {
                              setState(() {
                                _selectedRole = newSelection.first;
                                _identifierController.clear();
                              });
                            },
                          ),
                          const SizedBox(height: 20),

                          // LRN / Gmail (student) or Email (teacher)
                          TextFormField(
                            controller: _identifierController,
                            style: const TextStyle(color: Colors.white),
                            keyboardType: _isStudent
                                ? TextInputType.text
                                : TextInputType.emailAddress,
                            decoration: InputDecoration(
                              labelText: _isStudent
                                  ? 'LRN OR GMAIL'
                                  : 'EMAIL',
                              hintText: _isStudent
                                  ? '12-digit LRN or name@gmail.com'
                                  : 'teacher@example.com',
                              hintStyle: const TextStyle(color: Colors.white38),
                              labelStyle: const TextStyle(color: Colors.white70, fontSize: 13, letterSpacing: 1.2),
                              prefixIcon: Icon(
                                _isStudent ? Icons.badge_outlined : Icons.email_outlined,
                                color: const Color(0xFFD800A6),
                              ),
                              filled: true,
                              fillColor: const Color(0xFF2E1650),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: const BorderSide(color: Color(0xFF4A257E)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: const BorderSide(color: Color(0xFFB5179E), width: 2),
                              ),
                            ),
                            validator: _validateIdentifier,
                          ),
                          const SizedBox(height: 16),

                          // Password Field
                          TextFormField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              labelText: 'PASSWORD',
                              labelStyle: const TextStyle(color: Colors.white70, fontSize: 13, letterSpacing: 1.2),
                              prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFFD800A6)),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword ? Icons.visibility : Icons.visibility_off,
                                  color: Colors.white70,
                                ),
                                onPressed: () {
                                  setState(() => _obscurePassword = !_obscurePassword);
                                },
                              ),
                              filled: true,
                              fillColor: const Color(0xFF2E1650),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: const BorderSide(color: Color(0xFF4A257E)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: const BorderSide(color: Color(0xFFB5179E), width: 2),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your password';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 24),

                          // START QUEST Button
                          Container(
                            height: 54,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFFB703), Color(0xFFFB8500)],
                              ),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFFB8500).withOpacity(0.5),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _handleLogin,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: _isLoading
                                  ? const SizedBox(
                                      height: 24,
                                      width: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'START QUEST',
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w900,
                                            fontStyle: FontStyle.italic,
                                            letterSpacing: 1.5,
                                            color: Colors.white,
                                          ),
                                        ),
                                        SizedBox(width: 8),
                                        Icon(Icons.rocket_launch, color: Colors.white),
                                      ],
                                    ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              TextButton(
                                onPressed: () {},
                                child: const Text(
                                  'NEED HELP?',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (!_isStudent)
                            TextButton(
                              onPressed: () {
                                Navigator.pushNamed(context, '/register-teacher');
                              },
                              child: const Text(
                                'CREATE TEACHER ACCOUNT',
                                style: TextStyle(
                                  color: Color(0xFFB5179E),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Bottom Badge / XP Card
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF151936),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: const Color(0xFF38406E)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.stars, color: Color(0xFFFFD700), size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Daily Bonus: +500 XP',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
