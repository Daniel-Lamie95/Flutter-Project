import 'package:flutter/material.dart';
import 'screens/company_register_screen.dart';
import 'screens/login_screen.dart';
import 'screens/role_selection_screen.dart';
import 'screens/student_home_screen.dart';
import 'screens/student_register_screen.dart';
import 'screens/welcome_screen.dart';
import 'theme.dart';

void main() {
  runApp(const InternMapApp());
}

class InternMapApp extends StatelessWidget {
  const InternMapApp({super.key});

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
      },
    );
  }
}
