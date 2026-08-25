enum UserRole { student, teacher }

class User {
  final String email;
  final String name;
  final UserRole role;

  User({required this.email, required this.name, required this.role});
}

class AuthService {
  // Mock student data
  static final Map<String, Map<String, dynamic>> _mockStudents = {
    'student@example.com': {'password': 'student123', 'name': 'John Student'},
    'jane@example.com': {'password': 'jane123', 'name': 'Jane Smith'},
    'bob@example.com': {'password': 'bob123', 'name': 'Bob Johnson'},
  };

  // Mock teacher data
  static final Map<String, Map<String, dynamic>> _mockTeachers = {
    'teacher@example.com': {'password': 'teacher123', 'name': 'Prof. Williams'},
    'admin@example.com': {'password': 'admin123', 'name': 'Dr. Admin'},
    'instructor@example.com': {'password': 'instructor123', 'name': 'Instructor Lee'},
  };

  User? _currentUser;

  User? get currentUser => _currentUser;

  // Mock login method for students
  Future<User?> studentLogin(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));
    
    if (_mockStudents.containsKey(email) && 
        _mockStudents[email]!['password'] == password) {
      _currentUser = User(
        email: email,
        name: _mockStudents[email]!['name'],
        role: UserRole.student,
      );
      return _currentUser;
    }
    return null;
  }

  // Mock login method for teachers
  Future<User?> teacherLogin(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));
    
    if (_mockTeachers.containsKey(email) && 
        _mockTeachers[email]!['password'] == password) {
      _currentUser = User(
        email: email,
        name: _mockTeachers[email]!['name'],
        role: UserRole.teacher,
      );
      return _currentUser;
    }
    return null;
  }

  // Mock logout method
  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 500));
    _currentUser = null;
  }

  // Mock student registration method
  Future<bool> registerStudent(String email, String password, String name) async {
    await Future.delayed(const Duration(seconds: 1));
    
    if (_mockStudents.containsKey(email)) {
      return false; // Student already exists
    }
    
    _mockStudents[email] = {'password': password, 'name': name};
    return true;
  }

  // Mock teacher registration method
  Future<bool> registerTeacher(String email, String password, String name) async {
    await Future.delayed(const Duration(seconds: 1));
    
    if (_mockTeachers.containsKey(email)) {
      return false; // Teacher already exists
    }
    
    _mockTeachers[email] = {'password': password, 'name': name};
    return true;
  }
}
