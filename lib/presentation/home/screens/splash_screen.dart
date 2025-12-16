import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../providers/food_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _mainController;
  late AnimationController _pulseController;
  late AnimationController _exitController;

  late Animation<double> _logoScale;
  late Animation<double> _logoSlide;
  late Animation<double> _textOpacity;
  late Animation<Offset> _textSlide;

  late Animation<double> _logoExitScale;
  late Animation<double> _logoExitOpacity;
  late Animation<Offset> _textExitSlide;
  late Animation<double> _textExitOpacity;

  late Animation<Color?> _backgroundColor;

  // Timing constants
  static const int _entranceDurationMs = 2000;
  static const int _holdTimeMs = 1000;
  static const int _exitDurationMs = 800;
  static const int _totalViewingTimeMs = _entranceDurationMs + _holdTimeMs;

  // FIX: Navigation Trigger Time (0.75 * 800ms = 600ms into the exit animation)
  static const int _navigationDelayFromExitStartMs = 600;

  @override
  void initState() {
    super.initState();

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );

    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: _entranceDurationMs),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    _exitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: _exitDurationMs),
    );

    // --- ENTRANCE ---
    _logoSlide = Tween<double>(begin: -150.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.6, curve: Curves.bounceOut),
      ),
    );

    _logoScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.5, curve: Curves.elasticOut),
      ),
    );

    _textSlide = Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _mainController,
            curve: const Interval(0.5, 1.0, curve: Curves.easeOutCubic),
          ),
        );

    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.5, 0.8, curve: Curves.easeIn),
      ),
    );

    // --- EXIT ---
    _logoExitScale = Tween<double>(begin: 1.0, end: 30.0).animate(
      CurvedAnimation(parent: _exitController, curve: Curves.easeInExpo),
    );

    _logoExitOpacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _exitController, curve: const Interval(0.0, 0.3)),
    );

    _textExitSlide =
        Tween<Offset>(begin: Offset.zero, end: const Offset(0, 1.0)).animate(
          CurvedAnimation(parent: _exitController, curve: Curves.easeInCubic),
        );

    _textExitOpacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _exitController, curve: const Interval(0.0, 0.5)),
    );

    // Color Shift (0.5 to 1.0 = 400ms duration)
    _backgroundColor =
        ColorTween(
          begin: AppColors.darkBlue,
          end: const Color(0xFFF2F2F7),
        ).animate(
          CurvedAnimation(
            parent: _exitController,
            curve: const Interval(0.5, 1.0, curve: Curves.easeOut),
          ),
        );

    _mainController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _preCacheAssets();
    });

    // Start Exit Sequence at 3.0s
    Timer(const Duration(milliseconds: _totalViewingTimeMs), () {
      if (mounted) {
        _exitController.forward();

        // Status Bar switch aligns with the navigation moment
        // (0.75 * 800ms = 600ms delay)
        Future.delayed(
          const Duration(milliseconds: _navigationDelayFromExitStartMs),
          () {
            if (mounted) {
              SystemChrome.setSystemUIOverlayStyle(
                const SystemUiOverlayStyle(
                  statusBarColor: Colors.transparent,
                  statusBarIconBrightness: Brightness.dark,
                ),
              );
            }
          },
        );
      }
    });

    // FIX: Navigate halfway through the color shift (3000ms + 600ms = 3600ms)
    Timer(
      const Duration(
        milliseconds: _totalViewingTimeMs + _navigationDelayFromExitStartMs,
      ),
      () {
        if (mounted) context.go('/');
      },
    );
  }

  void _preCacheAssets() {
    final repo = ref.read(foodRepositoryProvider);
    for (var promo in repo.promos) {
      precacheImage(NetworkImage(promo.imageUrl), context);
    }
    for (int i = 0; i < 5 && i < repo.allVendors.length; i++) {
      precacheImage(NetworkImage(repo.allVendors[i].imageUrl), context);
    }
  }

  @override
  void dispose() {
    _mainController.dispose();
    _pulseController.dispose();
    _exitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final maxDimension = screenSize.longestSide * 2;

    return AnimatedBuilder(
      animation: _exitController,
      builder: (context, child) {
        return Scaffold(backgroundColor: _backgroundColor.value, body: child);
      },
      child: Stack(
        children: [
          FadeTransition(
            opacity: _textExitOpacity,
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.6,
                  colors: [
                    AppColors.primaryBlue.withOpacity(0.2),
                    AppColors.darkBlue,
                  ],
                ),
              ),
            ),
          ),

          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    // A. The Pulse Animation
                    FadeTransition(
                      opacity: _textExitOpacity,
                      child: AnimatedBuilder(
                        animation: _pulseController,
                        builder: (context, child) {
                          return SizedBox(
                            width: 10,
                            height: 10,
                            child: OverflowBox(
                              maxWidth: maxDimension,
                              maxHeight: maxDimension,
                              child: CustomPaint(
                                painter: VillagePulsePainter(
                                  _pulseController.value,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    // B. The Logo
                    FadeTransition(
                      opacity: _logoExitOpacity,
                      child: ScaleTransition(
                        scale: _logoExitScale,
                        child: AnimatedBuilder(
                          animation: _mainController,
                          builder: (context, child) {
                            return Transform.translate(
                              offset: Offset(0, _logoSlide.value),
                              child: Transform.scale(
                                scale: _logoScale.value,
                                child: Container(
                                  width: 150,
                                  height: 150,
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.primaryOrange
                                            .withOpacity(0.6),
                                        blurRadius: 40,
                                        spreadRadius: 2,
                                      ),
                                    ],
                                  ),
                                  child: Image.asset(
                                    'assets/Hujrah-village.jpeg',
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 40),

                // --- TEXT & SLOGAN ---
                FadeTransition(
                  opacity: _textExitOpacity,
                  child: SlideTransition(
                    position: _textExitSlide,
                    child: SlideTransition(
                      position: _textSlide,
                      child: FadeTransition(
                        opacity: _textOpacity,
                        child: Column(
                          children: [
                            const Text(
                              "HUJRAH",
                              style: TextStyle(
                                fontFamily: 'Open Sans',
                                fontSize: 38,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: 5,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 30,
                                  height: 1,
                                  color: AppColors.primaryOrange,
                                ),
                                const SizedBox(width: 10),
                                const Text(
                                  "VILLAGE",
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.white70,
                                    letterSpacing: 3,
                                    fontWeight: FontWeight.w300,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Container(
                                  width: 30,
                                  height: 1,
                                  color: AppColors.primaryPink,
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            const Text(
                              "Your Gateway to Connection",
                              style: TextStyle(
                                fontFamily: 'Open Sans',
                                fontSize: 14,
                                color: Colors.white54,
                                fontStyle: FontStyle.italic,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --- PULSE PAINTER ---
class VillagePulsePainter extends CustomPainter {
  final double progress;
  VillagePulsePainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    // Center is now (size.width/2, size.height/2) of the OverflowBox
    final center = Offset(size.width / 2, size.height / 2);

    _drawRing(canvas, center, progress, AppColors.primaryOrange, 0.0);
    _drawRing(canvas, center, progress, AppColors.primaryPink, 0.25);
    _drawRing(canvas, center, progress, AppColors.primaryBlue, 0.5);
  }

  void _drawRing(
    Canvas canvas,
    Offset center,
    double animationValue,
    Color color,
    double delay,
  ) {
    double localProgress = (animationValue - delay);
    if (localProgress < 0) localProgress += 1.0;

    // Rings expand much larger now to cover screen
    final double radius = 60 + (localProgress * 400);
    // Fade out faster towards the end
    final double opacity = (1.0 - (localProgress * 1.2)).clamp(0.0, 1.0);

    final paint = Paint()
      ..color = color.withOpacity(opacity * 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1 + (localProgress * 10);

    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant VillagePulsePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
