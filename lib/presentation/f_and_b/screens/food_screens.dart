import 'dart:async';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hujrah_village/core/theme/app_colors.dart';
import 'package:hujrah_village/data/models/food_models.dart';
import 'package:hujrah_village/data/models/section_model.dart';
import 'package:hujrah_village/presentation/providers/food_provider.dart';
import 'package:hujrah_village/presentation/providers/village_provider.dart';
import 'package:intl/intl.dart';

// --- HELPERS ---
Color _getThemeColor(WidgetRef ref) {
  try {
    final sections = ref.read(villageRepositoryProvider).getSections();
    return sections.firstWhere((s) => s.type == SectionType.food).themeColor;
  } catch (e) {
    return Colors.orange;
  }
}

class _SafeNetworkImage extends StatelessWidget {
  final String imageUrl;
  final BoxFit fit;
  final double? width;
  final double? height;
  const _SafeNetworkImage(
    this.imageUrl, {
    // ignore: unused_element_parameter
    this.fit = BoxFit.cover,
    this.width,
    this.height,
  });
  @override
  Widget build(BuildContext context) {
    return Image.network(
      imageUrl,
      width: width,
      height: height,
      fit: fit,
      loadingBuilder: (_, c, p) => p == null
          ? c
          : Container(width: width, height: height, color: Colors.grey[200]),
      errorBuilder: (_, __, ___) => Container(
        width: width,
        height: height,
        color: Colors.grey[200],
        child: Icon(Icons.restaurant, color: Colors.grey[400]),
      ),
    );
  }
}

// --- 1. FOOD HOME SCREEN (Updated with Promo Dialog) ---
class FoodHomeScreen extends ConsumerStatefulWidget {
  const FoodHomeScreen({super.key});
  @override
  ConsumerState<FoodHomeScreen> createState() => _FoodHomeScreenState();
}

class _FoodHomeScreenState extends ConsumerState<FoodHomeScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  String _selectedFilter = "All";
  final List<String> _filters = [
    "All",
    "Traditional",
    "Fast Food",
    "Coffee",
    "Desserts",
    "Healthy",
  ];

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _dismissKeyboard() {
    if (_searchFocusNode.hasFocus) _searchFocusNode.unfocus();
  }

  // NEW: PROMO DIALOG
  void _showPromoDialog(Promo promo) {
    _dismissKeyboard();
    final themeColor = _getThemeColor(ref); // Get dynamic section color

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        elevation: 10,
        backgroundColor: Colors.white,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 1. Header Image with Close Button
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(25),
                  ),
                  child: _SafeNetworkImage(
                    promo.imageUrl,
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                // Gradient overlay for better text visibility (optional, or just style)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(25),
                      ),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(0.4),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.4],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 10,
                  top: 10,
                  child: CircleAvatar(
                    backgroundColor: Colors.black26,
                    radius: 18,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      icon: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 20,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
              ],
            ),

            // 2. Content
            Padding(
              padding: const EdgeInsets.all(25),
              child: Column(
                children: [
                  Text(
                    promo.title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: themeColor, // Theme Color
                      fontWeight: FontWeight.w900,
                      fontSize: 24,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    promo.subtitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.grey[700],
                      fontSize: 16,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 25),

                  // 3. Code Copy Box
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 15,
                    ),
                    decoration: BoxDecoration(
                      color: themeColor.withOpacity(0.08), // Light theme tint
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: themeColor.withOpacity(0.3),
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "PROMO CODE",
                              style: TextStyle(
                                color: themeColor.withOpacity(0.8),
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              promo.code,
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 20,
                                letterSpacing: 1,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          style: IconButton.styleFrom(
                            backgroundColor: themeColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: const Icon(
                            Icons.copy,
                            color: Colors.white,
                            size: 20,
                          ),
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: promo.code));
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text(
                                  "Code copied to clipboard!",
                                ),
                                backgroundColor: themeColor,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 15),

                  // 4. Footer Note
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        promo.vendorId.isEmpty ? Icons.public : Icons.store,
                        size: 14,
                        color: Colors.grey[500],
                      ),
                      const SizedBox(width: 5),
                      Text(
                        promo.vendorId.isEmpty
                            ? "Valid on all orders"
                            : "Valid only at participating vendor",
                        style: TextStyle(color: Colors.grey[500], fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vendors = ref.watch(vendorProvider);
    final themeColor = _getThemeColor(ref);
    final cartCount = ref.watch(cartProvider).length;
    final promos = ref.read(foodRepositoryProvider).promos;

    return GestureDetector(
      onTap: _dismissKeyboard,
      child: Scaffold(
        backgroundColor: const Color(0xFFF2F2F7),
        body: Stack(
          children: [
            CustomScrollView(
              physics: const BouncingScrollPhysics(),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverAppBar(
                  expandedHeight: 140,
                  floating: false,
                  pinned: true,
                  backgroundColor: themeColor,
                  elevation: 0,
                  iconTheme: const IconThemeData(color: Colors.white),
                  flexibleSpace: FlexibleSpaceBar(
                    titlePadding: const EdgeInsetsDirectional.only(
                      //start: 60, (This one looks better with an actual Name)
                      start: 50,
                      bottom: 16,
                    ),
                    title: const Text(
                      "Taste of The Village",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 20,
                      ),
                    ),
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [themeColor, themeColor.withOpacity(0.8)],
                            ),
                          ),
                        ),
                        Positioned(
                          right: -30,
                          top: -20,
                          child: Icon(
                            Icons.restaurant_menu,
                            size: 180,
                            color: Colors.white.withOpacity(0.1),
                          ),
                        ),
                      ],
                    ),
                  ),
                  actions: [
                    IconButton(
                      icon: const Icon(
                        Icons.favorite_border,
                        color: Colors.white,
                      ),
                      onPressed: () {
                        _dismissKeyboard();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const FavoritesScreen(),
                          ),
                        );
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.history, color: Colors.white),
                      onPressed: () {
                        _dismissKeyboard();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const OrderHistoryScreen(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 10),
                  ],
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                    child: Column(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Theme(
                            data: Theme.of(context).copyWith(
                              textSelectionTheme: TextSelectionThemeData(
                                cursorColor: themeColor,
                                selectionColor: themeColor.withOpacity(0.3),
                                selectionHandleColor: themeColor,
                              ),
                            ),
                            child: TextField(
                              controller: _searchCtrl,
                              focusNode: _searchFocusNode,
                              onChanged: (val) => ref
                                  .read(vendorProvider.notifier)
                                  .setSearch(val),
                              style: const TextStyle(color: Colors.black87),
                              decoration: InputDecoration(
                                hintText: "What are you craving?",
                                hintStyle: TextStyle(color: Colors.grey[400]),
                                prefixIcon: Icon(
                                  Icons.search,
                                  color: themeColor,
                                ),
                                suffixIcon: _searchCtrl.text.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(
                                          Icons.close,
                                          color: Colors.grey,
                                        ),
                                        onPressed: () {
                                          _searchCtrl.clear();
                                          ref
                                              .read(vendorProvider.notifier)
                                              .setSearch('');
                                          _dismissKeyboard();
                                        },
                                      )
                                    : null,
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 15,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          child: Row(
                            children: _filters.map((filter) {
                              final isSelected = _selectedFilter == filter;
                              return GestureDetector(
                                onTap: () {
                                  _dismissKeyboard();
                                  setState(() => _selectedFilter = filter);
                                  ref
                                      .read(vendorProvider.notifier)
                                      .setFilter(filter);
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  margin: const EdgeInsets.only(right: 12),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? themeColor
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(30),
                                    boxShadow: isSelected
                                        ? [
                                            BoxShadow(
                                              color: themeColor.withOpacity(
                                                0.4,
                                              ),
                                              blurRadius: 8,
                                              offset: const Offset(0, 4),
                                            ),
                                          ]
                                        : [
                                            BoxShadow(
                                              color: Colors.black.withOpacity(
                                                0.03,
                                              ),
                                              blurRadius: 5,
                                            ),
                                          ],
                                  ),
                                  child: Text(
                                    filter,
                                    style: TextStyle(
                                      color: isSelected
                                          ? Colors.white
                                          : Colors.black87,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: AnimatedSize(
                    duration: const Duration(milliseconds: 300),
                    child: _searchCtrl.text.isNotEmpty
                        ? const SizedBox.shrink()
                        : SizedBox(
                            height: 180,
                            child: PageView.builder(
                              controller: PageController(
                                viewportFraction: 0.85,
                              ),
                              itemCount: promos.length,
                              physics: const BouncingScrollPhysics(),
                              onPageChanged: (_) => _dismissKeyboard(),
                              itemBuilder: (context, index) {
                                final promo = promos[index];
                                // UPDATED: Gesture Detector for Promo Dialog
                                return GestureDetector(
                                  onTap: () => _showPromoDialog(promo),
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                      image: DecorationImage(
                                        image: NetworkImage(promo.imageUrl),
                                        fit: BoxFit.cover,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.1),
                                          blurRadius: 10,
                                          offset: const Offset(0, 5),
                                        ),
                                      ],
                                    ),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(20),
                                        gradient: LinearGradient(
                                          colors: [
                                            Colors.black.withOpacity(0.8),
                                            Colors.transparent,
                                          ],
                                          begin: Alignment.bottomLeft,
                                          end: Alignment.center,
                                        ),
                                      ),
                                      padding: const EdgeInsets.all(20),
                                      alignment: Alignment.bottomLeft,
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: themeColor,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: const Text(
                                              "PROMO",
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 5),
                                          Text(
                                            promo.title,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Text(
                                            promo.subtitle,
                                            style: const TextStyle(
                                              color: Colors.white70,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                  ),
                ),
                SliverPadding(
                  key: ValueKey(_searchCtrl.text + _selectedFilter),
                  padding: const EdgeInsets.all(20),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final vendor = vendors[index];
                      return TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.0, end: 1.0),
                        duration: Duration(milliseconds: 300 + (index * 50)),
                        curve: Curves.easeOutQuad,
                        builder: (context, value, child) => Transform.translate(
                          offset: Offset(0, 50 * (1 - value)),
                          child: Opacity(opacity: value, child: child),
                        ),
                        child: _buildAdvancedVendorCard(
                          context,
                          ref,
                          vendor,
                          themeColor,
                        ),
                      );
                    }, childCount: vendors.length),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
            if (cartCount > 0)
              Positioned(
                bottom: 30,
                left: 20,
                right: 20,
                child: GestureDetector(
                  onTap: () {
                    _dismissKeyboard();
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CartScreen()),
                    );
                  },
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.darkBlue.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.darkBlue.withOpacity(0.4),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    "$cartCount",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.darkBlue,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 15),
                                const Text(
                                  "View Basket",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const Icon(
                              Icons.arrow_forward,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdvancedVendorCard(
    BuildContext context,
    WidgetRef ref,
    Vendor vendor,
    Color themeColor,
  ) {
    bool isOpen = vendor.isOpen;
    return GestureDetector(
      onTap: () {
        _dismissKeyboard();
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => RestaurantDetailScreen(vendor: vendor),
          ),
        );
      },
      child: Hero(
        tag: 'vendor_${vendor.id}',
        child: Container(
          height: 240,
          margin: const EdgeInsets.only(bottom: 25),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
            image: DecorationImage(
              image: NetworkImage(vendor.imageUrl),
              fit: BoxFit.cover,
              colorFilter: isOpen
                  ? null
                  : const ColorFilter.mode(Colors.grey, BlendMode.saturation),
            ),
          ),
          child: Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(25),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withOpacity(0.9)],
                    stops: const [0.4, 1.0],
                  ),
                ),
              ),
              if (!isOpen)
                Positioned.fill(
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: const Text(
                        "CLOSED",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
              Positioned(
                top: 15,
                right: 15,
                child: GestureDetector(
                  onTap: () => ref
                      .read(vendorProvider.notifier)
                      .toggleFavorite(vendor.id),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(50),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        color: Colors.white.withOpacity(0.2),
                        child: Icon(
                          vendor.isFavorite
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: vendor.isFavorite ? Colors.red : Colors.white,
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 20,
                left: 20,
                right: 20,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          vendor.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.none,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.star,
                                size: 14,
                                color: Colors.amber,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                "${vendor.rating}",
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.delivery_dining,
                          color: themeColor,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          "${vendor.deliveryTimeMin} min",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.none,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          width: 4,
                          height: 4,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          vendor.cuisine,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- 2. RESTAURANT DETAIL SCREEN ---
class RestaurantDetailScreen extends ConsumerStatefulWidget {
  final Vendor vendor;
  const RestaurantDetailScreen({super.key, required this.vendor});

  @override
  ConsumerState<RestaurantDetailScreen> createState() =>
      _RestaurantDetailScreenState();
}

class _RestaurantDetailScreenState extends ConsumerState<RestaurantDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Map<String, List<MenuItem>> _categories = {};

  @override
  void initState() {
    super.initState();
    final menu = ref
        .read(foodRepositoryProvider)
        .getMenuForVendor(widget.vendor.id);
    for (var item in menu) {
      if (!_categories.containsKey(item.category))
        _categories[item.category] = [];
      _categories[item.category]!.add(item);
    }
    _tabController = TabController(
      length: _categories.keys.length,
      vsync: this,
    );
  }

  void _showCustomizationSheet(
    BuildContext context,
    MenuItem item,
    Color themeColor,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          ProductCustomizationSheet(item: item, themeColor: themeColor),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = _getThemeColor(ref);
    final isOpen = widget.vendor.isOpen;

    return Scaffold(
      backgroundColor: Colors.white,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: themeColor,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'vendor_${widget.vendor.id}',
                child: _SafeNetworkImage(widget.vendor.imageUrl),
              ),
            ),
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Colors.black26,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back, color: Colors.white),
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.vendor.name,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (!isOpen)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            "CLOSED",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.vendor.description,
                    style: TextStyle(color: Colors.grey[600], fontSize: 16),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
          SliverPersistentHeader(
            delegate: _SliverAppBarDelegate(
              TabBar(
                controller: _tabController,
                labelColor: themeColor,
                unselectedLabelColor: Colors.grey,
                isScrollable: true,
                indicatorColor: themeColor,
                tabs: _categories.keys.map((c) => Tab(text: c)).toList(),
              ),
            ),
            pinned: true,
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: _categories.values.map((items) {
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: Duration(milliseconds: 400 + (index * 100)),
                  curve: Curves.easeOut,
                  builder: (context, val, child) => Opacity(
                    opacity: val,
                    child: Transform.translate(
                      offset: Offset(0, 20 * (1 - val)),
                      child: child,
                    ),
                  ),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 15),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.grey.shade100),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.shade100,
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: _SafeNetworkImage(
                            item.imageUrl,
                            width: 80,
                            height: 80,
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.description ?? '',
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "${item.price.toStringAsFixed(2)} JOD",
                                style: TextStyle(
                                  color: themeColor,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: isOpen
                              ? () => _showCustomizationSheet(
                                  context,
                                  item,
                                  themeColor,
                                )
                              : null,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isOpen
                                  ? themeColor.withOpacity(0.1)
                                  : Colors.grey[200],
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.add,
                              color: isOpen ? themeColor : Colors.grey,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;
  _SliverAppBarDelegate(this._tabBar);
  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;
  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(color: Colors.white, child: _tabBar);
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) => false;
}

// --- 3. CUSTOMIZATION SHEET ---
class ProductCustomizationSheet extends StatefulWidget {
  final MenuItem item;
  final Color themeColor;
  const ProductCustomizationSheet({
    super.key,
    required this.item,
    required this.themeColor,
  });

  @override
  State<ProductCustomizationSheet> createState() =>
      _ProductCustomizationSheetState();
}

class _ProductCustomizationSheetState extends State<ProductCustomizationSheet> {
  final Map<String, List<MenuOption>> _selections = {};
  final TextEditingController _noteCtrl = TextEditingController();
  int _qty = 1;

  @override
  void initState() {
    super.initState();
    for (var group in widget.item.optionGroups) {
      if (group.isRequired &&
          !group.isMultiSelect &&
          group.options.isNotEmpty) {
        _selections[group.title] = [group.options.first];
      } else {
        _selections[group.title] = [];
      }
    }
  }

  double get _totalPrice {
    double base = widget.item.price;
    _selections.values.forEach(
      (list) => list.forEach((opt) => base += opt.price),
    );
    return base * _qty;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      child: Column(
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(25),
                ),
                child: _SafeNetworkImage(
                  widget.item.imageUrl,
                  height: 200,
                  width: double.infinity,
                ),
              ),
              Positioned(
                right: 15,
                top: 15,
                child: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ),
            ],
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  widget.item.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  widget.item.description ?? '',
                  style: TextStyle(color: Colors.grey[600]),
                ),
                const SizedBox(height: 20),
                ...widget.item.optionGroups.map(
                  (group) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${group.title} ${group.isRequired ? '(Required)' : '(Optional)'}",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      ...group.options.map((option) {
                        final isSelected =
                            _selections[group.title]?.contains(option) ?? false;
                        return ListTile(
                          onTap: () {
                            setState(() {
                              if (!group.isMultiSelect) {
                                _selections[group.title] = [option];
                              } else {
                                if (isSelected)
                                  _selections[group.title]?.remove(option);
                                else
                                  _selections[group.title]?.add(option);
                              }
                            });
                          },
                          leading: group.isMultiSelect
                              ? Icon(
                                  isSelected
                                      ? Icons.check_box
                                      : Icons.check_box_outline_blank,
                                  color: widget.themeColor,
                                )
                              : Icon(
                                  isSelected
                                      ? Icons.radio_button_checked
                                      : Icons.radio_button_unchecked,
                                  color: widget.themeColor,
                                ),
                          title: Text(option.name),
                          trailing: option.price > 0
                              ? Text("+${option.price} JOD")
                              : null,
                        );
                      }),
                      const Divider(),
                    ],
                  ),
                ),
                TextField(
                  controller: _noteCtrl,
                  decoration: const InputDecoration(
                    labelText: "Special Instructions",
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
            ),
            child: Row(
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => setState(() => _qty = max(1, _qty - 1)),
                      icon: const Icon(Icons.remove),
                    ),
                    Text(
                      "$_qty",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    IconButton(
                      onPressed: () => setState(() => _qty++),
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Consumer(
                    builder: (context, ref, _) {
                      return ElevatedButton(
                        onPressed: () {
                          for (var group in widget.item.optionGroups) {
                            if (group.isRequired &&
                                (_selections[group.title]?.isEmpty ?? true)) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text("Select ${group.title}"),
                                ),
                              );
                              return;
                            }
                          }
                          List<MenuOption> allOpts = [];
                          _selections.values.forEach((l) => allOpts.addAll(l));
                          ref
                              .read(cartProvider.notifier)
                              .addToCart(
                                widget.item,
                                quantity: _qty,
                                options: allOpts,
                                note: _noteCtrl.text,
                              );
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text("Added!"),
                              backgroundColor: widget.themeColor,
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: widget.themeColor,
                          padding: const EdgeInsets.all(16),
                        ),
                        child: Text(
                          "Add ${_totalPrice.toStringAsFixed(2)} JOD",
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    },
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

// --- 4. CART SCREEN ---
class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final total = ref.read(cartProvider.notifier).totalItemsPrice;
    final themeColor = _getThemeColor(ref);

    final grouped = <String, List<CartItem>>{};
    for (var item in cart) {
      if (!grouped.containsKey(item.menuItem.vendorId))
        grouped[item.menuItem.vendorId] = [];
      grouped[item.menuItem.vendorId]!.add(item);
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("My Basket", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: cart.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_basket_outlined,
                    size: 80,
                    color: Colors.grey[300],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Your basket is empty",
                    style: TextStyle(color: Colors.grey[500], fontSize: 18),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: grouped.entries.map((entry) {
                      final vendor = ref
                          .read(foodRepositoryProvider)
                          .allVendors
                          .firstWhere(
                            (v) => v.id == entry.key,
                            orElse: () => Vendor(
                              id: '?',
                              name: 'Unknown Vendor',
                              imageUrl: '',
                              cuisine: '',
                              location: Section.A,
                              rating: 0,
                            ),
                          );

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.store,
                                  size: 18,
                                  color: Colors.grey,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  vendor.name,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                    color: themeColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ...entry.value.map(
                            (item) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: _SafeNetworkImage(
                                      item.menuItem.imageUrl,
                                      width: 50,
                                      height: 50,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.menuItem.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        // SHOW OPTIONS IN CART
                                        if (item.selectedOptions.isNotEmpty)
                                          Text(
                                            item.selectedOptions
                                                .map((o) => o.name)
                                                .join(", "),
                                            style: TextStyle(
                                              color: Colors.grey[600],
                                              fontSize: 12,
                                            ),
                                          ),
                                        if (item.note.isNotEmpty)
                                          Text(
                                            "Note: ${item.note}",
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontStyle: FontStyle.italic,
                                            ),
                                          ),
                                        const SizedBox(height: 4),
                                        Text(
                                          "${item.quantity} x ${item.menuItem.price} JOD",
                                          style: const TextStyle(
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      IconButton(
                                        icon: const Icon(
                                          Icons.remove_circle_outline,
                                          color: Colors.grey,
                                        ),
                                        onPressed: () => ref
                                            .read(cartProvider.notifier)
                                            .removeFromCart(item),
                                      ),
                                      Text(
                                        "${item.quantity}",
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      IconButton(
                                        icon: Icon(
                                          Icons.add_circle,
                                          color: themeColor,
                                        ),
                                        onPressed: () => ref
                                            .read(cartProvider.notifier)
                                            .addToCart(
                                              item.menuItem,
                                              options: item.selectedOptions,
                                              note: item.note,
                                            ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const Divider(),
                        ],
                      );
                    }).toList(),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(30),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        offset: const Offset(0, -5),
                        blurRadius: 20,
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Subtotal",
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                          Text(
                            "${total.toStringAsFixed(2)} JOD",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const CheckoutScreen(),
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: themeColor,
                            padding: const EdgeInsets.all(18),
                            elevation: 5,
                            shadowColor: themeColor.withOpacity(0.4),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text(
                            "Proceed to Checkout",
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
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

// --- 5. CHECKOUT SCREEN ---
class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  final _promoCtrl = TextEditingController(); // NEW: Promo Controller

  // State
  Section _selectedSection = Section.A;
  PaymentMethod _paymentMethod = PaymentMethod.cash;
  Promo? _appliedPromo; // NEW: Track applied code

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _noteCtrl.dispose();
    _promoCtrl.dispose();
    super.dispose();
  }

  // --- PROMO LOGIC ---
  void _applyPromo() {
    FocusScope.of(context).unfocus(); // Hide keyboard
    final code = _promoCtrl.text.trim().toUpperCase();

    if (code.isEmpty) return;

    final promos = ref.read(foodRepositoryProvider).promos;
    final cart = ref.read(cartProvider);

    try {
      // 1. Find the promo object
      final promo = promos.firstWhere((p) => p.code == code);

      // 2. Check if it applies to anything in the cart
      bool isApplicable = false;
      if (promo.vendorId.isEmpty) {
        isApplicable = true; // Global code
      } else {
        // Specific vendor code (e.g., only for 'v1')
        isApplicable = cart.any(
          (item) => item.menuItem.vendorId == promo.vendorId,
        );
      }

      if (isApplicable) {
        setState(() {
          _appliedPromo = promo;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Code '${promo.code}' applied!"),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("This code does not apply to items in your cart."),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Invalid Promo Code"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _removePromo() {
    setState(() {
      _appliedPromo = null;
      _promoCtrl.clear();
    });
  }

  // --- INPUT DECORATION HELPER ---
  InputDecoration _buildInputDecoration(
    String label,
    IconData icon,
    Color themeColor,
  ) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.grey[600]),
      prefixIcon: Icon(icon, color: themeColor),
      filled: true,
      fillColor: Colors.grey[50],
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: themeColor, width: 2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey[200]!),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = _getThemeColor(ref);
    final cart = ref.watch(cartProvider);
    final vendors = ref.read(foodRepositoryProvider).allVendors;

    // 1. Calculate Delivery Fee
    double estimatedFee = 0;
    final uniqueVendorIds = cart.map((e) => e.menuItem.vendorId).toSet();
    for (var vId in uniqueVendorIds) {
      final vendor = vendors.firstWhere(
        (v) => v.id == vId,
        orElse: () => Vendor(
          id: '?',
          name: '',
          imageUrl: '',
          cuisine: '',
          location: Section.A,
          rating: 0,
        ),
      );
      // Logic: Same Zone = 1.00, Diff Zone = 3.00 (Cumulative)
      estimatedFee += (vendor.location == _selectedSection) ? 1.0 : 3.0;
    }

    // 2. Calculate Subtotal
    final subtotal = ref.read(cartProvider.notifier).totalItemsPrice;

    // 3. Calculate Discount
    double discountAmount = 0;
    if (_appliedPromo != null) {
      for (var item in cart) {
        // Apply % only to applicable items
        if (_appliedPromo!.vendorId.isEmpty ||
            item.menuItem.vendorId == _appliedPromo!.vendorId) {
          discountAmount += item.totalPrice * _appliedPromo!.discountPercent;
        }
      }
    }

    // 4. Final Total
    final total = (subtotal + estimatedFee) - discountAmount;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Checkout", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(25),
          children: [
            // --- CONTACT INFO ---
            Text(
              "Contact Info",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.darkBlue,
              ),
            ),
            const SizedBox(height: 15),
            TextFormField(
              controller: _nameCtrl,
              decoration: _buildInputDecoration(
                "Full Name",
                Icons.person,
                themeColor,
              ),
              cursorColor: themeColor,
              validator: (v) => v!.isEmpty ? "Required" : null,
            ),
            const SizedBox(height: 15),
            TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: _buildInputDecoration(
                "Phone Number",
                Icons.phone,
                themeColor,
              ),
              cursorColor: themeColor,
              validator: (v) => v!.isEmpty ? "Required" : null,
            ),

            const SizedBox(height: 30),

            // --- DELIVERY LOCATION ---
            Text(
              "Delivery Details",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.darkBlue,
              ),
            ),
            const SizedBox(height: 15),
            DropdownButtonFormField<Section>(
              value: _selectedSection,
              decoration: _buildInputDecoration(
                "Your Location",
                Icons.pin_drop,
                themeColor,
              ),
              items: Section.values
                  .map(
                    (s) => DropdownMenuItem(
                      value: s,
                      child: Text("Zone ${s.name}"),
                    ),
                  )
                  .toList(),
              onChanged: (val) => setState(() => _selectedSection = val!),
            ),

            const SizedBox(height: 30),

            // --- PAYMENT ---
            Text(
              "Payment",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.darkBlue,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[200]!),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  RadioListTile<PaymentMethod>(
                    activeColor: themeColor,
                    title: const Text("Cash on Delivery"),
                    value: PaymentMethod.cash,
                    groupValue: _paymentMethod,
                    onChanged: (val) => setState(() => _paymentMethod = val!),
                  ),
                  const Divider(height: 1),
                  RadioListTile<PaymentMethod>(
                    activeColor: themeColor,
                    title: const Text("Card (Save for later)"),
                    value: PaymentMethod.card,
                    groupValue: _paymentMethod,
                    onChanged: (val) => setState(() => _paymentMethod = val!),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // --- NOTE ---
            TextFormField(
              controller: _noteCtrl,
              decoration: _buildInputDecoration(
                "Add a note (optional)",
                Icons.note,
                themeColor,
              ),
              cursorColor: themeColor,
              maxLines: 2,
            ),

            const SizedBox(height: 30),

            // --- PROMO CODE SECTION ---
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
              decoration: BoxDecoration(
                color: _appliedPromo != null
                    ? Colors.green.withOpacity(0.1)
                    : Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _appliedPromo != null
                      ? Colors.green
                      : Colors.transparent,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.local_offer,
                    color: _appliedPromo != null ? Colors.green : Colors.grey,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _promoCtrl,
                      enabled: _appliedPromo == null, // Lock input if applied
                      decoration: const InputDecoration(
                        hintText: "Enter Promo Code",
                        border: InputBorder.none,
                      ),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _appliedPromo != null
                            ? Colors.green
                            : Colors.black,
                      ),
                    ),
                  ),
                  if (_appliedPromo == null)
                    TextButton(
                      onPressed: _applyPromo,
                      child: Text(
                        "APPLY",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: themeColor,
                        ),
                      ),
                    )
                  else
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.red),
                      onPressed: _removePromo,
                    ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // --- SUMMARY ---
            _buildSummaryRow("Subtotal", subtotal),
            _buildSummaryRow("Delivery Fees", estimatedFee),

            // Show Discount Row if applied
            if (discountAmount > 0)
              _buildSummaryRow(
                "Discount",
                -discountAmount,
                color: Colors.green,
              ),

            const Divider(height: 30),

            _buildSummaryRow(
              "Total Amount",
              total,
              isBold: true,
              color: themeColor,
              fontSize: 22,
            ),

            const SizedBox(height: 20),

            // --- SUBMIT BUTTON ---
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    // 1. Place Order via Provider
                    await ref
                        .read(orderProvider.notifier)
                        .placeOrder(
                          userName: _nameCtrl.text,
                          userPhone: _phoneCtrl.text,
                          userLocation: _selectedSection,
                          note: _noteCtrl.text,
                          paymentMethod: _paymentMethod,
                          cartItems: cart,
                          vendors: vendors,
                          discountAmount: discountAmount, // Pass Discount
                          promoCode: _appliedPromo?.code, // Pass Code Name
                        );

                    // 2. Clear Cart
                    ref.read(cartProvider.notifier).clearCart();

                    // 3. Navigate
                    if (mounted) {
                      Navigator.popUntil(context, (route) => route.isFirst);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const OrderHistoryScreen(),
                        ),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text("Order Placed Successfully!"),
                          backgroundColor: themeColor,
                        ),
                      );
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: themeColor,
                  padding: const EdgeInsets.all(18),
                  elevation: 5,
                  shadowColor: themeColor.withOpacity(0.4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  "CONFIRM ORDER",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    double amount, {
    bool isBold = false,
    Color? color,
    double fontSize = 16,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: fontSize,
              color: Colors.grey[800],
            ),
          ),
          Text(
            "${amount.toStringAsFixed(2)} JOD",
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: fontSize,
              color: color ?? Colors.grey[800],
            ),
          ),
        ],
      ),
    );
  }
}

// --- 6. FAVORITES SCREEN ---
class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeColor = _getThemeColor(ref);
    final allVendors = ref.watch(vendorProvider);
    final favorites = allVendors.where((v) => v.isFavorite).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: AppBar(
        title: const Text(
          "My Favorites",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: themeColor,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: favorites.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 80,
                    color: Colors.grey[300],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "No favorites yet",
                    style: TextStyle(color: Colors.grey[500], fontSize: 18),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final vendor = favorites[index];
                return ListTile(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RestaurantDetailScreen(vendor: vendor),
                    ),
                  ),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: _SafeNetworkImage(
                      vendor.imageUrl,
                      width: 60,
                      height: 60,
                    ),
                  ),
                  title: Text(
                    vendor.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(vendor.cuisine),
                  trailing: IconButton(
                    icon: const Icon(Icons.favorite, color: Colors.red),
                    onPressed: () => ref
                        .read(vendorProvider.notifier)
                        .toggleFavorite(vendor.id),
                  ),
                );
              },
            ),
    );
  }
}

// --- 7. ORDER HISTORY SCREEN (DETAILED) ---
class OrderHistoryScreen extends ConsumerStatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  ConsumerState<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends ConsumerState<OrderHistoryScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Rebuild every 5 seconds to check if status needs updating
    // (Status logic is based on DateTime.now() diff in the Provider)
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(orderProvider);
    final themeColor = _getThemeColor(ref);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: AppBar(
        title: const Text(
          "Order History",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: themeColor,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: orders.isEmpty
          ? const Center(child: Text("No past orders"))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];
                // This calculation now runs every 5 seconds thanks to setState
                final status = ref
                    .read(orderProvider.notifier)
                    .getStatusForOrder(order);

                return Card(
                  margin: const EdgeInsets.only(bottom: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ExpansionTile(
                    title: Text(
                      "Order #${order.id.substring(0, 5).toUpperCase()}",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          DateFormat('MMM d, h:mm a').format(order.placedAt),
                        ),
                        if (order.discountAmount > 0)
                          Text(
                            "Promo: ${order.promoCode} (-${order.discountAmount.toStringAsFixed(2)})",
                            style: const TextStyle(
                              color: Colors.green,
                              fontSize: 12,
                            ),
                          ),
                        Text(
                          "${order.totalAmount.toStringAsFixed(2)} JOD",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                    trailing: Chip(
                      label: Text(
                        status.name.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.white,
                        ),
                      ),
                      backgroundColor: _getStatusColor(status, themeColor),
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Loop through SubOrders (Vendors)
                            ...order.subOrders.map(
                              (sub) => Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.store,
                                        color: themeColor,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        sub.vendorName,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                          color: themeColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),

                                  // Items List
                                  ...sub.items.map(
                                    (item) => Padding(
                                      padding: const EdgeInsets.only(
                                        left: 26.0,
                                        bottom: 12.0,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Text(
                                                "${item.quantity}x ",
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              Expanded(
                                                child: Text(
                                                  item.menuItem.name,
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                              Text(
                                                "${item.totalPrice.toStringAsFixed(2)} JOD",
                                              ),
                                            ],
                                          ),
                                          if (item.selectedOptions.isNotEmpty ||
                                              item.note.isNotEmpty)
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                top: 4.0,
                                              ),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  if (item
                                                      .selectedOptions
                                                      .isNotEmpty)
                                                    Text(
                                                      item.selectedOptions
                                                          .map((o) => o.name)
                                                          .join(", "),
                                                      style: TextStyle(
                                                        color: Colors.grey[600],
                                                        fontSize: 12,
                                                      ),
                                                    ),
                                                  if (item.note.isNotEmpty)
                                                    Text(
                                                      "Note: ${item.note}",
                                                      style: TextStyle(
                                                        color: Colors.grey[500],
                                                        fontSize: 12,
                                                        fontStyle:
                                                            FontStyle.italic,
                                                      ),
                                                    ),
                                                ],
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const Divider(),
                                ],
                              ),
                            ),

                            if (order.note.isNotEmpty) ...[
                              const SizedBox(height: 5),
                              Text(
                                "Delivery Note: ${order.note}",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 10),
                            ],

                            // RE-ORDER BUTTON
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  List<CartItem> allItems = [];
                                  for (var sub in order.subOrders) {
                                    allItems.addAll(sub.items);
                                  }
                                  ref
                                      .read(cartProvider.notifier)
                                      .addItemsFromHistory(allItems);
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const CartScreen(),
                                    ),
                                  );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text("Items added to cart!"),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.refresh),
                                label: const Text("Re-order All Items"),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: themeColor,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  // Helper for status colors
  Color _getStatusColor(OrderStatus status, Color themeColor) {
    switch (status) {
      case OrderStatus.pending:
        return Colors.orange;
      case OrderStatus.preparing:
        return Colors.blue;
      case OrderStatus.delivering:
        return Colors.purple;
      case OrderStatus.delivered:
        return Colors.green;
    }
  }
}
