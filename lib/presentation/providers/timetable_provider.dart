import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:academic_timetable/data/repositories/timetable_repository_impl.dart';
import 'package:academic_timetable/domain/repositories/timetable_repository.dart';
import 'package:academic_timetable/data/models/unit_model.dart';
import 'package:academic_timetable/data/models/class_schedule_model.dart';
import 'package:hooks_riverpod/legacy.dart';

// Async provider for Hive initialization
final hiveInitializerProvider = FutureProvider<void>((ref) async {
  // Hive is already initialized in main.dart, this is just a safety check
  if (!Hive.isBoxOpen('units')) {
    throw Exception('Hive boxes not initialized');
  }
});

// Provider for Hive boxes with error handling
final unitsBoxProvider = Provider<Box<UnitModel>>((ref) {
  try {
    return Hive.box<UnitModel>('units');
  } catch (e) {
    throw Exception('Units box not available: $e');
  }
});

final scheduleBoxProvider = Provider<Box<ClassScheduleModel>>((ref) {
  try {
    return Hive.box<ClassScheduleModel>('schedules');
  } catch (e) {
    throw Exception('Schedule box not available: $e');
  }
});

final completedUnitsBoxProvider = Provider<Box<String>>((ref) {
  try {
    return Hive.box<String>('completed_units');
  } catch (e) {
    throw Exception('Completed units box not available: $e');
  }
});

// Repository provider with dependency on hive initialization
final timetableRepositoryProvider = Provider<TimetableRepository>((ref) {
  // Ensure Hive is initialized
  ref.watch(hiveInitializerProvider);

  final unitsBox = ref.watch(unitsBoxProvider);
  final scheduleBox = ref.watch(scheduleBoxProvider);
  final completedUnitsBox = ref.watch(completedUnitsBoxProvider);

  return TimetableRepositoryImpl(
    unitsBox: unitsBox,
    scheduleBox: scheduleBox,
    completedUnitsBox: completedUnitsBox,
  );
});

// Other providers with error handling
final availableUnitsProvider = FutureProvider<List<UnitModel>>((ref) async {
  try {
    final repository = ref.watch(timetableRepositoryProvider);
    return await repository.getAvailableUnits();
  } catch (e) {
    throw Exception('Failed to get available units: $e');
  }
});

final completedUnitsProvider = FutureProvider<List<String>>((ref) async {
  try {
    final repository = ref.watch(timetableRepositoryProvider);
    return await repository.getCompletedUnits();
  } catch (e) {
    throw Exception('Failed to get completed units: $e');
  }
});

final timetableProvider = FutureProvider<List<ClassScheduleModel>>((ref) async {
  try {
    final repository = ref.watch(timetableRepositoryProvider);
    return await repository.getTimetable();
  } catch (e) {
    throw Exception('Failed to get timetable: $e');
  }
});

final allUnitsProvider = FutureProvider<List<UnitModel>>((ref) async {
  try {
    final repository = ref.watch(timetableRepositoryProvider);
    return await repository.getAllUnits();
  } catch (e) {
    throw Exception('Failed to get all units: $e');
  }
});

final unitEditProvider = StateProvider<UnitModel?>((ref) => null);

final unitUpdateProvider = FutureProvider.autoDispose.family<void, UnitModel>((
  ref,
  unit,
) async {
  final repository = ref.watch(timetableRepositoryProvider);
  await repository.updateUnit(unit);
  ref.invalidate(allUnitsProvider);
});

final unitAddProvider = FutureProvider.autoDispose.family<void, UnitModel>((
  ref,
  unit,
) async {
  final repository = ref.watch(timetableRepositoryProvider);
  await repository.addUnit(unit);
  ref.invalidate(allUnitsProvider);
});

final updateUnitsOfferingProvider = FutureProvider.autoDispose
    .family<void, ({List<String> unitIds, bool isOffered})>((
      ref,
      params,
    ) async {
      final repository = ref.watch(timetableRepositoryProvider);
      await repository.updateUnitsOffering(params.unitIds, params.isOffered);
      ref.invalidate(availableUnitsProvider);
      ref.invalidate(allUnitsProvider);
    });

// Add these providers to your timetable_provider.dart file

/// Provider for eligible units (units user can take)
final eligibleUnitsProvider = FutureProvider<List<UnitModel>>((ref) async {
  final repository = ref.read(timetableRepositoryProvider);
  return repository.getEligibleUnits();
});

/// Provider to cache schedules for all eligible units
final eligibleUnitsSchedulesProvider =
    FutureProvider<Map<String, List<ClassScheduleModel>>>((ref) async {
      final repository = ref.read(timetableRepositoryProvider);
      final eligibleUnits = await ref.watch(eligibleUnitsProvider.future);
      final eligibleUnitCodes = eligibleUnits.map((unit) => unit.code).toList();

      print(
        '[DEBUG] eligibleUnitsSchedulesProvider: Fetching schedules for ${eligibleUnitCodes.length} eligible units',
      );

      final schedules = await repository.getScheduleForUnits(eligibleUnitCodes);

      // Group schedules by unit code for easy lookup
      final schedulesByUnitCode = <String, List<ClassScheduleModel>>{};
      for (final schedule in schedules) {
        schedulesByUnitCode
            .putIfAbsent(schedule.unitCode, () => [])
            .add(schedule);
      }

      print(
        '[DEBUG] eligibleUnitsSchedulesProvider: Found schedules for ${schedulesByUnitCode.length} units',
      );
      return schedulesByUnitCode;
    });

/// Provider for selected units for current semester
final selectedUnitsProvider = FutureProvider<List<String>>((ref) async {
  final repository = ref.read(timetableRepositoryProvider);
  return repository.getSelectedUnitsForSemester();
});

/// Provider to select a unit
final selectUnitProvider = FutureProvider.family<void, String>((
  ref,
  unitId,
) async {
  final repository = ref.read(timetableRepositoryProvider);
  await repository.selectUnitForSemester(unitId);
  // Invalidate to refresh the selected units list
  ref.invalidate(selectedUnitsProvider);
});

/// Provider to deselect a unit
final deselectUnitProvider = FutureProvider.family<void, String>((
  ref,
  unitId,
) async {
  final repository = ref.read(timetableRepositoryProvider);
  await repository.deselectUnitForSemester(unitId);
  // Invalidate to refresh the selected units list
  ref.invalidate(selectedUnitsProvider);
});

/// Provider to clear all selected units
final clearSelectedUnitsProvider = FutureProvider<void>((ref) async {
  final repository = ref.read(timetableRepositoryProvider);
  await repository.clearSelectedUnits();
  // Invalidate to refresh the selected units list
  ref.invalidate(selectedUnitsProvider);
});

/// Provider for schedule of selected units
final selectedUnitsScheduleProvider = FutureProvider<List<ClassScheduleModel>>((
  ref,
) async {
  final repository = ref.read(timetableRepositoryProvider);
  final selectedUnitCodes = await ref.watch(selectedUnitsProvider.future);
  print(
    '[DEBUG] selectedUnitsScheduleProvider: Selected unit codes: $selectedUnitCodes',
  );

  final schedules = await repository.getScheduleForUnits(selectedUnitCodes);
  print(
    '[DEBUG] selectedUnitsScheduleProvider: Retrieved ${schedules.length} schedules',
  );
  return schedules;
});

/// Provider for time conflicts in selected units
final timeConflictsProvider =
    FutureProvider<Map<String, List<ClassScheduleModel>>>((ref) async {
      final repository = ref.read(timetableRepositoryProvider);
      final selectedUnitIds = await ref.watch(selectedUnitsProvider.future);

      // Get unit codes from selected unit IDs
      final allUnits = await repository.getAllUnits();
      final selectedUnitCodes = allUnits
          .where((unit) => selectedUnitIds.contains(unit.id))
          .map((unit) => unit.code)
          .toList();

      return repository.checkTimeConflicts(selectedUnitCodes);
    });

/// Provider for unit recommendations with stats
final unitRecommendationsProvider = FutureProvider<UnitRecommendationStats>((
  ref,
) async {
  final repository = ref.read(timetableRepositoryProvider);
  final eligibleUnits = await repository.getEligibleUnits();
  final selectedUnitIds = await repository.getSelectedUnitsForSemester();
  final completedUnits = await repository.getCompletedUnits();
  final allUnits = await repository.getAllUnits();

  print(
    '[DEBUG] unitRecommendationsProvider: Eligible units count: ${eligibleUnits.length}',
  );
  print(
    '[DEBUG] unitRecommendationsProvider: Eligible unit codes: ${eligibleUnits.map((u) => u.code).toList()}',
  );
  print(
    '[DEBUG] unitRecommendationsProvider: Selected unit IDs: $selectedUnitIds',
  );
  print(
    '[DEBUG] unitRecommendationsProvider: Completed units: $completedUnits',
  );
  print('[DEBUG] unitRecommendationsProvider: Total units: ${allUnits.length}');

  const int maxUnits = 56;
  const int maxUnitsPerSemester = 7;
  final completedUnitsCount = completedUnits.length;
  final selectedUnitsCount = selectedUnitIds.length;
  final totalProgressUnits = (completedUnitsCount + selectedUnitsCount).clamp(
    0,
    maxUnits,
  );
  final completedProgress = ((completedUnitsCount / maxUnits) * 100).round();
  final projectedProgress = ((totalProgressUnits / maxUnits) * 100).round();
  final remainingUnits = (maxUnits - completedUnitsCount - selectedUnitsCount)
      .clamp(0, maxUnits);
  final semestersNeeded = ((remainingUnits) / maxUnitsPerSemester).ceil();

  // Academic calendar definition
  final semesterNames = ['Jan-Apr', 'May-Aug', 'Sep-Dec'];
  DateTime now = DateTime.now();
  int currentYear = now.year;
  int currentMonth = now.month;
  int currentSemesterIndex;
  if (currentMonth >= 1 && currentMonth <= 4) {
    currentSemesterIndex = 0;
  } else if (currentMonth >= 5 && currentMonth <= 8) {
    currentSemesterIndex = 1;
  } else {
    currentSemesterIndex = 2;
  }

  // Calculate the semester and year of completion
  int semestersToGo = semestersNeeded;
  int semesterIndex = currentSemesterIndex;
  int year = currentYear;
  while (semestersToGo > 0) {
    semesterIndex++;
    if (semesterIndex > 2) {
      semesterIndex = 0;
      year++;
    }
    semestersToGo--;
  }
  final expectedSemesterString = '${year} ${semesterNames[semesterIndex]}';
  final stats = UnitRecommendationStats(
    eligibleUnits: eligibleUnits,
    selectedCount: selectedUnitsCount,
    completedCount: completedUnitsCount,
    totalUnits: allUnits.length,
    availableCredits: eligibleUnits.fold(0, (sum, unit) => sum + unit.credits),
    selectedCredits: allUnits
        .where((unit) => selectedUnitIds.contains(unit.id))
        .fold(0, (sum, unit) => sum + unit.credits),
    completedProgress: completedProgress,
    projectedProgress: projectedProgress,
    expectedSemester: expectedSemesterString,
  );

  print(
    '[DEBUG] unitRecommendationsProvider: Stats - eligibleUnits: ${stats.eligibleUnits.length}, selectedCount: ${stats.selectedCount}, completedCount: ${stats.completedCount}, totalUnits: ${stats.totalUnits}, availableCredits: ${stats.availableCredits}, selectedCredits: ${stats.selectedCredits}',
  );
  return stats;
});

/// Model for recommendation statistics
class UnitRecommendationStats {
  final List<UnitModel> eligibleUnits;
  final int selectedCount;
  final int completedCount;
  final int totalUnits;
  final int availableCredits;
  final int selectedCredits;
  final int completedProgress; // percent
  final int projectedProgress; // percent
  final String expectedSemester;

  UnitRecommendationStats({
    required this.eligibleUnits,
    required this.selectedCount,
    required this.completedCount,
    required this.totalUnits,
    required this.availableCredits,
    required this.selectedCredits,
    required this.completedProgress,
    required this.projectedProgress,
    required this.expectedSemester,
  });
}

final specializationStatsProvider = FutureProvider<SpecializationStats>((
  ref,
) async {
  final repository = ref.read(timetableRepositoryProvider);
  final completedUnits = await repository.getCompletedUnits();
  final allUnits = await repository.getAllUnits();

  final completedSpecializationUnits = allUnits.where((unit) {
    return completedUnits.contains(unit.id) &&
        (unit.isSpecializationUnit == true);
  }).toList();

  final availableSpecializationUnits = allUnits.where((unit) {
    return !completedUnits.contains(unit.id) &&
        (unit.isSpecializationUnit == true);
  }).toList();

  return SpecializationStats(
    completedCount: completedSpecializationUnits.length,
    availableCount: availableSpecializationUnits.length,
    maxAllowed: 6,
    completedUnits: completedSpecializationUnits,
    availableUnits: availableSpecializationUnits,
  );
});

class SpecializationStats {
  final int completedCount;
  final int availableCount;
  final int maxAllowed;
  final List<UnitModel> completedUnits;
  final List<UnitModel> availableUnits;

  SpecializationStats({
    required this.completedCount,
    required this.availableCount,
    required this.maxAllowed,
    required this.completedUnits,
    required this.availableUnits,
  });

  bool get canTakeMoreSpecialization => completedCount < maxAllowed;
  int get remainingSlots => maxAllowed - completedCount;
}
