import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/login_screen.dart';
import 'screens/register_teacher_screen.dart';
import 'screens/student_home_screen.dart';
import 'screens/teacher_dashboard_screen.dart';
import 'services/auth_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AuthService.initialize();

  final authService = AuthService();
  final restoredUser = await authService.restoreSession();

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  String initialRoute = '/login';
  if (restoredUser != null) {
    initialRoute = restoredUser.role == UserRole.teacher
        ? '/teacher-dashboard'
        : '/student-home';
  }

  runApp(SmartSparkApp(initialRoute: initialRoute));
}

class SmartSparkApp extends StatelessWidget {
  final String initialRoute;

  const SmartSparkApp({super.key, this.initialRoute = '/login'});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SmartSpark',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      initialRoute: initialRoute,
      routes: {
        '/login': (context) => const LoginScreen(),
        '/register-teacher': (context) => const RegisterTeacherScreen(),
        '/student-home': (context) => const StudentHomeScreen(),
        '/teacher-dashboard': (context) => const TeacherDashboardScreen(),
      },
    );
  }
}
