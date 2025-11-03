import 'dart:io';
import 'package:excel/excel.dart';
import 'package:academic_timetable/data/models/class_schedule_model.dart';

class ExcelParser {
  static Future<List<ClassScheduleModel>> parseTimetable(File file) async {
    final bytes = await file.readAsBytes();
    final excel = Excel.decodeBytes(bytes);
    final List<ClassScheduleModel> schedules = [];

    for (var table in excel.tables.keys) {
      final sheet = excel.tables[table]!;

      // Find header row and column indices
      int dayCol = -1, timeCol = -1, unitCol = -1, nameCol = -1;
      int lecturerCol = -1, campusCol = -1, modeCol = -1, roomCol = -1;

      for (var rowIndex = 0; rowIndex < sheet.maxRows; rowIndex++) {
        final row = sheet.row(rowIndex);

        // Look for header row
        for (var colIndex = 0; colIndex < row.length; colIndex++) {
          final cellValue = row[colIndex]?.value.toString().toLowerCase() ?? '';

          if (cellValue.contains('day'))
            dayCol = colIndex;
          else if (cellValue.contains('time'))
            timeCol = colIndex;
          else if (cellValue.contains('unit'))
            unitCol = colIndex;
          else if (cellValue.contains('name') ||
              cellValue.contains('unit name'))
            nameCol = colIndex;
          else if (cellValue.contains('lecturer'))
            lecturerCol = colIndex;
          else if (cellValue.contains('campus'))
            campusCol = colIndex;
          else if (cellValue.contains('mode'))
            modeCol = colIndex;
          else if (cellValue.contains('room'))
            roomCol = colIndex;
        }

        // If we found headers, start parsing data rows
        if (dayCol != -1 && timeCol != -1 && unitCol != -1) {
          for (
            var dataRowIndex = rowIndex + 1;
            dataRowIndex < sheet.maxRows;
            dataRowIndex++
          ) {
            final dataRow = sheet.row(dataRowIndex);

            if (dataRow.length >
                max(
                  dayCol,
                  timeCol,
                  unitCol,
                  nameCol,
                  lecturerCol,
                  campusCol,
                  modeCol,
                  roomCol,
                )) {
              final day = _getCellValue(dataRow, dayCol);
              final time = _getCellValue(dataRow, timeCol);
              final unitCode = _getCellValue(dataRow, unitCol);
              final unitName = _getCellValue(dataRow, nameCol);
              final lecturer = _getCellValue(dataRow, lecturerCol);
              final campus = _getCellValue(dataRow, campusCol);
              final mode = _getCellValue(dataRow, modeCol);
              final room = _getCellValue(dataRow, roomCol);

              if (day.isNotEmpty && time.isNotEmpty && unitCode.isNotEmpty) {
                final schedule = ClassScheduleModel(
                  unitCode: unitCode,
                  day: day,
                  time: time,
                  location: '$campus ${room.isNotEmpty ? '- $room' : ''}'
                      .trim(),
                  type: mode,
                  instructor: lecturer,
                  unitName: unitName,
                );
                schedules.add(schedule);
              }
            }
          }
          break; // Break after processing data rows
        }
      }
    }

    return schedules;
  }

  static String _getCellValue(List<Data?> row, int column) {
    if (column < 0 || column >= row.length) return '';
    return row[column]?.value.toString().trim() ?? '';
  }

  static int max(int a, int b, int c, int d, int e, int f, int g, int h) {
    return [
      a,
      b,
      c,
      d,
      e,
      f,
      g,
      h,
    ].reduce((value, element) => value > element ? value : element);
  }
}
