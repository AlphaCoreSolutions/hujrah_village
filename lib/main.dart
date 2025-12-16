import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hujrah_village/presentation/f_and_b/screens/food_screens.dart';
import 'package:hujrah_village/presentation/home/screens/home_screen.dart';
import 'package:hujrah_village/presentation/home/screens/splash_screen.dart';
import 'core/theme/app_colors.dart';

void main() {
  runApp(const ProviderScope(child: HujrahVillageApp()));
}

final GoRouter _router = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
    GoRoute(
      path: '/',
      name: 'home',
      pageBuilder: (context, state) {
        return CustomTransitionPage(
          key: state.pageKey,
          child:
              const HomeScreen(), // Note: Make sure this is your correct Home/Food screen
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            // FIX: Zoom Out + Fade In Transition
            // This masks layout calculation lag better than simple fade
            return FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.95, end: 1.0).animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ),
                ),
                child: child,
              ),
            );
          },
          transitionDuration: const Duration(milliseconds: 800),
        );
      },
      routes: [
        GoRoute(
          path: 'food',
          name: 'food',
          builder: (context, state) => const FoodHomeScreen(),
        ),
        GoRoute(
          path: 'kids',
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text("Kids Area"))),
        ),
      ],
    ),
  ],
);

class HujrahVillageApp extends StatelessWidget {
  const HujrahVillageApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Hujrah Village',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Open Sans',
        primaryColor: AppColors.primaryBlue,
        scaffoldBackgroundColor: Colors.grey[50],
        useMaterial3: true,
      ),
      routerConfig: _router,
    );
  }
}
