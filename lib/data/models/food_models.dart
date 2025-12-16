import 'package:flutter/material.dart';

// --- ENUMS ---
enum OrderStatus { pending, preparing, delivering, delivered }

enum Section { A, B, C }

enum PaymentMethod { card, cash }

// --- PROMO ---
class Promo {
  final String id;
  final String code; // The text to type (e.g., "COFFEE50")
  final String title;
  final String subtitle;
  final String imageUrl;
  final String vendorId; // If empty, applies to ALL vendors
  final double discountPercent; // 0.0 to 1.0 (e.g., 0.5 for 50%)
  final int maxUsages; // How many times it can be used total (mock logic)

  Promo({
    required this.id,
    required this.code,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.vendorId,
    required this.discountPercent,
    required this.maxUsages,
  });
}

// --- VENDOR (Now with Operating Hours) ---
class Vendor {
  final String id;
  final String name;
  final String imageUrl;
  final String cuisine;
  final Section location;
  final double rating;
  final String description;
  final int deliveryTimeMin;
  final bool isFavorite;
  final TimeOfDay openTime; // NEW
  final TimeOfDay closeTime; // NEW

  Vendor({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.cuisine,
    required this.location,
    required this.rating,
    this.description = "Authentic flavors of Hujrah.",
    this.deliveryTimeMin = 20,
    this.isFavorite = false,
    this.openTime = const TimeOfDay(hour: 8, minute: 0),
    this.closeTime = const TimeOfDay(hour: 23, minute: 0),
  });

  Vendor copyWith({bool? isFavorite}) {
    return Vendor(
      id: id,
      name: name,
      imageUrl: imageUrl,
      cuisine: cuisine,
      location: location,
      rating: rating,
      description: description,
      deliveryTimeMin: deliveryTimeMin,
      isFavorite: isFavorite ?? this.isFavorite,
      openTime: openTime,
      closeTime: closeTime,
    );
  }

  // Helper to check if open
  bool get isOpen {
    final now = TimeOfDay.now();
    final double nowDouble = now.hour + now.minute / 60.0;
    final double openDouble = openTime.hour + openTime.minute / 60.0;
    final double closeDouble = closeTime.hour + closeTime.minute / 60.0;
    return nowDouble >= openDouble && nowDouble <= closeDouble;
  }
}

// --- MENU OPTIONS (Customization) ---
class MenuOption {
  final String name;
  final double price;
  MenuOption({required this.name, required this.price});

  Map<String, dynamic> toMap() => {'name': name, 'price': price};
  factory MenuOption.fromMap(Map<String, dynamic> map) =>
      MenuOption(name: map['name'], price: map['price']);
}

class MenuOptionGroup {
  final String title;
  final bool isMultiSelect; // Radio vs Checkbox
  final bool isRequired;
  final List<MenuOption> options;

  MenuOptionGroup({
    required this.title,
    required this.isMultiSelect,
    required this.isRequired,
    required this.options,
  });
}

// --- MENU ITEM (With Categories & Options) ---
class MenuItem {
  final String id;
  final String vendorId;
  final String name;
  final String? description;
  final double price;
  final String imageUrl;
  final String category; // NEW: "Starters", "Mains"
  final List<MenuOptionGroup> optionGroups; // NEW: Customization

  MenuItem({
    required this.id,
    required this.vendorId,
    required this.name,
    this.description,
    required this.price,
    required this.imageUrl,
    required this.category,
    this.optionGroups = const [],
  });

  Map<String, dynamic> toMap() => {
    'id': id, 'vendorId': vendorId, 'name': name, 'price': price,
    'imageUrl': imageUrl, 'description': description, 'category': category,
    // Note: We don't need to persist option definitions in cart, just the selected ones.
  };

  factory MenuItem.fromMap(Map<String, dynamic> map) => MenuItem(
    id: map['id'] ?? '',
    vendorId: map['vendorId'] ?? '',
    name: map['name'] ?? '',
    description: map['description'],
    price: (map['price'] as num?)?.toDouble() ?? 0.0,
    imageUrl: map['imageUrl'] ?? '',
    category: map['category'] ?? 'General',
  );
}

// --- CART ITEM (With Selections) ---
class CartItem {
  final MenuItem menuItem;
  final int quantity;
  final List<MenuOption> selectedOptions; // NEW
  final String note; // NEW

  CartItem({
    required this.menuItem,
    required this.quantity,
    this.selectedOptions = const [],
    this.note = '',
  });

  double get totalPrice {
    double optionsTotal = selectedOptions.fold(
      0,
      (sum, opt) => sum + opt.price,
    );
    return (menuItem.price + optionsTotal) * quantity;
  }

  Map<String, dynamic> toMap() => {
    'menuItem': menuItem.toMap(),
    'quantity': quantity,
    'selectedOptions': selectedOptions.map((x) => x.toMap()).toList(),
    'note': note,
  };

  factory CartItem.fromMap(Map<String, dynamic> map) => CartItem(
    menuItem: MenuItem.fromMap(map['menuItem']),
    quantity: map['quantity'] ?? 1,
    selectedOptions: List<MenuOption>.from(
      (map['selectedOptions'] ?? []).map((x) => MenuOption.fromMap(x)),
    ),
    note: map['note'] ?? '',
  );
}

// --- ORDER MODELS (Standard) ---
class MasterOrder {
  final String id;
  final String userId;
  final String userName;
  final String userPhone;
  final Section userLocation;
  final String note;
  final PaymentMethod paymentMethod;
  final double totalAmount;
  final double deliveryFee;
  final DateTime placedAt;
  final List<SubOrder> subOrders;
  final double discountAmount; // NEW
  final String? promoCode; // NEW

  MasterOrder({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userPhone,
    required this.userLocation,
    required this.note,
    required this.paymentMethod,
    required this.totalAmount,
    required this.deliveryFee,
    required this.placedAt,
    required this.subOrders,
    required this.discountAmount,
    this.promoCode,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'userId': userId,
    'userName': userName,
    'userPhone': userPhone,
    'userLocation': userLocation.index,
    'note': note,
    'paymentMethod': paymentMethod.index,
    'totalAmount': totalAmount,
    'deliveryFee': deliveryFee,
    'placedAt': placedAt.toIso8601String(),
    'subOrders': subOrders.map((x) => x.toMap()).toList(),
    'discountAmount': discountAmount,
    'promoCode': promoCode,
  };

  factory MasterOrder.fromMap(Map<String, dynamic> map) => MasterOrder(
    id: map['id'],
    userId: map['userId'],
    userName: map['userName'],
    userPhone: map['userPhone'],
    userLocation: Section.values[map['userLocation']],
    note: map['note'],
    paymentMethod: PaymentMethod.values[map['paymentMethod']],
    totalAmount: map['totalAmount'],
    deliveryFee: map['deliveryFee'],
    placedAt: DateTime.parse(map['placedAt']),
    subOrders: List<SubOrder>.from(
      map['subOrders'].map((x) => SubOrder.fromMap(x)),
    ),
    discountAmount: map['discountAmount'],
    promoCode: map['promoCode'],
  );
}

class SubOrder {
  final String vendorId;
  final String vendorName;
  final List<CartItem> items;
  SubOrder({
    required this.vendorId,
    required this.vendorName,
    required this.items,
  });

  Map<String, dynamic> toMap() => {
    'vendorId': vendorId,
    'vendorName': vendorName,
    'items': items.map((x) => x.toMap()).toList(),
  };
  factory SubOrder.fromMap(Map<String, dynamic> map) => SubOrder(
    vendorId: map['vendorId'],
    vendorName: map['vendorName'],
    items: List<CartItem>.from(map['items'].map((x) => CartItem.fromMap(x))),
  );
}
