// lib/core/routes/app_router.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/charger_model.dart';
import '../../data/models/booking_model.dart';
import '../../presentation/screens/auth/login_screen.dart';
import '../../presentation/screens/auth/otp_screen.dart';
import '../../presentation/screens/map/map_screen.dart';
import '../../presentation/screens/charger/charger_detail_screen.dart';
import '../../presentation/screens/booking/booking_screen.dart';
import '../../presentation/screens/payment/payment_screen.dart';
import '../../presentation/screens/session/charging_session_screen.dart';
import '../../presentation/screens/history/booking_history_screen.dart';
import '../../presentation/screens/host/host_dashboard_screen.dart';
import '../../presentation/screens/host/list_charger_screen.dart';
import '../../presentation/screens/shell/main_shell.dart';
import '../../presentation/providers/auth_provider.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  // authStateProvider is now a plain Provider<UserModel?> — no Firebase stream
  final currentUser = ref.watch(authStateProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/login',
    redirect: (context, state) {
      final isLoggedIn = currentUser != null;
      final isAuthRoute = state.matchedLocation.startsWith('/login') ||
          state.matchedLocation.startsWith('/otp');

      if (!isLoggedIn && !isAuthRoute) return '/login';
      if (isLoggedIn && isAuthRoute) return '/map';
      return null;
    },
    routes: [
      // Auth routes
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/otp',
        builder: (context, state) {
          final phone = state.extra as String? ?? '';
          return OtpScreen(phone: phone);
        },
      ),

      // Main shell with bottom nav
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: '/map',
            builder: (context, state) => const MapScreen(),
          ),
          GoRoute(
            path: '/history',
            builder: (context, state) => const BookingHistoryScreen(),
          ),
          GoRoute(
            path: '/host',
            builder: (context, state) => const HostDashboardScreen(),
          ),
        ],
      ),

      // Detail routes (full screen, no bottom nav)
      GoRoute(
        path: '/charger/:id',
        builder: (context, state) {
          final charger = state.extra as ChargerModel;
          return ChargerDetailScreen(charger: charger);
        },
      ),
      GoRoute(
        path: '/booking',
        builder: (context, state) {
          final charger = state.extra as ChargerModel;
          return BookingScreen(charger: charger);
        },
      ),
      GoRoute(
        path: '/payment',
        builder: (context, state) {
          final booking = state.extra as BookingModel;
          return PaymentScreen(booking: booking);
        },
      ),
      GoRoute(
        path: '/session',
        builder: (context, state) {
          final booking = state.extra as BookingModel;
          return ChargingSessionScreen(booking: booking);
        },
      ),
      GoRoute(
        path: '/list-charger',
        builder: (context, state) => const ListChargerScreen(),
      ),
    ],
  );
});
