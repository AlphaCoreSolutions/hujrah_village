import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/village_repository.dart';
import '../../data/models/section_model.dart';

// 1. The Repository Provider (Read-only)
final villageRepositoryProvider = Provider((ref) => VillageRepository());

// 2. The State Notifier (Logic)
class SectionNotifier extends StateNotifier<List<VillageSection>> {
  final VillageRepository _repo;

  // TRACKING VARIABLE: Remembers which item we just unlocked
  String? _lastInteractedId;

  SectionNotifier(this._repo) : super(_repo.getSections());

  // The Magic Toggle: Open Random -> Close Specific -> Repeat
  void toggleRandomSection() {
    // 1. If we previously unlocked something, RELOCK IT first to clear the board.
    if (_lastInteractedId != null) {
      final section = state.firstWhere(
        (s) => s.id == _lastInteractedId,
        orElse: () => state[0],
      );

      // If it is currently unlocked, lock it back
      if (!section.isLocked) {
        _repo.setSectionLock(_lastInteractedId!, true);

        // Update state to trigger UI animation (Closing)
        state = List.from(_repo.getSections());

        _lastInteractedId = null; // Reset cycle
        return; // Stop here. User needs to click again to open a new one.
      }
    }

    // 2. If nothing is pending, PICK A NEW RANDOM LOCKED SECTION
    final lockedSections = state.where((s) => s.isLocked).toList();

    if (lockedSections.isNotEmpty) {
      final random = Random();
      final target = lockedSections[random.nextInt(lockedSections.length)];

      _repo.setSectionLock(target.id, false); // Unlock it
      _lastInteractedId = target.id; // Remember ID to re-lock it next time

      // Update state to trigger UI animation (Opening)
      state = List.from(_repo.getSections());
    } else {
      // Edge case: If everything is already open (e.g. manually),
      // just pick a random non-food item to lock for fun.
      final openSections = state
          .where((s) => s.type != SectionType.food)
          .toList();
      if (openSections.isNotEmpty) {
        final random = Random();
        final target = openSections[random.nextInt(openSections.length)];

        _repo.setSectionLock(target.id, true);
        _lastInteractedId = null; // Reset tracking
        state = List.from(_repo.getSections());
      }
    }
  }

  // Kept for backward compatibility if you still use the key icon for "Toggle All"
  void toggleLockDebug() {
    bool isCurrentlyUnlocked = state.every((s) => !s.isLocked);
    _repo.toggleAllLocks(isCurrentlyUnlocked);
    state = List.from(_repo.getSections());
  }
}

// 3. The Provider for the UI
final villageSectionsProvider =
    StateNotifierProvider<SectionNotifier, List<VillageSection>>((ref) {
      return SectionNotifier(ref.watch(villageRepositoryProvider));
    });
