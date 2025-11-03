// lib/data/datasources/csv_parser.dart

import 'dart:io';
import 'package:csv/csv.dart';
import 'package:academic_timetable/data/models/class_schedule_model.dart';

class CsvParser {
  static Future<List<ClassScheduleModel>> parseTimetable(File file) async {
    final content = await file.readAsString();
    final rows = const CsvToListConverter().convert(content);

    final List<ClassScheduleModel> schedules = [];

    final header = rows.first.map((e) => e.toString().toLowerCase()).toList();
    final nameCol = header.indexWhere((e) => e.contains('name'));
    print('CSV HEADER: ${rows.first}');
    if (nameCol >= 0) {
      print(
        "[CSV PARSER] 'Unit Name' column found at index $nameCol: '${rows.first[nameCol]}'",
      );
    } else {
      print("[CSV PARSER] 'Unit Name' column NOT found in header!");
    }
    final dayCol = header.indexWhere((e) => e.contains('day'));
    final timeCol = header.indexWhere((e) => e.contains('time'));
    final unitCol = header.indexWhere((e) => e.contains('unit'));
    final lecturerCol = header.indexWhere((e) => e.contains('lecturer'));
    final campusCol = header.indexWhere((e) => e.contains('campus'));
    final modeCol = header.indexWhere((e) => e.contains('mode'));
    final roomCol = header.indexWhere((e) => e.contains('room'));

    for (var i = 1; i < rows.length; i++) {
      final row = rows[i];
      String get(int index) => (index >= 0 && index < row.length)
          ? row[index].toString().trim()
          : '';

      final day = get(dayCol);
      final time = get(timeCol);
      final unit = get(unitCol);
      final name = get(nameCol);
      final lecturer = get(lecturerCol);
      final campus = get(campusCol);
      final mode = get(modeCol);
      final room = get(roomCol);

      print('[CSV PARSER] Row $i: unitCode="$unit", unitName="$name"');

      if (day.isNotEmpty && time.isNotEmpty && unit.isNotEmpty) {
        schedules.add(
          ClassScheduleModel(
            unitCode: unit,
            day: day,
            time: time,
            location: '$campus ${room.isNotEmpty ? '- $room' : ''}'.trim(),
            type: mode,
            instructor: lecturer,
            unitName: name,
          ),
        );
      }
    }

    return schedules;
  }
}
