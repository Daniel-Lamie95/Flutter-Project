import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/company_register_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/role_selection_screen.dart';
import '../features/auth/student_register_screen.dart';
import '../features/auth/welcome_screen.dart';
import '../features/company/company_home_screen.dart';
import '../features/home/student_home_screen.dart';

class LaunchPathApp extends StatelessWidget {
  const LaunchPathApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LaunchPath',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      initialRoute: '/',
      routes: {
        '/': (context) => const WelcomeScreen(),
        '/login': (context) => const LoginScreen(),
        '/role-selection': (context) => const RoleSelectionScreen(),
        '/register-student': (context) => const StudentRegisterScreen(),
        '/register-company': (context) => const CompanyRegisterScreen(),
        '/student-home': (context) {
          final name = ModalRoute.of(context)?.settings.arguments as String?;
          return StudentHomeScreen(
            studentName: (name != null && name.isNotEmpty) ? name : 'Mina',
          );
        },
        '/company-home': (context) {
          final args =
              ModalRoute.of(context)?.settings.arguments as Map<String, String>?;
          return CompanyHomeScreen(
            companyName: (args?['name']?.isNotEmpty ?? false)
                ? args!['name']!
                : 'Google',
            location: (args?['location']?.isNotEmpty ?? false)
                ? args!['location']!
                : 'Mountain View, CA, USA',
          );
        },
      },
    );
  }
}
