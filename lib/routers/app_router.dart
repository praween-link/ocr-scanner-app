import 'package:go_router/go_router.dart';
import '../features/scanner/screens/scanner_home_screen.dart';
import '../features/scanner/screens/scanner_result_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      name: 'home',
      builder: (context, state) => const ScannerHomeScreen(),
    ),
    GoRoute(
      path: '/result',
      name: 'result',
      builder: (context, state) {
        final params = state.extra as Map<String, dynamic>? ?? {};
        return ScannerResultScreen(
          imagePath: params['imagePath'] as String?,
          isCard: params['isCard'] as bool? ?? true,
        );
      },
    ),
  ],
);
