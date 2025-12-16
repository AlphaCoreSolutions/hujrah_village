import 'package:flutter/material.dart';

enum SectionType { food, kids, entertainment, flight, family, parking }

class VillageSection {
  final String id;
  final String titleEn;
  final String titleAr;
  final SectionType type;
  final Color themeColor;
  bool isLocked;
  final String iconPath;

  VillageSection({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    required this.type,
    required this.themeColor,
    this.isLocked = true, // Default to locked
    required this.iconPath,
  });
}
