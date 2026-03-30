import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/services/firestore_service.dart';
import '../../../core/services/auth_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final AuthService _authService = AuthService();
  final FirestoreService _firestore = FirestoreService();

  @override
  void initState() {
    super.initState();
    _navigate();
  }

  Future<void> _navigate() async {
    final user = _authService.currentUser;

    await Future.delayed(const Duration(seconds: 1));

    if (user == null) {
      if (mounted) context.go('/login');
      return;
    }

    final userData = await _firestore.getUser(user.uid);

    if (!mounted) return;

    if (userData == null) {
      context.go('/login');
      return;
    }

    if (userData.role == 'doctor') {
      context.go('/doctor');
    } else {
      context.go('/patient');
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}