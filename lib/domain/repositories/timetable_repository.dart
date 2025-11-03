import 'dart:io';
import 'package:academic_timetable/data/models/unit_model.dart';
import 'package:academic_timetable/data/models/class_schedule_model.dart';

abstract class TimetableRepository {
  Future<void> processRoadmapPdf(File file);
  Future<void> processCurrentSemesterPdf(File file);
  Future<void> processTimetableExcel(File file);
  Future<void> processTimetableCsv(File file);

  Future<List<UnitModel>> getAvailableUnits();
  Future<List<UnitModel>> getAllUnits();
  Future<List<String>> getCompletedUnits();
  Future<void> markUnitCompleted(String unitId);
  Future<void> unmarkUnitCompleted(String unitId);
  Future<void> updateUnit(UnitModel unit);
  Future<void> addUnit(UnitModel unit);
  Future<void> updateUnitsOffering(List<String> unitIds, bool isOffered);

  /// Get units that user is eligible to take (has prerequisites, not completed, offered this semester)
  Future<List<UnitModel>> getEligibleUnits();

  /// Get units selected for current semester
  Future<List<String>> getSelectedUnitsForSemester();

  /// Select a unit for current semester
  Future<void> selectUnitForSemester(String unitId);

  /// Deselect a unit for current semester
  Future<void> deselectUnitForSemester(String unitId);

  /// Clear all selected units
  Future<void> clearSelectedUnits();

  /// Get schedule for specific units
  Future<List<ClassScheduleModel>> getScheduleForUnits(List<String> unitCodes);

  /// Check for time conflicts in selected units
  Future<Map<String, List<ClassScheduleModel>>> checkTimeConflicts(
    List<String> unitCodes,
  );

  Future<List<ClassScheduleModel>> getTimetable();
}
