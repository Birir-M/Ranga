import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:academic_timetable/data/models/unit_model.dart';
import 'package:academic_timetable/data/models/class_schedule_model.dart';

class HiveSetup {
  static Future<void> init() async {
    try {
      final appDocumentDir = await getApplicationDocumentsDirectory();
      await Hive.initFlutter(appDocumentDir.path);

      // Register adapters
      Hive.registerAdapter(UnitModelAdapter());
      Hive.registerAdapter(ClassScheduleModelAdapter());

      // Open boxes with default values if they don't exist
      await Hive.openBox<UnitModel>('units');
      await Hive.openBox<ClassScheduleModel>('schedules');
      await Hive.openBox<String>('completed_units');
      await Hive.openBox('settings');

      print('Hive initialized successfully');
    } catch (e) {
      print('Error initializing Hive: $e');
      rethrow;
    }
  }
}
