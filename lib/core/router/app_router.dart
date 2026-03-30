import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Screens (we will create next step)
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/auth/screens/splash_screen.dart';
import '../../features/patient/screens/patient_main_screen.dart';
import '../../features/doctor/screens/doctor_dashboard.dart';

class AppRouter {
  static final _auth = FirebaseAuth.instance;

  static final GoRouter router = GoRouter(
    refreshListenable: GoRouterRefreshStream(
      FirebaseAuth.instance.authStateChanges(),
    ),
    initialLocation: '/',
    debugLogDiagnostics: true,
    observers: [NavigatorObserverWithLogging()],

    routes: [
      GoRoute(path: '/', builder: (context, state) => const SplashScreen()),

      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),

      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),

      GoRoute(
        path: '/patient',
        builder: (context, state) => const PatientMainScreen(),
      ),

      GoRoute(
        path: '/doctor',
        builder: (context, state) => const DoctorDashboard(),
      ),

      GoRoute(
        path: '/book-appointment',
        builder: (context, state) {
          final doctor = state.extra as UserModel;
          return BookingScreen(doctor: doctor);
        },
      ),
    ],

    redirect: (context, state) {
      final user = FirebaseAuth.instance.currentUser;

      final isLoggedIn = user != null;

      final isLoginRoute = state.matchedLocation == '/login';
      final isRegisterRoute = state.matchedLocation == '/register';

      print("📍 Current Route: ${state.uri}");

      // ❌ NOT LOGGED IN → go to login
      if (!isLoggedIn && !isLoginRoute && !isRegisterRoute) {
        return '/login';
      }

      // ✅ LOGGED IN → prevent going back to login/register
      if (isLoggedIn && (isLoginRoute || isRegisterRoute)) {
        return '/patient'; // 🔥 IMPORTANT (not '/')
      }

      return null;
    },
  );
}

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

class NavigatorObserverWithLogging extends NavigatorObserver {
  @override
  void didPush(Route route, Route? previousRoute) {
    print("➡️ PUSH: ${route.settings.name ?? route.settings}");
  }

  @override
  void didPop(Route route, Route? previousRoute) {
    print("⬅️ POP: ${previousRoute?.settings.name ?? previousRoute}");
  }

  @override
  void didReplace({Route? newRoute, Route? oldRoute}) {
    print("🔄 REPLACE: ${newRoute?.settings.name ?? newRoute}");
  }
}
