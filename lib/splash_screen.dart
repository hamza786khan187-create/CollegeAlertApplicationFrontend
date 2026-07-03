import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import "package:college_alert_application/login_screen.dart";
import "package:college_alert_application/custom_ widgets/app_theme.dart";
import "package:college_alert_application/home_screen.dart";
import "package:college_alert_application/auth/auth_provider.dart";

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final auth = context.read<AuthProvider>();
    await auth.loadSession();
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => auth.isLoggedIn ? const HomeScreen() : const LoginScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.red, AppColors.darkRed],
                ),
                boxShadow: [
                  BoxShadow(color: AppColors.red.withValues(alpha: 0.5), blurRadius: 30, spreadRadius: 2),
                ],
              ),
              child: const Icon(Icons.school, color: Colors.white, size: 56),
            ),
            const SizedBox(height: 24),
            const Text(
              'College Alert',
              style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold, letterSpacing: 0.5),
            ),
            const SizedBox(height: 6),
            const Text(
              'Never miss a campus event',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 40),
            const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(color: AppColors.red, strokeWidth: 3),
            ),
          ],
        ),
      ),
    );
  }
}