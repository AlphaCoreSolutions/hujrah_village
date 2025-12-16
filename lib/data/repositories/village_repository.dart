import 'package:flutter/material.dart';
import '../models/section_model.dart';
import '../../core/theme/app_colors.dart';

class VillageRepository {
  // Singleton pattern
  static final VillageRepository _instance = VillageRepository._internal();
  factory VillageRepository() => _instance;
  VillageRepository._internal();

  // The Data Source
  final List<VillageSection> _sections = [
    VillageSection(
      id: '1',
      titleEn: 'Food & Beverages',
      titleAr: 'المطاعم والمقاهي',
      type: SectionType.food,
      themeColor: AppColors.foodSection, // Ensure this maps to Orange
      isLocked: false, // Always open
      iconPath: 'assets/icons/food_icon.png',
    ),
    VillageSection(
      id: '2',
      titleEn: 'Kids Area',
      titleAr: 'منطقة الأطفال',
      type: SectionType.kids,
      themeColor: AppColors.kidsSection, // Pink
      isLocked: true,
      iconPath: 'assets/icons/kids_icon.png',
    ),
    VillageSection(
      id: '3',
      titleEn: 'Entertainment',
      titleAr: 'الترفيه',
      type: SectionType.entertainment,
      themeColor: AppColors.entertainmentSection, // Purple/Blue
      isLocked: true,
      iconPath: 'assets/icons/entertainment_icon.png',
    ),
    VillageSection(
      id: '4',
      titleEn: 'Flights & Booking',
      titleAr: 'حجوزات الطيران',
      type: SectionType.flight,
      themeColor: AppColors.flightSection, // Light Blue
      isLocked: true,
      iconPath: 'assets/icons/flight_icon.png',
    ),
    VillageSection(
      id: '5',
      titleEn: 'Family Gathering',
      titleAr: 'لمة العيلة',
      type: SectionType.family,
      themeColor: AppColors.familySection, // Dark Blue
      isLocked: true,
      iconPath: 'assets/icons/family_icon.png',
    ),
    // NEW SECTION
    VillageSection(
      id: '6',
      titleEn: 'Parking & EV',
      titleAr: 'المواقف',
      type: SectionType.parking, // Ensure SectionType enum has .parking
      themeColor: Colors.teal, // Distinct color for Parking
      isLocked: true,
      iconPath: 'assets/icons/parking.png',
    ),
  ];

  List<VillageSection> getSections() => _sections;

  // Toggle a specific section's lock state
  void setSectionLock(String id, bool isLocked) {
    final index = _sections.indexWhere((s) => s.id == id);
    if (index != -1) {
      _sections[index].isLocked = isLocked;
    }
  }

  // Legacy method (optional, kept if needed for other tests)
  void toggleAllLocks(bool unlockAll) {
    for (var section in _sections) {
      if (section.type != SectionType.food) {
        section.isLocked = !unlockAll;
      }
    }
  }
}
