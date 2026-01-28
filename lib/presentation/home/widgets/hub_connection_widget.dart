import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:confetti/confetti.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/section_model.dart';
import '../../providers/village_provider.dart';
import 'diagram_painter.dart';

class HubConnectionWidget extends ConsumerStatefulWidget {
  const HubConnectionWidget({Key? key}) : super(key: key);

  @override
  ConsumerState<HubConnectionWidget> createState() =>
      _HubConnectionWidgetState();
}

class _HubConnectionWidgetState extends ConsumerState<HubConnectionWidget>
    with TickerProviderStateMixin {
  late AnimationController _entryController;
  late AnimationController _lineFlowController;

  // TRIPLE CONTROLLERS (Restored)
  late ConfettiController _confettiController1;
  late ConfettiController _confettiController2;
  late ConfettiController _confettiController3;

  // CONFIG STATE
  Path Function(Size)? _currentConfettiShape;
  int _particleCount = 30;
  double _minParticleSize = 15;
  double _maxParticleSize = 30;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..forward();

    _lineFlowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    _confettiController1 = ConfettiController(
      duration: const Duration(milliseconds: 150),
    );
    _confettiController2 = ConfettiController(
      duration: const Duration(milliseconds: 150),
    );
    _confettiController3 = ConfettiController(
      duration: const Duration(milliseconds: 150),
    );

    _currentConfettiShape = _drawStar;
  }

  @override
  void dispose() {
    _entryController.dispose();
    _lineFlowController.dispose();
    _confettiController1.dispose();
    _confettiController2.dispose();
    _confettiController3.dispose();
    super.dispose();
  }

  IconData _getIcon(String title) {
    if (title.contains("Food")) return Icons.restaurant_menu_rounded;
    if (title.contains("Kids")) return Icons.toys_rounded;
    if (title.contains("Entertainment")) return Icons.theater_comedy_rounded;
    if (title.contains("Flight")) return Icons.flight_takeoff_rounded;
    if (title.contains("Family")) return Icons.diversity_3_rounded;
    if (title.contains("Parking")) return Icons.ev_station_rounded;
    return Icons.star_rounded;
  }

  // --- TRIGGER LOGIC ---
  void _triggerConfetti(String title) {
    setState(() {
      _particleCount = 30;
      _minParticleSize = 15;
      _maxParticleSize = 30;

      // ASSIGN CUSTOM ICON SHAPES
      if (title.contains("Family")) {
        _currentConfettiShape = _drawHouse; // House
      } else if (title.contains("Food")) {
        _currentConfettiShape = _drawBurger; // Burger
      } else if (title.contains("Flight")) {
        _currentConfettiShape = _drawPlane; // Paper Plane
      } else if (title.contains("Parking")) {
        _currentConfettiShape = _drawCar; // Car Silhouette
        // PARKING BOOST
        _particleCount = 50;
        _minParticleSize = 25;
        _maxParticleSize = 50;
      } else if (title.contains("Retail")) {
        _currentConfettiShape = _drawDiamond;
      } else if (title.contains("Kids")) {
        _currentConfettiShape = _drawBear; // Teddy Bear
      } else if (title.contains("Entertainment")) {
        _currentConfettiShape = _drawTicket; // Ticket Stub
      } else {
        _currentConfettiShape = _drawStar;
      }
    });

    // TRIPLE BURST SEQUENCE
    _confettiController1.play();

    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _confettiController2.play();
    });

    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) _confettiController3.play();
    });
  }

  // --- CUSTOM SHAPE PAINTERS (ICONS) ---

  // 1. CAR (Parking)
  Path _drawCar(Size size) {
    final path = Path();
    final w = size.width;
    final h = size.height;
    // Bottom chassis
    path.addRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, h * 0.5, w, h * 0.3),
        const Radius.circular(2),
      ),
    );
    // Cabin
    path.addRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.2, h * 0.2, w * 0.6, h * 0.4),
        const Radius.circular(2),
      ),
    );
    // Wheels (Simulated)
    path.addOval(Rect.fromLTWH(w * 0.15, h * 0.7, w * 0.2, h * 0.2));
    path.addOval(Rect.fromLTWH(w * 0.65, h * 0.7, w * 0.2, h * 0.2));
    return path;
  }

  // 2. BURGER (Food)
  Path _drawBurger(Size size) {
    final path = Path();
    final w = size.width;
    final h = size.height;
    // Top Bun
    path.addArc(Rect.fromLTWH(0, 0, w, h * 0.5), pi, pi);
    // Patty
    path.addRect(Rect.fromLTWH(0, h * 0.55, w, h * 0.15));
    // Bottom Bun
    path.addRect(Rect.fromLTWH(0, h * 0.75, w, h * 0.2));
    return path;
  }

  // 3. PLANE (Flight)
  Path _drawPlane(Size size) {
    final path = Path();
    path.moveTo(size.width * 0.5, 0); // Tip
    path.lineTo(size.width, size.height); // Right wing
    path.lineTo(size.width * 0.5, size.height * 0.8); // Notch
    path.lineTo(0, size.height); // Left wing
    path.close();
    return path;
  }

  // 4. HOUSE (Family)
  Path _drawHouse(Size size) {
    final path = Path();
    path.moveTo(size.width * 0.5, 0); // Roof peak
    path.lineTo(size.width, size.height * 0.4); // Right roof
    path.lineTo(size.width * 0.8, size.height * 0.4); // Right wall start
    path.lineTo(size.width * 0.8, size.height); // Right wall down
    path.lineTo(size.width * 0.2, size.height); // Floor
    path.lineTo(size.width * 0.2, size.height * 0.4); // Left wall up
    path.lineTo(0, size.height * 0.4); // Left roof
    path.close();
    return path;
  }

  // 5. TEDDY BEAR (Kids)
  Path _drawBear(Size size) {
    final path = Path();
    final w = size.width;
    final h = size.height;
    // Ears
    path.addOval(Rect.fromLTWH(0, 0, w * 0.35, h * 0.35));
    path.addOval(Rect.fromLTWH(w * 0.65, 0, w * 0.35, h * 0.35));
    // Face
    path.addOval(Rect.fromLTWH(w * 0.1, h * 0.2, w * 0.8, h * 0.8));
    return path;
  }

  // 6. TICKET (Entertainment)
  Path _drawTicket(Size size) {
    final path = Path();
    final w = size.width;
    final h = size.height;
    path.moveTo(0, 0);
    path.lineTo(w, 0);
    path.lineTo(w, h);
    path.lineTo(0, h);
    path.close();
    // Cutouts
    path.addOval(Rect.fromLTWH(-w * 0.1, h * 0.4, w * 0.3, h * 0.2));
    path.addOval(Rect.fromLTWH(w * 0.8, h * 0.4, w * 0.3, h * 0.2));
    path.fillType = PathFillType.evenOdd; // Makes cutouts transparent
    return path;
  }

  Path _drawStar(Size size) {
    double degToRad(double deg) => deg * (pi / 180.0);
    const numberOfPoints = 5;
    final halfWidth = size.width / 2;
    final externalRadius = halfWidth;
    final internalRadius = halfWidth / 2.5;
    final degreesPerStep = degToRad(360 / numberOfPoints);
    final halfDegreesPerStep = degreesPerStep / 2;
    final path = Path();
    final fullAngle = degToRad(360);
    path.moveTo(size.width, halfWidth);
    for (double step = 0; step < fullAngle; step += degreesPerStep) {
      path.lineTo(
        halfWidth + externalRadius * cos(step),
        halfWidth + externalRadius * sin(step),
      );
      path.lineTo(
        halfWidth + internalRadius * cos(step + halfDegreesPerStep),
        halfWidth + internalRadius * sin(step + halfDegreesPerStep),
      );
    }
    path.close();
    return path;
  }

  Path _drawDiamond(Size size) {
    final path = Path();
    path.moveTo(size.width / 2, 0);
    path.lineTo(size.width, size.height / 2);
    path.lineTo(size.width / 2, size.height);
    path.lineTo(0, size.height / 2);
    path.close();
    return path;
  }

  @override
  Widget build(BuildContext context) {
    final sections = ref.watch(villageSectionsProvider);
    final size = MediaQuery.of(context).size;
    final double centerX = size.width / 2;
    final double centerY = 180.0;

    // PERFECT HEXAGON OFFSETS
    final List<Offset> offsets = [
      const Offset(0, -125),
      const Offset(108, -62),
      const Offset(108, 62),
      const Offset(-108, 62),
      const Offset(-108, -62),
      const Offset(0, 125),
    ];

    final List<Offset> satellitePositions = [];
    for (int i = 0; i < sections.length; i++) {
      if (i < offsets.length) {
        satellitePositions.add(
          Offset(centerX + offsets[i].dx, centerY + offsets[i].dy),
        );
      }
    }

    return SizedBox(
      height: 380,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // 1. LINES
          AnimatedBuilder(
            animation: Listenable.merge([
              _entryController,
              _lineFlowController,
            ]),
            builder: (context, child) {
              return CustomPaint(
                size: Size(size.width, 380),
                painter: DiagramLinesPainter(
                  centerOffset: Offset(centerX, centerY),
                  satelliteOffsets: satellitePositions,
                  lineColor: AppColors.primaryBlue.withOpacity(0.6),
                  progress: _entryController.value,
                  pulseValue: _lineFlowController.value,
                ),
              );
            },
          ),

          // 2. CENTER HUB
          Positioned(
            left: centerX - 45,
            top: centerY - 45,
            child: _buildCenterNode(),
          ),

          // 3. SATELLITE NODES
          ...List.generate(sections.length, (index) {
            final pos = satellitePositions[index];
            return Positioned(
              left: pos.dx - 50,
              top: pos.dy - 30,
              child: SizedBox(
                width: 100,
                child: Column(
                  children: [
                    _buildDramaticNode(
                      context,
                      sections[index],
                      _getIcon(sections[index].titleEn),
                    ),
                  ],
                ),
              ),
            );
          }),

          // 4. CONFETTI LAYERS (TRIPLE CANNONS)

          // CANNON 1
          Positioned(
            top: centerY - 100,
            left: centerX,
            child: ConfettiWidget(
              key: ValueKey("confetti1-$_particleCount"),
              confettiController: _confettiController1,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [
                AppColors.primaryOrange,
                AppColors.primaryBlue,
                AppColors.primaryPink,
                Colors.green,
                Colors.amber,
                Colors.purple,
                Colors.cyanAccent,
              ],
              createParticlePath: _currentConfettiShape ?? _drawStar,
              gravity: 0.25,
              numberOfParticles: _particleCount,
              emissionFrequency: 0.05,
              minimumSize: Size(_minParticleSize, _minParticleSize),
              maximumSize: Size(_maxParticleSize, _maxParticleSize),
            ),
          ),

          // CANNON 2
          Positioned(
            top: centerY - 100,
            left: centerX,
            child: ConfettiWidget(
              key: ValueKey("confetti2-$_particleCount"),
              confettiController: _confettiController2,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [
                AppColors.primaryOrange,
                AppColors.primaryBlue,
                AppColors.primaryPink,
                Colors.green,
                Colors.amber,
                Colors.purple,
                Colors.cyanAccent,
              ],
              createParticlePath: _currentConfettiShape ?? _drawStar,
              gravity: 0.3,
              numberOfParticles: _particleCount,
              emissionFrequency: 0.05,
              minimumSize: Size(_minParticleSize, _minParticleSize),
              maximumSize: Size(_maxParticleSize, _maxParticleSize),
            ),
          ),

          // CANNON 3
          Positioned(
            top: centerY - 100,
            left: centerX,
            child: ConfettiWidget(
              key: ValueKey("confetti3-$_particleCount"),
              confettiController: _confettiController3,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [
                AppColors.primaryOrange,
                AppColors.primaryBlue,
                AppColors.primaryPink,
                Colors.green,
                Colors.amber,
                Colors.purple,
                Colors.cyanAccent,
              ],
              createParticlePath: _currentConfettiShape ?? _drawStar,
              gravity: 0.35,
              numberOfParticles: _particleCount,
              emissionFrequency: 0.05,
              minimumSize: Size(_minParticleSize, _minParticleSize),
              maximumSize: Size(_maxParticleSize, _maxParticleSize),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCenterNode() {
    return Container(
      width: 90,
      height: 90,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 4),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryOrange.withOpacity(0.3),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(2.0),
        child: ClipOval(
          child: Image.asset('assets/logo-placeholder.jpg', fit: BoxFit.cover),
        ),
      ),
    );
  }

  Widget _buildDramaticNode(
    BuildContext context,
    VillageSection section,
    IconData icon,
  ) {
    if (section.type == SectionType.food) {
      return GestureDetector(
        onTap: () => context.go('/food'),
        child: Column(
          children: [
            _buildCategoryVisual(
              scale: 1.0,
              color: section.themeColor,
              icon: icon,
            ),
            const SizedBox(height: 6),
            _buildLabel(section.titleEn, false),
          ],
        ),
      );
    }

    return GestureDetector(
      onTap: () {
        if (section.isLocked) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("${section.titleEn} is coming soon!"),
              duration: const Duration(seconds: 1),
              backgroundColor: Colors.grey[800],
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Welcome to ${section.titleEn}!"),
              backgroundColor: section.themeColor,
              duration: const Duration(seconds: 1),
            ),
          );
        }
      },
      child: TweenAnimationBuilder<double>(
        key: ValueKey(section.isLocked),
        tween: Tween(begin: section.isLocked ? 0.0 : 0.0, end: 1.0),
        duration: const Duration(milliseconds: 1200),
        onEnd: () {
          if (!section.isLocked) {
            _triggerConfetti(section.titleEn);
          }
        },
        builder: (context, rawValue, child) {
          final double value = rawValue.clamp(0.0, 1.0);

          if (section.isLocked) {
            final scale = Curves.bounceOut.transform(value);
            return Column(
              children: [
                _buildLockVisual(
                  scale: scale,
                  shakeOffset: 0,
                  color: Colors.grey[300]!,
                  icon: Icons.lock,
                ),
                const SizedBox(height: 6),
                _buildLabel(section.titleEn, true),
              ],
            );
          } else {
            if (value < 0.4) {
              final growProgress = value / 0.4;
              return Column(
                children: [
                  _buildLockVisual(
                    scale: 1.0 + (0.3 * growProgress),
                    shakeOffset: 0,
                    color: Colors.grey[400]!,
                    icon: Icons.lock,
                  ),
                  const SizedBox(height: 6),
                  _buildLabel(section.titleEn, true),
                ],
              );
            } else if (value < 0.7) {
              final shakeIntensity = (sin(value * 50) * 6);
              return Column(
                children: [
                  _buildLockVisual(
                    scale: 1.3,
                    shakeOffset: shakeIntensity,
                    color: Colors.grey[600]!,
                    icon: Icons.lock_clock,
                  ),
                  const SizedBox(height: 6),
                  _buildLabel(section.titleEn, true),
                ],
              );
            } else {
              final revealProgress = ((value - 0.7) / 0.3).clamp(0.0, 1.0);
              final scale = Curves.elasticOut.transform(revealProgress);
              return Column(
                children: [
                  _buildCategoryVisual(
                    scale: scale,
                    color: section.themeColor,
                    icon: icon,
                  ),
                  const SizedBox(height: 6),
                  _buildLabel(section.titleEn, false),
                ],
              );
            }
          }
        },
      ),
    );
  }

  Widget _buildLockVisual({
    required double scale,
    required double shakeOffset,
    required Color color,
    required IconData icon,
  }) {
    return Transform.translate(
      offset: Offset(shakeOffset, 0),
      child: Transform.scale(
        scale: scale,
        child: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: Colors.grey[200],
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 5)],
          ),
          child: Icon(icon, color: color, size: 26),
        ),
      ),
    );
  }

  Widget _buildCategoryVisual({
    required double scale,
    required Color color,
    required IconData icon,
  }) {
    return Transform.scale(
      scale: scale,
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color.withOpacity(0.8), color],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.4),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: 26),
      ),
    );
  }

  Widget _buildLabel(String text, bool isGrey) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white, width: 1),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.bold,
          color: isGrey ? Colors.grey : AppColors.darkBlue,
        ),
      ),
    );
  }
}
