import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/food_models.dart';

// --- REPOSITORY PROVIDER ---
final foodRepositoryProvider = Provider((ref) => MockFoodRepository());

class MockFoodRepository {
  // --- SHARED OPTION GROUPS (Reusable) ---
  static final _sizeOptions = MenuOptionGroup(
    title: 'Size',
    isMultiSelect: false,
    isRequired: true,
    options: [
      MenuOption(name: 'Small', price: 0),
      MenuOption(name: 'Medium', price: 1.5),
      MenuOption(name: 'Large', price: 2.5),
    ],
  );

  static final _sidesOptions = MenuOptionGroup(
    title: 'Side Dish',
    isMultiSelect: false,
    isRequired: true,
    options: [
      MenuOption(name: 'Fries', price: 0),
      MenuOption(name: 'Rice', price: 0.5),
      MenuOption(name: 'Salad', price: 1.0),
    ],
  );

  static final _extraOptions = MenuOptionGroup(
    title: 'Add-ons',
    isMultiSelect: true,
    isRequired: false,
    options: [
      MenuOption(name: 'Extra Cheese', price: 0.5),
      MenuOption(name: 'Double Meat', price: 2.0),
      MenuOption(name: 'Sauce', price: 0.25),
    ],
  );

  static final _coffeeOptions = MenuOptionGroup(
    title: 'Milk Choice',
    isMultiSelect: false,
    isRequired: true,
    options: [
      MenuOption(name: 'Whole', price: 0),
      MenuOption(name: 'Oat', price: 0.75),
      MenuOption(name: 'Almond', price: 0.75),
    ],
  );

  // --- PROMOS ---
  final List<Promo> promos = [
    Promo(
      id: 'p1',
      code: 'SUFRA50',
      title: 'Grand Opening',
      subtitle: '50% OFF at Sufra',
      imageUrl:
          'https://images.unsplash.com/photo-1544025162-d76694265947?auto=format&fit=crop&w=800&q=80',
      vendorId: 'v1',
      discountPercent: 0.50,
      maxUsages: 100,
    ),
    Promo(
      id: 'p2',
      code: 'BREW20',
      title: 'Coffee Hour',
      subtitle: '20% OFF Bedouin Brew',
      imageUrl:
          'https://images.unsplash.com/photo-1497935586351-b67a49e012bf?auto=format&fit=crop&w=800&q=80',
      vendorId: 'v6',
      discountPercent: 0.20,
      maxUsages: 50,
    ),
    Promo(
      id: 'p3',
      code: 'VILLAGE10',
      title: 'Village Special',
      subtitle: '10% OFF Everything',
      imageUrl:
          'https://images.unsplash.com/photo-1555939594-58d7cb561ad1?auto=format&fit=crop&w=800&q=80',
      vendorId: '',
      discountPercent: 0.10,
      maxUsages: 1000, // Empty ID = All Vendors
    ),
  ];

  // --- VENDORS (15 Places) ---
  final List<Vendor> allVendors = [
    Vendor(
      id: 'v1',
      name: 'Sufra Al Village',
      imageUrl:
          'https://images.unsplash.com/photo-1544025162-d76694265947?auto=format&fit=crop&w=800&q=80',
      cuisine: 'Traditional',
      location: Section.A,
      rating: 4.9,
      description: 'Authentic Jordanian Mansaf & Heritage dishes.',
      deliveryTimeMin: 35,
    ),
    Vendor(
      id: 'v2',
      name: 'Zaytoon & Teen',
      imageUrl:
          'https://images.unsplash.com/photo-1626082927389-6cd097cdc6ec?auto=format&fit=crop&w=800&q=80',
      cuisine: 'Levantine',
      location: Section.A,
      rating: 4.7,
      description: 'Fresh Manakish and Tabouleh.',
      deliveryTimeMin: 25,
    ),
    Vendor(
      id: 'v3',
      name: 'Beit Al-Sitti',
      imageUrl:
          'https://images.unsplash.com/photo-1734772192785-2986a99ce40f?q=80&w=1170&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D',
      cuisine: 'Home Cooking',
      location: Section.A,
      rating: 4.8,
      description: 'Grandmas recipes, made with love.',
      deliveryTimeMin: 40,
    ),
    Vendor(
      id: 'v4',
      name: 'Al-Quds Falafel',
      imageUrl:
          'https://plus.unsplash.com/premium_photo-1668618295652-4dab74ecd966?w=500&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MXx8bWlkZGxlJTIwZWFzdCUyMGZvb2R8ZW58MHwwfDB8fHww',
      cuisine: 'Street Food',
      location: Section.A,
      rating: 4.6,
      description: 'The crispiest falafel in town.',
      deliveryTimeMin: 15,
    ),
    Vendor(
      id: 'v5',
      name: 'Chai & Nena',
      imageUrl:
          'https://plus.unsplash.com/premium_photo-1674406481284-43eba097a291?q=80&w=1170&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D',
      cuisine: 'Traditional Cafe',
      location: Section.A,
      rating: 4.5,
      description: 'Tea, Coffee & Shisha.',
      deliveryTimeMin: 20,
    ),

    Vendor(
      id: 'v6',
      name: 'The Bedouin Brew',
      imageUrl:
          'https://images.unsplash.com/photo-1497935586351-b67a49e012bf?auto=format&fit=crop&w=800&q=80',
      cuisine: 'Coffee',
      location: Section.B,
      rating: 4.9,
      description: 'Specialty coffee roasters.',
      deliveryTimeMin: 10,
    ),
    Vendor(
      id: 'v7',
      name: 'Amman Sweets Co.',
      imageUrl:
          'https://images.unsplash.com/photo-1587314168485-3236d6710814?auto=format&fit=crop&w=800&q=80',
      cuisine: 'Desserts',
      location: Section.B,
      rating: 4.9,
      description: 'Kunafa & Arabic Sweets.',
      deliveryTimeMin: 15,
    ),
    Vendor(
      id: 'v8',
      name: 'Urban Slice',
      imageUrl:
          'https://images.unsplash.com/photo-1513104890138-7c749659a591?auto=format&fit=crop&w=800&q=80',
      cuisine: 'Pizza',
      location: Section.B,
      rating: 4.4,
      description: 'Wood-fired Neapolitan pizza.',
      deliveryTimeMin: 30,
    ),
    Vendor(
      id: 'v9',
      name: 'Crumbs & Butter',
      imageUrl:
          'https://images.unsplash.com/photo-1555507036-ab1f4038808a?q=80&w=1026&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D',
      cuisine: 'Bakery',
      location: Section.B,
      rating: 4.7,
      description: 'Artisan bakery & pastries.',
      deliveryTimeMin: 20,
    ),
    Vendor(
      id: 'v10',
      name: 'Village Gelato',
      imageUrl:
          'https://images.unsplash.com/photo-1501443762994-82bd5dace89a?auto=format&fit=crop&w=800&q=80',
      cuisine: 'Ice Cream',
      location: Section.B,
      rating: 4.8,
      description: 'Italian gelato with local flavors.',
      deliveryTimeMin: 10,
    ),

    Vendor(
      id: 'v11',
      name: 'Petra Grill House',
      imageUrl:
          'https://images.unsplash.com/photo-1529193591184-b1d58069ecdd?auto=format&fit=crop&w=800&q=80',
      cuisine: 'BBQ',
      location: Section.C,
      rating: 4.7,
      description: 'Premium charcoal grilled meats.',
      deliveryTimeMin: 45,
    ),
    Vendor(
      id: 'v12',
      name: 'Spice Route',
      imageUrl:
          'https://images.unsplash.com/photo-1565557623262-b51c2513a641?auto=format&fit=crop&w=800&q=80',
      cuisine: 'Indian',
      location: Section.C,
      rating: 4.5,
      description: 'Curries & Biryanis.',
      deliveryTimeMin: 35,
    ),
    Vendor(
      id: 'v13',
      name: 'The Burger Fort',
      imageUrl:
          'https://images.unsplash.com/photo-1550547660-d9450f859349?auto=format&fit=crop&w=800&q=80',
      cuisine: 'Burgers',
      location: Section.C,
      rating: 4.6,
      description: 'Juicy gourmet burgers.',
      deliveryTimeMin: 25,
    ),
    Vendor(
      id: 'v14',
      name: 'Sakura Sushi',
      imageUrl:
          'https://images.unsplash.com/photo-1579871494447-9811cf80d66c?auto=format&fit=crop&w=800&q=80',
      cuisine: 'Japanese',
      location: Section.C,
      rating: 4.3,
      description: 'Fresh sushi & sashimi.',
      deliveryTimeMin: 30,
    ),
    Vendor(
      id: 'v15',
      name: 'Green Leaf',
      imageUrl:
          'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&w=800&q=80',
      cuisine: 'Healthy',
      location: Section.C,
      rating: 4.8,
      description: 'Salads & Smoothie Bowls.',
      deliveryTimeMin: 20,
    ),
  ];

  // --- 15 UNIQUE MENUS ---
  List<MenuItem> getMenuForVendor(String vendorId) {
    switch (vendorId) {
      // 1. Sufra Al Hujrah
      case 'v1':
        return [
          _item(
            vendorId,
            'Mansaf',
            'Lamb cooked in jameed with rice',
            12.0,
            'Mains',
            [_sidesOptions],
          ),
          _item(
            vendorId,
            'Musakhan',
            'Roasted chicken with sumac',
            8.5,
            'Mains',
            [_sidesOptions],
          ),
          _item(
            vendorId,
            'Hummus & Meat',
            'Creamy hummus with lamb',
            4.5,
            'Starters',
            [],
          ),
          _item(
            vendorId,
            'Fattoush',
            'Fresh salad with pomegranate',
            3.0,
            'Starters',
            [],
          ),
          _item(
            vendorId,
            'Arabic Tea',
            'With mint and sage',
            1.5,
            'Drinks',
            [],
          ),
        ];
      // 2. Zaytoon & Teen
      case 'v2':
        return [
          _item(
            vendorId,
            'Zaatar Manakish',
            'Thyme and olive oil',
            1.5,
            'Bakery',
            [],
          ),
          _item(vendorId, 'Cheese Manakish', 'Akkawi cheese', 2.0, 'Bakery', [
            _extraOptions,
          ]),
          _item(
            vendorId,
            'Halloumi Plate',
            'Grilled with tomatoes',
            4.0,
            'Mains',
            [],
          ),
          _item(
            vendorId,
            'Labneh',
            'Fresh with olive oil',
            3.0,
            'Starters',
            [],
          ),
        ];
      // 3. Beit Al-Sitti
      case 'v3':
        return [
          _item(
            vendorId,
            'Warak Enab',
            'Stuffed vine leaves',
            5.0,
            'Mains',
            [],
          ),
          _item(vendorId, 'Kibbeh Labanieh', 'In yogurt sauce', 7.5, 'Mains', [
            _sidesOptions,
          ]),
          _item(vendorId, 'Maqluba', 'Upside down rice dish', 9.0, 'Mains', []),
          _item(
            vendorId,
            'Lentil Soup',
            'Traditional recipe',
            2.5,
            'Starters',
            [],
          ),
        ];
      // 4. Al-Quds Falafel
      case 'v4':
        return [
          _item(
            vendorId,
            'Falafel Sandwich',
            'Classic kaak bread',
            1.0,
            'Sandwiches',
            [_extraOptions],
          ),
          _item(
            vendorId,
            'Hummus Plate',
            'With falafel on side',
            2.0,
            'Plates',
            [],
          ),
          _item(
            vendorId,
            'Family Box',
            '20 pcs falafel + dip',
            3.5,
            'Family',
            [],
          ),
          _item(vendorId, 'Foul Mudammas', 'Fava beans dip', 2.0, 'Plates', []),
        ];
      // 5. Chai & Nena
      case 'v5':
        return [
          _item(
            vendorId,
            'Turkish Coffee',
            'Strong & Cardamom',
            1.5,
            'Coffee',
            [],
          ),
          _item(
            vendorId,
            'Sahlab',
            'Winter warm milk drink',
            2.5,
            'Hot Drinks',
            [],
          ),
          _item(
            vendorId,
            'Mint Lemonade',
            'Frozen slushy',
            3.0,
            'Cold Drinks',
            [_sizeOptions],
          ),
          _item(vendorId, 'Shisha', 'Double Apple', 8.0, 'Experience', []),
        ];
      // 6. The Bedouin Brew
      case 'v6':
        return [
          _item(
            vendorId,
            'Bedouin Latte',
            'Cardamom infused',
            3.5,
            'Hot Coffee',
            [_sizeOptions, _coffeeOptions],
          ),
          _item(
            vendorId,
            'Spanish Latte',
            'Sweet condensed milk',
            4.0,
            'Hot Coffee',
            [_sizeOptions, _coffeeOptions],
          ),
          _item(vendorId, 'Cold Brew', '12h steeped', 3.5, 'Cold Coffee', [
            _sizeOptions,
          ]),
          _item(vendorId, 'V60', 'Ethiopian beans', 4.5, 'Brew Bar', []),
        ];
      // 7. Amman Sweets
      case 'v7':
        return [
          _item(vendorId, 'Kunafa', 'Cheese & Syrup', 3.5, 'Traditional', [
            _extraOptions,
          ]),
          _item(
            vendorId,
            'Baklava Mix',
            'Pistachio assortment',
            5.0,
            'Traditional',
            [],
          ),
          _item(vendorId, 'Warbat', 'Cream filled', 2.0, 'Traditional', []),
          _item(
            vendorId,
            'Awameh',
            'Dough balls in syrup',
            1.5,
            'Traditional',
            [],
          ),
        ];
      // 8. Urban Slice
      case 'v8':
        return [
          _item(vendorId, 'Margherita', 'Tomato & Mozzarella', 6.0, 'Pizza', [
            _extraOptions,
          ]),
          _item(vendorId, 'Pepperoni', 'Beef pepperoni', 7.5, 'Pizza', [
            _extraOptions,
          ]),
          _item(
            vendorId,
            'Truffle Funghi',
            'White base & truffle',
            9.0,
            'Pizza',
            [_extraOptions],
          ),
          _item(
            vendorId,
            'Garlic Knots',
            'Served with marinara',
            3.0,
            'Sides',
            [],
          ),
        ];
      // 9. Crumbs & Butter
      case 'v9':
        return [
          _item(vendorId, 'Croissant', 'Plain butter', 2.0, 'Pastry', []),
          _item(
            vendorId,
            'Almond Croissant',
            'Filled with cream',
            2.5,
            'Pastry',
            [],
          ),
          _item(
            vendorId,
            'Turkey Sandwich',
            'Sourdough bread',
            4.5,
            'Sandwich',
            [_extraOptions],
          ),
          _item(vendorId, 'Cheesecake', 'New York style', 4.0, 'Dessert', []),
        ];
      // 10. Hujrah Gelato
      case 'v10':
        return [
          _item(vendorId, 'Pistachio', 'Bronte pistachios', 2.5, 'Scoops', [
            _sizeOptions,
          ]),
          _item(vendorId, 'Dark Chocolate', '70% Cocoa', 2.5, 'Scoops', [
            _sizeOptions,
          ]),
          _item(vendorId, 'Lemon Sorbet', 'Dairy free', 2.5, 'Scoops', [
            _sizeOptions,
          ]),
          _item(vendorId, 'Waffle Cone', 'Freshly made', 3.5, 'Combo', []),
        ];
      // 11. Petra Grill
      case 'v11':
        return [
          _item(vendorId, 'Mixed Grill', '3 skewers + sides', 12.0, 'Plates', [
            _sidesOptions,
          ]),
          _item(vendorId, 'Shish Tawook', 'Marinated chicken', 8.0, 'Plates', [
            _sidesOptions,
          ]),
          _item(vendorId, 'Lamb Chops', '4 pieces', 14.0, 'Plates', [
            _sidesOptions,
          ]),
          _item(
            vendorId,
            'Kebab Sandwich',
            'In shrak bread',
            4.5,
            'Sandwiches',
            [],
          ),
        ];
      // 12. Spice Route
      case 'v12':
        return [
          _item(vendorId, 'Butter Chicken', 'Creamy curry', 7.0, 'Curry', [
            _sidesOptions,
          ]),
          _item(vendorId, 'Biryani', 'Chicken spiced rice', 6.0, 'Rice', []),
          _item(vendorId, 'Garlic Naan', 'Tandoor baked', 1.0, 'Bread', []),
          _item(vendorId, 'Samosa', 'Veggie filled', 2.0, 'Starters', []),
        ];
      // 13. The Burger Fort
      case 'v13':
        return [
          _item(vendorId, 'Classic Wagyu', 'Cheese & Sauce', 8.0, 'Burgers', [
            _extraOptions,
            _sidesOptions,
          ]),
          _item(vendorId, 'Truffle Mushroom', 'Swiss cheese', 9.5, 'Burgers', [
            _extraOptions,
            _sidesOptions,
          ]),
          _item(vendorId, 'Spicy Crispy', 'Chicken breast', 7.0, 'Burgers', [
            _extraOptions,
            _sidesOptions,
          ]),
          _item(vendorId, 'Onion Rings', 'Beer battered', 3.0, 'Sides', []),
        ];
      // 14. Sakura Sushi
      case 'v14':
        return [
          _item(vendorId, 'California Roll', 'Crab & Avocado', 6.0, 'Maki', []),
          _item(vendorId, 'Salmon Sashimi', '4 slices', 8.0, 'Sashimi', []),
          _item(vendorId, 'Spicy Tuna', 'Fresh tuna', 7.0, 'Maki', []),
          _item(vendorId, 'Edamame', 'Sea salt', 3.0, 'Starters', []),
        ];
      // 15. Green Leaf
      case 'v15':
        return [
          _item(vendorId, 'Quinoa Salad', 'Pomegranate & Feta', 5.0, 'Salads', [
            _extraOptions,
          ]),
          _item(vendorId, 'Caesar Salad', 'Grilled chicken', 6.0, 'Salads', [
            _extraOptions,
          ]),
          _item(vendorId, 'Green Glow', 'Spinach & Apple', 3.5, 'Smoothies', [
            _sizeOptions,
          ]),
          _item(vendorId, 'Acai Bowl', 'Granola & Fruit', 7.0, 'Bowls', []),
        ];
      default:
        return [];
    }
  }

  // Helper to create item with defaults
  MenuItem _item(
    String vid,
    String name,
    String desc,
    double price,
    String cat,
    List<MenuOptionGroup> opts,
  ) {
    // Generate a consistent placeholder if no real image available logic used (simplified for brevity)
    // Using a generic food placeholder based on category keyword
    String img =
        'https://placehold.co/200x200?text=${name.replaceAll(" ", "+")}';

    // Manual map for better visuals based on category/name keywords
    if (name.contains("Mansaf")) {
      img =
          'https://images.unsplash.com/photo-1604382354936-07c5d9983bd3?auto=format&fit=crop&w=400&q=80';
    } else if (name.contains("Pizza"))
      img =
          'https://images.unsplash.com/photo-1574071318508-1cdbab80d002?auto=format&fit=crop&w=400&q=80';
    else if (name.contains("Burger"))
      img =
          'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?auto=format&fit=crop&w=400&q=80';
    else if (name.contains("Sushi"))
      img =
          'https://images.unsplash.com/photo-1579871494447-9811cf80d66c?auto=format&fit=crop&w=400&q=80';
    else if (name.contains("Coffee") || name.contains("Latte"))
      img =
          'https://images.unsplash.com/photo-1497935586351-b67a49e012bf?auto=format&fit=crop&w=400&q=80';
    else if (name.contains("Salad"))
      img =
          'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&w=400&q=80';

    return MenuItem(
      id: '${vid}_${name.hashCode}',
      vendorId: vid,
      name: name,
      description: desc,
      price: price,
      imageUrl: img,
      category: cat,
      optionGroups: opts,
    );
  }
}

// --- VENDOR NOTIFIER ---
class VendorNotifier extends StateNotifier<List<Vendor>> {
  final MockFoodRepository _repo;
  List<Vendor> _allVendors = [];
  String _searchQuery = "";
  String _filterCategory = "All";

  VendorNotifier(this._repo) : super([]) {
    _allVendors = _repo.allVendors;
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final favIds = prefs.getStringList('fav_vendors') ?? [];
      _allVendors = _allVendors
          .map((v) => v.copyWith(isFavorite: favIds.contains(v.id)))
          .toList();
      _applyFilters();
    } catch (_) {
      state = _allVendors;
    }
  }

  Future<void> toggleFavorite(String vendorId) async {
    _allVendors = _allVendors
        .map(
          (v) => v.id == vendorId ? v.copyWith(isFavorite: !v.isFavorite) : v,
        )
        .toList();
    _applyFilters();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        'fav_vendors',
        _allVendors.where((v) => v.isFavorite).map((v) => v.id).toList(),
      );
    } catch (_) {}
  }

  void setSearch(String q) {
    _searchQuery = q;
    _applyFilters();
  }

  void setFilter(String c) {
    _filterCategory = c;
    _applyFilters();
  }

  void _applyFilters() {
    state = _allVendors.where((v) {
      final matchesSearch = v.name.toLowerCase().contains(
        _searchQuery.toLowerCase(),
      );
      final matchesCat =
          _filterCategory == "All" || v.cuisine.contains(_filterCategory);
      return matchesSearch && matchesCat;
    }).toList();
  }
}

final vendorProvider = StateNotifierProvider<VendorNotifier, List<Vendor>>(
  (ref) => VendorNotifier(ref.watch(foodRepositoryProvider)),
);

// --- CART NOTIFIER ---
class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]);

  void addToCart(
    MenuItem item, {
    int quantity = 1,
    List<MenuOption> options = const [],
    String note = '',
  }) {
    // Unique key based on ID + Options
    final index = state.indexWhere((c) {
      if (c.menuItem.id != item.id) return false;
      if (c.selectedOptions.length != options.length) return false;
      final n1 = c.selectedOptions.map((o) => o.name).toSet();
      final n2 = options.map((o) => o.name).toSet();
      return n1.containsAll(n2);
    });

    if (index != -1) {
      state = [
        for (int i = 0; i < state.length; i++)
          if (i == index)
            CartItem(
              menuItem: item,
              quantity: state[i].quantity + quantity,
              selectedOptions: options,
              note: note,
            )
          else
            state[i],
      ];
    } else {
      state = [
        ...state,
        CartItem(
          menuItem: item,
          quantity: quantity,
          selectedOptions: options,
          note: note,
        ),
      ];
    }
  }

  void addItemsFromHistory(List<CartItem> items) {
    for (var i in items) {
      addToCart(
        i.menuItem,
        quantity: i.quantity,
        options: i.selectedOptions,
        note: i.note,
      );
    }
  }

  void removeFromCart(CartItem item) {
    if (item.quantity > 1) {
      state = state
          .map(
            (c) => c == item
                ? CartItem(
                    menuItem: c.menuItem,
                    quantity: c.quantity - 1,
                    selectedOptions: c.selectedOptions,
                    note: c.note,
                  )
                : c,
          )
          .toList();
    } else {
      state = state.where((c) => c != item).toList();
    }
  }

  void clearCart() => state = [];
  double get totalItemsPrice =>
      state.fold(0, (sum, item) => sum + item.totalPrice);
}

final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>(
  (ref) => CartNotifier(),
);

// --- ORDER NOTIFIER ---
class OrderNotifier extends StateNotifier<List<MasterOrder>> {
  OrderNotifier() : super([]) {
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final s = prefs.getString('user_orders');
      if (s != null) {
        state = (jsonDecode(s) as List)
            .map((e) => MasterOrder.fromMap(e))
            .toList();
      }
    } catch (_) {}
  }

  OrderStatus getStatusForOrder(MasterOrder order) {
    final diff = DateTime.now().difference(order.placedAt).inSeconds;
    if (diff < 20) return OrderStatus.pending;
    if (diff < 40) return OrderStatus.preparing;
    if (diff < 60) return OrderStatus.delivering;
    return OrderStatus.delivered;
  }

  Future<void> placeOrder({
    required String userName,
    required String userPhone,
    required Section userLocation,
    required String note,
    required PaymentMethod paymentMethod,
    required List<CartItem> cartItems,
    required List<Vendor> vendors,
    required double discountAmount, // NEW ARGUMENT
    String? promoCode, // NEW ARGUMENT
  }) async {
    if (cartItems.isEmpty) return;

    // Group by Vendor
    final grouped = <String, List<CartItem>>{};
    double itemsTotal = 0;
    for (var i in cartItems) {
      if (!grouped.containsKey(i.menuItem.vendorId)) {
        grouped[i.menuItem.vendorId] = [];
      }
      grouped[i.menuItem.vendorId]!.add(i);
      itemsTotal += i.totalPrice;
    }

    List<SubOrder> subs = [];
    double deliveryFee = 0;

    grouped.forEach((vid, items) {
      final v = vendors.firstWhere(
        (v) => v.id == vid,
        orElse: () => Vendor(
          id: '?',
          name: 'Unknown',
          imageUrl: '',
          cuisine: '',
          location: Section.A,
          rating: 0,
        ),
      );
      deliveryFee += (v.location == userLocation)
          ? 1.0
          : 3.0; // Cumulative Logic
      subs.add(SubOrder(vendorId: vid, vendorName: v.name, items: items));
    });

    final order = MasterOrder(
      id: const Uuid().v4(),
      userId: 'u1',
      userName: userName,
      userPhone: userPhone,
      userLocation: userLocation,
      note: note,
      paymentMethod: paymentMethod,
      totalAmount: itemsTotal + deliveryFee,
      discountAmount: discountAmount, // SAVE
      promoCode: promoCode, // SAVE
      deliveryFee: deliveryFee,
      placedAt: DateTime.now(),
      subOrders: subs,
    );

    state = [order, ...state];
    final prefs = await SharedPreferences.getInstance();
    prefs.setString(
      'user_orders',
      jsonEncode(state.map((e) => e.toMap()).toList()),
    );
  }
}

final orderProvider = StateNotifierProvider<OrderNotifier, List<MasterOrder>>(
  (ref) => OrderNotifier(),
);
