import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import 'admin/admin_dashboard.dart';
import 'chair/chair_dashboard.dart';
import 'dean/dean_dashboard.dart';
import 'faculty/dashboard_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).user;

    // Dispatch based on role
    // Assuming backend returns roles like: 'admin', 'dean', 'program_chair', 'faculty'
    // User model has a helper 'role' getter that returns the first role.

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    switch (user.role) {
      case 'admin':
        return const AdminDashboardScreen();
      case 'dean':
        return const DeanDashboardScreen();
      case 'program_chair':
        return const ChairDashboardScreen();
      case 'faculty':
      default:
        return const FacultyDashboardScreen();
    }
  }
}
