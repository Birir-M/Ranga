import 'dart:io';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import 'package:academic_timetable/domain/repositories/timetable_repository.dart';
import 'package:academic_timetable/data/models/unit_model.dart';
import 'package:academic_timetable/data/models/class_schedule_model.dart';
import 'package:academic_timetable/data/datasources/pdf_parser.dart';
import 'package:academic_timetable/data/datasources/excel_parser.dart';
import 'package:academic_timetable/data/datasources/csv_parser.dart';

class TimeRange {
  final DateTime start;
  final DateTime end;

  TimeRange(this.start, this.end);
}

class TimetableRepositoryImpl implements TimetableRepository {
  final Box<UnitModel> unitsBox;
  final Box<ClassScheduleModel> scheduleBox;
  final Box<String> completedUnitsBox;

  TimetableRepositoryImpl({
    required this.unitsBox,
    required this.scheduleBox,
    required this.completedUnitsBox,
  });

  @override
  Future<void> processRoadmapPdf(File file) async {
    final text = await PdfParser.extractTextFromPdf(file);
    print('[DEBUG] Extracted text:\n$text'); // 🔥 VERY IMPORTANT
    final units = PdfParser.parseRoadmapText(text);

    print('[DEBUG] Parsed ${units.length} units from roadmap PDF');
    for (var unit in units) {
      print('[DEBUG] Parsed Unit: ${unit.code} - ${unit.name}');
    }

    // Clear existing units and add new ones
    await unitsBox.clear();
    for (var unit in units) {
      await unitsBox.put(unit.id, unit);
    }

    print('[DEBUG] Stored ${unitsBox.length} units in Hive box');
  }

  @override
  Future<void> processCurrentSemesterPdf(File file) async {
    final text = await PdfParser.extractTextFromPdf(file);
    print('[DEBUG] Extracted text from current semester PDF:\n$text');

    final currentSemesterUnits = PdfParser.parseCurrentSemesterUnits(text);

    print(
      '[DEBUG] Parsed ${currentSemesterUnits.length} units from current semester PDF: '
      '${currentSemesterUnits.map((u) => "${u.code} - ${u.name}").toList()}',
    );

    // ✅ FIX: Use the injected unitsBox, don't open a new one
    final allUnits = unitsBox.values.toList();
    print('[DEBUG] Total units in unitsBox before update: ${allUnits.length}');

    for (var parsedUnit in currentSemesterUnits) {
      // Check if unit already exists in Hive by CODE (not ID)
      final existingUnit = allUnits.firstWhere(
        (u) =>
            u.code.trim().toUpperCase() == parsedUnit.code.trim().toUpperCase(),
        orElse: () => UnitModel.create(
          code: parsedUnit.code,
          name: parsedUnit.name,
          credits: parsedUnit.credits > 0
              ? parsedUnit.credits
              : 3, // Default to 3 if 0
          semester: 'Current Semester',
        ),
      );

      // Update existing or create new
      final updatedUnit = existingUnit.copyWith(
        name: parsedUnit.name.isNotEmpty ? parsedUnit.name : existingUnit.name,
        credits: parsedUnit.credits > 0
            ? parsedUnit.credits
            : existingUnit.credits,
        isOfferedThisSemester: true, // ✅ This is the crucial line!
      );

      await unitsBox.put(updatedUnit.id, updatedUnit);

      print(
        '[DEBUG] Upserted unit ${updatedUnit.code}: '
        'name="${updatedUnit.name}", credits=${updatedUnit.credits}, '
        'isOfferedThisSemester=${updatedUnit.isOfferedThisSemester}',
      );
    }

    print('[DEBUG] Total units in unitsBox after update: ${unitsBox.length}');

    // Verify the update worked
    final updatedUnits = unitsBox.values
        .where((u) => u.isOfferedThisSemester == true)
        .toList();
    print(
      '[DEBUG] VERIFICATION: ${updatedUnits.length} units now marked as offered this semester',
    );
    for (var unit in updatedUnits) {
      print(
        '[DEBUG] VERIFICATION: ${unit.code} - isOfferedThisSemester: ${unit.isOfferedThisSemester}',
      );
    }
  }

  @override
  Future<void> processTimetableExcel(File file) async {
    final schedules = await ExcelParser.parseTimetable(file);
    print(
      '[DEBUG] processTimetableExcel: Parsed ${schedules.length} schedules',
    );
    for (var schedule in schedules) {
      print(
        '[DEBUG] processTimetableExcel: Schedule - unitCode: ${schedule.unitCode}, day: ${schedule.day}, time: ${schedule.time}, location: ${schedule.location}, type: ${schedule.type}, instructor: ${schedule.instructor}',
      );
    }

    await scheduleBox.clear();
    print('[DEBUG] processTimetableExcel: Cleared scheduleBox');
    for (var schedule in schedules) {
      await scheduleBox.add(schedule);
    }
    print(
      '[DEBUG] processTimetableExcel: Stored ${scheduleBox.length} schedules in scheduleBox',
    );
  }

  @override
  Future<void> processTimetableCsv(File file) async {
    final schedules = await CsvParser.parseTimetable(file);
    print('[DEBUG] processTimetableCsv: Parsed ${schedules.length} schedules');
    for (var schedule in schedules) {
      print(
        '[DEBUG] processTimetableCsv: Schedule - unitCode: ${schedule.unitCode}, unitName: ${schedule.unitName}, day: ${schedule.day}, time: ${schedule.time}, location: ${schedule.location}, type: ${schedule.type}, instructor: ${schedule.instructor}',
      );
    }

    await scheduleBox.clear();
    print('[DEBUG] processTimetableCsv: Cleared scheduleBox');
    for (var schedule in schedules) {
      print(
        '[DEBUG] Storing schedule in Hive: unitCode: ${schedule.unitCode}, unitName: ${schedule.unitName}',
      );
      await scheduleBox.add(schedule);
    }
    print(
      '[DEBUG] processTimetableCsv: Stored ${scheduleBox.length} schedules in scheduleBox',
    );
  }

  @override
  Future<List<UnitModel>> getAvailableUnits() async {
    final allUnits = unitsBox.values.toList();

    // Filter only current semester units (isOfferedThisSemester = true)
    final availableUnits = allUnits.where((unit) {
      final isAvailable = unit.isOfferedThisSemester == true;
      if (isAvailable) {
        print('[DEBUG] getAvailableUnits: Eligible unit: ${unit.code}');
      } else {
        print(
          '[DEBUG] getAvailableUnits: Skipping ${unit.code} - not offered this semester',
        );
      }
      return isAvailable;
    }).toList();

    print(
      '[DEBUG] getAvailableUnits: Found ${availableUnits.length} available units',
    );
    return availableUnits;
  }

  @override
  Future<void> markUnitCompleted(String unitId) async {
    await completedUnitsBox.put(unitId, unitId);

    // Also update the unit model
    final unit = unitsBox.get(unitId);
    if (unit != null) {
      await unitsBox.put(unitId, unit.copyWith(isCompleted: true));
    }
  }

  @override
  Future<List<ClassScheduleModel>> getTimetable() async {
    return scheduleBox.values.toList();
  }

  @override
  Future<List<UnitModel>> getAllUnits() async {
    final allUnits = unitsBox.values.toList();

    print('[DEBUG] Retrieved ${allUnits.length} units from Hive');
    for (var unit in allUnits) {
      print('[DEBUG] Hive Unit: ${unit.code}, ${unit.name}');
    }

    return allUnits;
  }

  @override
  Future<List<String>> getCompletedUnits() async {
    return completedUnitsBox.values.toList();
  }

  @override
  Future<void> unmarkUnitCompleted(String unitId) async {
    await completedUnitsBox.delete(unitId);

    final unit = unitsBox.get(unitId);
    if (unit != null) {
      await unitsBox.put(unitId, unit.copyWith(isCompleted: false));
    }
  }

  @override
  Future<void> updateUnit(UnitModel unit) async {
    await unitsBox.put(unit.id, unit);
  }

  Future<void> addUnit(UnitModel unit) async {
    // Generate a unique ID if not provided
    final unitToAdd = unit.id.isEmpty
        ? unit.copyWith(id: const Uuid().v4())
        : unit;

    // Check if unit already exists by code (not ID)
    final existingUnit = unitsBox.values.firstWhere(
      (u) => u.code == unitToAdd.code,
      orElse: () =>
          UnitModel.create(code: '', name: '', credits: 0, semester: ''),
    );

    if (existingUnit.code.isNotEmpty) {
      throw Exception('Unit with code ${unitToAdd.code} already exists');
    }

    await unitsBox.put(unitToAdd.id, unitToAdd);
  }

  @override
  Future<void> updateUnitsOffering(List<String> unitIds, bool isOffered) async {
    for (final unitId in unitIds) {
      final unit = unitsBox.get(unitId);
      if (unit != null) {
        await unitsBox.put(
          unitId,
          unit.copyWith(isOfferedThisSemester: isOffered),
        );
      }
    }
  }

  @override
  Future<List<UnitModel>> getEligibleUnits() async {
    final completedUnits = completedUnitsBox.values.toSet();
    final allUnits = unitsBox.values.toList();

    print('[DEBUG] getEligibleUnits: Completed unit IDs: $completedUnits');
    print('[DEBUG] getEligibleUnits: Total units: ${allUnits.length}');

    // Create a map of unit codes to completion status
    final unitCompletionMap = <String, bool>{};
    for (final unit in allUnits) {
      unitCompletionMap[unit.code.trim().toUpperCase()] = completedUnits
          .contains(unit.id);
      print(
        '[DEBUG] getEligibleUnits: Unit ${unit.code} completed: ${completedUnits.contains(unit.id)}',
      );
    }

    // Count how many specialization units are already completed
    final completedSpecializationUnits = allUnits.where((unit) {
      return completedUnits.contains(unit.id) &&
          (unit.isSpecializationUnit == true);
    }).length;

    print(
      '[DEBUG] getEligibleUnits: Completed specialization units: $completedSpecializationUnits',
    );

    final eligibleUnits = allUnits.where((unit) {
      print('[DEBUG] getEligibleUnits: Checking unit: ${unit.code}');

      // Skip if not offered this semester
      if (unit.isOfferedThisSemester != true) {
        print(
          '[DEBUG] getEligibleUnits: Skipping ${unit.code} - not offered this semester',
        );
        return false;
      }

      // Skip if already completed
      if (completedUnits.contains(unit.id)) {
        print(
          '[DEBUG] getEligibleUnits: Skipping ${unit.code} - already completed',
        );
        return false;
      }

      // Check if this is a specialization unit and if max limit reached
      if (unit.isSpecializationUnit == true) {
        if (completedSpecializationUnits >= 6) {
          print(
            '[DEBUG] getEligibleUnits: Skipping ${unit.code} - maximum specialization units (6) already completed',
          );
          return false;
        }
      }

      // ✅ FIXED: Improved prerequisite checking
      if (unit.prerequisites.isNotEmpty) {
        bool hasAllPrerequisites = true;
        List<String> missingPrereqs = [];

        for (final prereqCode in unit.prerequisites) {
          final normalizedPrereqCode = prereqCode.trim().toUpperCase();
          final isPrereqCompleted =
              unitCompletionMap[normalizedPrereqCode] ?? false;

          if (!isPrereqCompleted) {
            hasAllPrerequisites = false;
            missingPrereqs.add(prereqCode);
          }

          print(
            '[DEBUG] getEligibleUnits: Unit ${unit.code} prerequisite $prereqCode completed: $isPrereqCompleted',
          );
        }

        if (!hasAllPrerequisites) {
          print(
            '[DEBUG] getEligibleUnits: Skipping ${unit.code} - missing prerequisites: $missingPrereqs',
          );
          return false;
        }
      }

      print('[DEBUG] getEligibleUnits: ✅ Eligible unit: ${unit.code}');
      return true;
    }).toList();

    print(
      '[DEBUG] getEligibleUnits: Found ${eligibleUnits.length} eligible units',
    );

    // Debug: List all eligible units
    for (final unit in eligibleUnits) {
      print(
        '[DEBUG] getEligibleUnits: ✅ FINAL ELIGIBLE: ${unit.code} - ${unit.name}',
      );
    }

    return eligibleUnits;
  }

  Future<void> debugUnitPrerequisites() async {
    final allUnits = unitsBox.values.toList();
    final offeredUnits = allUnits.where((u) => u.isOfferedThisSemester == true);

    print('[DEBUG] === UNIT PREREQUISITE CHECK ===');
    print('[DEBUG] Offered units count: ${offeredUnits.length}');

    for (final unit in offeredUnits) {
      print(
        '[DEBUG] ${unit.code}: Prerequisites = ${unit.prerequisites} (length: ${unit.prerequisites.length})',
      );
    }
  }

  Future<void> debugPrerequisites() async {
    final allUnits = unitsBox.values.toList();
    final completedUnits = completedUnitsBox.values.toSet();

    print('[DEBUG] === PREREQUISITE ANALYSIS ===');

    for (final unit in allUnits.where((u) => u.isOfferedThisSemester == true)) {
      print(
        '[DEBUG] Unit: ${unit.code} - Prerequisites: ${unit.prerequisites}',
      );

      if (unit.prerequisites.isNotEmpty) {
        for (final prereq in unit.prerequisites) {
          final prereqUnit = allUnits.firstWhere(
            (u) => u.code.trim().toUpperCase() == prereq.trim().toUpperCase(),
            orElse: () =>
                UnitModel.create(code: '', name: '', credits: 0, semester: ''),
          );

          final isCompleted = completedUnits.contains(prereqUnit.id);
          print(
            '[DEBUG]   Prereq $prereq exists: ${prereqUnit.code.isNotEmpty}, completed: $isCompleted',
          );
        }
      }
    }
  }

  Future<void> debugScheduleMatching() async {
    final selectedUnitIds = await getSelectedUnitsForSemester();
    final allUnits = unitsBox.values.toList();
    final selectedUnitCodes = selectedUnitIds
        .map((unitId) {
          final unit = allUnits.firstWhere(
            (u) => u.id == unitId,
            orElse: () =>
                UnitModel.create(code: '', name: '', credits: 0, semester: ''),
          );
          return unit.code;
        })
        .where((code) => code.isNotEmpty)
        .toList();

    print('[DEBUG] Selected unit IDs: $selectedUnitIds');
    print('[DEBUG] Selected unit codes: $selectedUnitCodes');

    final schedules = await getScheduleForUnits(selectedUnitCodes);
    print('[DEBUG] Found ${schedules.length} matching schedules');
  }

  @override
  Future<List<String>> getSelectedUnitsForSemester() async {
    final selectedBox = await Hive.openBox<String>(
      'selected_unit_codes',
    ); // Different box name
    return selectedBox.values.toList();
  }

  @override
  Future<void> selectUnitForSemester(String unitCode) async {
    // Now takes unitCode
    final selectedBox = await Hive.openBox<String>('selected_unit_codes');
    final allUnits = unitsBox.values.toList();
    final unit = allUnits.firstWhere(
      (u) => u.code == unitCode,
      orElse: () =>
          UnitModel.create(code: '', name: '', credits: 0, semester: ''),
    );

    if (unit.code.isEmpty) {
      print(
        '[DEBUG][selectUnitForSemester] Unit $unitCode not found in unitsBox.',
      );
      return;
    }

    // Check if already completed
    if (unit.isCompleted == true) {
      print(
        '[DEBUG][selectUnitForSemester] Unit $unitCode is already completed.',
      );
      return;
    }

    // Check if not offered this semester
    if (unit.isOfferedThisSemester != true) {
      print(
        '[DEBUG][selectUnitForSemester] Unit $unitCode is not offered this semester.',
      );
      return;
    }

    // Check specialization cap
    if (unit.isSpecializationUnit == true) {
      final completedSpecializationUnits = allUnits
          .where((u) => u.isSpecializationUnit == true && u.isCompleted == true)
          .length;
      final selectedSpecializationUnits = selectedBox.values.where((code) {
        final u = allUnits.firstWhere(
          (unit) => unit.code == code,
          orElse: () =>
              UnitModel.create(code: '', name: '', credits: 0, semester: ''),
        );
        return u.isSpecializationUnit == true;
      }).length;
      if (completedSpecializationUnits + selectedSpecializationUnits >= 6) {
        print(
          '[DEBUG][selectUnitForSemester] Specialization cap reached for $unitCode.',
        );
        return;
      }
    }

    // Check prerequisites
    if (unit.prerequisites.isNotEmpty) {
      final completedUnits = completedUnitsBox.values.toSet();
      bool hasAllPrereqs = true;
      for (final prereqCode in unit.prerequisites) {
        final prereqUnit = allUnits.firstWhere(
          (u) => u.code.trim().toUpperCase() == prereqCode.trim().toUpperCase(),
          orElse: () =>
              UnitModel.create(code: '', name: '', credits: 0, semester: ''),
        );
        if (prereqUnit.code.isEmpty ||
            !completedUnits.contains(prereqUnit.id)) {
          print(
            '[DEBUG][selectUnitForSemester] Missing prerequisite $prereqCode for $unitCode.',
          );
          hasAllPrereqs = false;
        }
      }
      if (!hasAllPrereqs) {
        print(
          '[DEBUG][selectUnitForSemester] Cannot select $unitCode due to missing prerequisites.',
        );
        return;
      }
    }

    print('[DEBUG][selectUnitForSemester] Adding unit $unitCode to selected.');
    await selectedBox.put(unitCode, unitCode); // Store the CODE
  }

  @override
  Future<void> deselectUnitForSemester(String unitCode) async {
    // Now takes unitCode
    final selectedBox = await Hive.openBox<String>('selected_unit_codes');
    if (!selectedBox.containsKey(unitCode)) {
      print(
        '[DEBUG][deselectUnitForSemester] Unit $unitCode is not currently selected.',
      );
      return;
    }
    print(
      '[DEBUG][deselectUnitForSemester] Removing unit $unitCode from selected.',
    );
    await selectedBox.delete(unitCode);
  }

  @override
  Future<void> clearSelectedUnits() async {
    final selectedBox = await Hive.openBox<String>('selected_unit_codes');
    await selectedBox.clear();
  }

  @override
  Future<List<ClassScheduleModel>> getScheduleForUnits(
    List<String> unitCodes,
  ) async {
    print('[DEBUG] getScheduleForUnits: Input unitCodes: $unitCodes');
    final normalizedUnitCodes = unitCodes
        .map((code) => _normalizeUnitCode(code))
        .toList();
    print(
      '[DEBUG] getScheduleForUnits: Normalized unitCodes: $normalizedUnitCodes',
    );
    final allSchedules = scheduleBox.values.toList();
    print(
      '[DEBUG] getScheduleForUnits: Total schedules in scheduleBox: ${allSchedules.length}',
    );

    final matchingSchedules = allSchedules.where((schedule) {
      final normalizedScheduleCode = _normalizeUnitCode(schedule.unitCode);
      final isMatch = normalizedUnitCodes.contains(normalizedScheduleCode);
      if (isMatch) {
        print(
          '[DEBUG] getScheduleForUnits: MATCH FOUND - Unit: $normalizedScheduleCode, Schedule: ${schedule.unitCode} -> ${schedule.day} ${schedule.time}',
        );
      }
      return isMatch;
    }).toList();

    print(
      '[DEBUG] getScheduleForUnits: Found ${matchingSchedules.length} matching schedules',
    );
    return matchingSchedules;
  }

  // Helper method to normalize unit codes (remove spaces, handle variations)
  String _normalizeUnitCode(String unitCode) {
    // Remove all spaces and convert to uppercase
    return unitCode.replaceAll(' ', '').toUpperCase();
  }

  @override
  Future<Map<String, List<ClassScheduleModel>>> checkTimeConflicts(
    List<String> unitCodes,
  ) async {
    final schedules = await getScheduleForUnits(unitCodes);
    final conflicts = <String, List<ClassScheduleModel>>{};

    for (int i = 0; i < schedules.length; i++) {
      final schedule1 = schedules[i];
      final conflictingSchedules = <ClassScheduleModel>[];

      for (int j = i + 1; j < schedules.length; j++) {
        final schedule2 = schedules[j];

        // Check if same day and overlapping time
        if (schedule1.day.toLowerCase() == schedule2.day.toLowerCase()) {
          if (_timesOverlap(schedule1.time, schedule2.time)) {
            conflictingSchedules.add(schedule2);
          }
        }
      }

      if (conflictingSchedules.isNotEmpty) {
        final key = '${schedule1.unitCode}_${schedule1.day}_${schedule1.time}';
        conflicts[key] = [schedule1, ...conflictingSchedules];
      }
    }

    return conflicts;
  }

  bool _timesOverlap(String time1, String time2) {
    // Parse time strings and check for overlap
    final range1 = _parseTimeRange(time1);
    final range2 = _parseTimeRange(time2);

    if (range1 == null || range2 == null) return false;

    return (range1.start.isBefore(range2.end) &&
        range1.end.isAfter(range1.start));
  }

  TimeRange? _parseTimeRange(String timeStr) {
    // Parse "9:00-11:00" or "9:00 AM - 11:00 AM" format
    final RegExp timeRegex = RegExp(
      r'(\d{1,2}):(\d{2})\s*(?:AM|PM)?\s*-\s*(\d{1,2}):(\d{2})\s*(?:AM|PM)?',
    );
    final match = timeRegex.firstMatch(timeStr.toUpperCase());

    if (match != null) {
      final startHour = int.parse(match.group(1)!);
      final startMin = int.parse(match.group(2)!);
      final endHour = int.parse(match.group(3)!);
      final endMin = int.parse(match.group(4)!);

      final start = DateTime(2023, 1, 1, startHour, startMin);
      final end = DateTime(2023, 1, 1, endHour, endMin);

      return TimeRange(start, end);
    }

    return null;
  }
}
