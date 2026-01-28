import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hujrah_village/core/theme/app_colors.dart';
import 'package:hujrah_village/presentation/home/widgets/hub_connection_widget.dart';
import 'package:hujrah_village/presentation/home/widgets/village_map.dart';
import '../../providers/village_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with TickerProviderStateMixin {
  late AnimationController _bgRotateController;
  late AnimationController _mapEntryController;
  final ScrollController _scrollController = ScrollController();

  // FIX 1: Future to control when complex UI content is displayed
  late Future<void> _initializationFuture;

  // Keys for Auto-Snap Logic
  final GlobalKey _venuesStartKey = GlobalKey();

  // FIX 2: Delay duration must be sufficient to hide stutter
  static const Duration _buildDelay = Duration(milliseconds: 200);

  @override
  void initState() {
    super.initState();

    // FIX 3: Set Future to delay content build
    // The delay ensures the layout calculations happen during this Future's waiting period.
    _initializationFuture = Future.delayed(_buildDelay);

    // Background Rotation
    _bgRotateController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 60),
    )..repeat();

    // Entry Animation (Triggered after our global build delay)
    _mapEntryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    Future.delayed(
      // Start map animation 1ms after the complex layout is guaranteed to be done (200ms)
      _buildDelay,
      () => _mapEntryController.forward(),
    );
  }

  @override
  void dispose() {
    _bgRotateController.dispose();
    _mapEntryController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // Auto-Snap: If user stops between Map and Venues, gently push them down
  void _handleScrollSnap(ScrollEndNotification notification) {
    if (notification is UserScrollNotification) return;

    final double currentOffset = _scrollController.offset;
    if (currentOffset > 300 && currentOffset < 500) {
      _scrollController.animateTo(
        520,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutCubic,
      );
    }
  }

  // FIX 4: Function containing the entire complex main content
  Widget _buildContent(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Stack(
      children: [
        // 1. PARALLAX BACKGROUND
        AnimatedBuilder(
          animation: _scrollController,
          builder: (context, child) {
            double offset = _scrollController.hasClients
                ? _scrollController.offset
                : 0;
            return Positioned(
              top: offset * -0.2,
              left: 0,
              right: 0,
              height: screenHeight * 5,
              child: Container(
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/pattern_texture.jpeg'),
                    repeat: ImageRepeat.repeat,
                    scale: 1.5,
                    opacity: 0.15,
                  ),
                ),
              ),
            );
          },
        ),

        // 2. PARALLAX LOGO
        AnimatedBuilder(
          animation: Listenable.merge([_scrollController, _bgRotateController]),
          builder: (context, child) {
            double offset = _scrollController.hasClients
                ? _scrollController.offset
                : 0;
            return Positioned(
              top: -100 + (offset * -0.2),
              right: -80,
              child: Transform.rotate(
                angle: _bgRotateController.value * 2 * pi,
                child: Opacity(
                  opacity: 0.10,
                  child: Image.asset(
                    'assets/logo-placeholder.jpg',
                    width: 400,
                    height: 400,
                  ),
                ),
              ),
            );
          },
        ),

        // 3. MAIN CONTENT (Scrollable Area)
        NotificationListener<ScrollEndNotification>(
          onNotification: (notification) {
            _handleScrollSnap(notification);
            return true;
          },
          child: FocusScope(
            node: FocusScopeNode(canRequestFocus: false),
            child: SingleChildScrollView(
              controller: _scrollController,
              physics: const ClampingScrollPhysics(),
              padding: const EdgeInsets.only(top: 80, bottom: 60),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),

                  // --- 1. REACTIVE HUB ---
                  ReactiveScrollItem(
                    controller: _scrollController,
                    fadeStart: 0,
                    fadeEnd: 400,
                    child: const HubConnectionWidget(),
                  ),

                  const SizedBox(height: 10),

                  // --- 2. SMART MAP CARD ---
                  _buildSlideUpSection(
                    controller: _mapEntryController,
                    child: ReactiveScrollItem(
                      controller: _scrollController,
                      fadeStart: 250,
                      fadeEnd: 650,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20.0,
                              vertical: 10.0,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.map_outlined,
                                  color: AppColors.primaryBlue.withOpacity(0.8),
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  "Explore the Village",
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.darkBlue,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const VillageMap(),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  // --- 3. VENUE SECTIONS (3D REVEAL) ---

                  // HEADER
                  Reveal3DScrollItem(
                    controller: _scrollController,
                    triggerOffset: 200,
                    child: Padding(
                      key: _venuesStartKey,
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Discover Venues",
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: AppColors.darkBlue,
                            ),
                          ),
                          Text(
                            "Swipe horizontally to explore each zone",
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // SECTION A: DINING
                  Reveal3DScrollItem(
                    controller: _scrollController,
                    triggerOffset: 250,
                    child: const PerspectiveVenueList(
                      title: "Dining & Cafes",
                      baseColor: AppColors.primaryOrange,
                      icon: Icons.restaurant_menu_rounded,
                      itemCount: 5,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // SECTION B: FAMILY
                  Reveal3DScrollItem(
                    controller: _scrollController,
                    triggerOffset: 450,
                    child: const PerspectiveVenueList(
                      title: "Family & Kids",
                      baseColor: AppColors.primaryPink,
                      icon: Icons.child_care_rounded,
                      itemCount: 4,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // SECTION C: RETAIL
                  Reveal3DScrollItem(
                    controller: _scrollController,
                    triggerOffset: 650,
                    child: const PerspectiveVenueList(
                      title: "Retail & Shopping",
                      baseColor: AppColors.primaryBlue,
                      icon: Icons.shopping_bag_rounded,
                      itemCount: 6,
                    ),
                  ),

                  const SizedBox(height: 150),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      // Match the final color from the splash screen
      backgroundColor: const Color(0xFFF2F2F7),
      appBar: AppBar(
        title: const Text(
          "Village Super App",
          style: TextStyle(
            color: AppColors.darkBlue,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white.withOpacity(0.8),
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(
              Icons.auto_awesome,
              color: AppColors.primaryOrange,
            ),
            onPressed: () {
              ref.read(villageSectionsProvider.notifier).toggleRandomSection();
            },
          ),
        ],
      ),

      // FIX 5: Use FutureBuilder to delay the heavy build process
      body: FutureBuilder(
        future: _initializationFuture,
        builder: (context, snapshot) {
          // While waiting (200ms), show only a blank screen matching the background color
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Container(color: const Color(0xFFF2F2F7));
          }

          // Once the layout time is passed, fade in the complex content
          return FadeTransition(
            opacity: Tween<double>(
              begin: 0.0,
              end: 1.0,
            ).animate(_mapEntryController),
            child: _buildContent(context),
          );
        },
      ),
    );
  }

  Widget _buildSlideUpSection({
    required AnimationController controller,
    required Widget child,
  }) {
    // FIX: Only render the child when the controller has started animating.
    // This delays the layout calculations until the main thread is ready.
    if (!controller.isAnimating && controller.value == 0.0) {
      // Return a transparent placeholder of the expected size to maintain scroll position
      return const SizedBox(height: 350);
    }

    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final value = Curves.easeOutQuad.transform(controller.value);
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 50 * (1 - value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

// ---------------------------------------------------------------------------
// ANIMATION HELPERS (Reveal & Reactive)
// ---------------------------------------------------------------------------
class Reveal3DScrollItem extends StatelessWidget {
  final Widget child;
  final ScrollController controller;
  final double triggerOffset;

  const Reveal3DScrollItem({
    super.key,
    required this.child,
    required this.controller,
    required this.triggerOffset,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        double currentScroll = controller.hasClients ? controller.offset : 0;
        double progress = (currentScroll - triggerOffset) / 300.0;
        progress = (progress + 0.1).clamp(0.0, 1.0);

        // FIX 1: If item is far above the trigger point, use a SizedBox.shrink
        // This stops building the heavy child widget when it's off-screen.
        if (currentScroll < (triggerOffset - 100)) {
          return const SizedBox.shrink();
        }

        // FIX 2: If the item is fully hidden (scrolled past), return a tiny SizedBox.
        if (progress <= 0.05) {
          return const SizedBox(
            height: 1,
          ); // Return minimal widget to prevent full rebuild of complex child
        }

        final double rotationX = (1.0 - progress) * (pi / 6);
        final double translateY = (1.0 - progress) * 80.0;

        return Opacity(
          opacity: progress,
          child: Transform(
            // Use Transform.translate (2D) for translateY, if possible, but keeping Matrix4 for 3D effect:
            alignment: Alignment.topCenter,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.002)
              ..rotateX(rotationX)
              ..translate(0.0, translateY),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

class ReactiveScrollItem extends StatelessWidget {
  final Widget child;
  final ScrollController controller;
  final double fadeStart;
  final double fadeEnd;

  const ReactiveScrollItem({
    super.key,
    required this.child,
    required this.controller,
    required this.fadeStart,
    required this.fadeEnd,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        double currentScroll = controller.hasClients ? controller.offset : 0;
        double fadeProgress =
            (currentScroll - fadeStart) / (fadeEnd - fadeStart);
        double opacity = 1.0 - fadeProgress;
        opacity = opacity.clamp(0.0, 1.0);

        if (opacity <= 0) return Opacity(opacity: 0, child: child);

        return Opacity(
          opacity: opacity,
          child: Transform.scale(scale: 0.9 + (0.1 * opacity), child: child),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// PERSPECTIVE LIST WITH SNAPPING & NO JUMPING
// ---------------------------------------------------------------------------
class PerspectiveVenueList extends StatefulWidget {
  final String title;
  final Color baseColor;
  final IconData icon;
  final int itemCount;

  const PerspectiveVenueList({
    Key? key,
    required this.title,
    required this.baseColor,
    required this.icon,
    required this.itemCount,
  }) : super(key: key);

  @override
  State<PerspectiveVenueList> createState() => _PerspectiveVenueListState();
}

class _PerspectiveVenueListState extends State<PerspectiveVenueList> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.7);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 20, top: 10, bottom: 10),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: widget.baseColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(widget.icon, size: 16, color: widget.baseColor),
              ),
              const SizedBox(width: 8),
              Text(
                widget.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkBlue,
                ),
              ),
            ],
          ),
        ),

        // FOCUS BLOCKER + SNAPPING PAGEVIEW
        Focus(
          canRequestFocus: false,
          descendantsAreFocusable: false,
          child: SizedBox(
            height: 280,
            // REMOVED: Unnecessary NotificationListener<ScrollNotification> wrapper.
            // PageView automatically handles its scrolling and snapping logic.
            child: PageView.builder(
              controller: _pageController,
              itemCount: widget.itemCount,
              clipBehavior: Clip.none,
              physics: const BouncingScrollPhysics(),
              // Snapping is implicit in PageView
              itemBuilder: (context, index) {
                return AnimatedBuilder(
                  animation: _pageController,
                  builder: (context, child) {
                    double value = 0.0;
                    if (_pageController.position.haveDimensions) {
                      value = index - (_pageController.page ?? 0);
                      value = value.clamp(-1.0, 1.0);
                    }

                    // Simplifying scaling calculation to reduce CPU load slightly
                    final double scale = 1.0 - (value.abs() * 0.1);
                    final double opacity = 1.0 - (value.abs() * 0.2);
                    final double rotateY = value * 0.1;

                    return Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.001)
                        ..scale(scale)
                        ..rotateY(rotateY),
                      child: Opacity(opacity: opacity, child: child),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 20,
                    ),
                    child: _buildGlassCard(index),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGlassCard(int index) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: widget.baseColor.withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 10),
            spreadRadius: -2,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [widget.baseColor.withOpacity(0.05), Colors.white],
                  ),
                ),
              ),
            ),

            Positioned(
              right: -30,
              top: -30,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: widget.baseColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: Icon(widget.icon, color: widget.baseColor),
                  ),

                  const Spacer(),

                  Text(
                    "${widget.title.split(' ')[0]} ${index + 1}",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: AppColors.darkBlue,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    "International Cuisine",
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[500],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 15),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: widget.baseColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "Visit",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(
                          Icons.arrow_forward_rounded,
                          color: Colors.white,
                          size: 10,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
