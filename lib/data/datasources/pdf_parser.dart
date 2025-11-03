import 'dart:io';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:academic_timetable/data/models/unit_model.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

class PdfParser {
  /// Extract raw text from a PDF file
  static Future<String> extractTextFromPdf(File file) async {
    final PdfDocument document = PdfDocument(
      inputBytes: await file.readAsBytes(),
    );
    String text = PdfTextExtractor(document).extractText();
    document.dispose();
    return text;
  }

  /// Enhanced Roadmap parser for the new PDF format
  static List<UnitModel> parseRoadmapText(String text) {
    final List<UnitModel> units = [];
    final lines = text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    String currentYear = '';
    String currentSemester = '';
    bool inSpecializationSection = false;

    // Enhanced regex patterns for the new format
    final yearRegex = RegExp(
      r'year\s+(one|two|three|four)',
      caseSensitive: false,
    );
    final semesterRegex = RegExp(r'semester\s+(one|two)', caseSensitive: false);
    final specializationHeaderRegex = RegExp(
      r'specialization',
      caseSensitive: false,
    );

    // Match lines like: "BCS 1101 Introduction to programming (3 credits)"
    final unitWithCreditsRegex = RegExp(
      r'^([A-Z]{2,4}\s?\d{3,4}[A-Z]?)\s+(.+?)\s*\((\d+)\s*credits\)$',
      caseSensitive: false,
    );

    // Match lines like: "BCS 1101 Introduction to programming 3"
    final unitSimpleFormatRegex = RegExp(
      r'^([A-Z]{2,4}\s?\d{3,4}[A-Z]?)\s+(.+?)\s+(\d+)(?:\s+SPECIALIZATION)?$',
    );

    // Match specialization indicator
    final specializationIndicatorRegex = RegExp(
      r'specialization',
      caseSensitive: false,
    );

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];

      // Update context: year/semester/specialization
      if (yearRegex.hasMatch(line)) {
        final match = yearRegex.firstMatch(line);
        currentYear = 'Year ${match?.group(1)?.capitalize()}';
        inSpecializationSection = false;
        print('[ROADMAP PARSER] Context: $currentYear');
      } else if (semesterRegex.hasMatch(line)) {
        final match = semesterRegex.firstMatch(line);
        currentSemester = 'Semester ${match?.group(1)?.capitalize()}';
        print('[ROADMAP PARSER] Context: $currentSemester');
      } else if (specializationHeaderRegex.hasMatch(line)) {
        inSpecializationSection = true;
        currentYear = 'Specialization';
        currentSemester = '';
        print('[ROADMAP PARSER] Context: Entered Specialization section');
      }

      // Skip header lines and section titles
      if (line.toLowerCase().contains('course code') ||
          line.toLowerCase().contains('course name') ||
          line.toLowerCase().contains('credits') ||
          line.contains('=====') ||
          line.isEmpty) {
        continue;
      }

      // Try to parse unit with credits in parentheses format
      final matchWithCredits = unitWithCreditsRegex.firstMatch(line);
      if (matchWithCredits != null) {
        final code = matchWithCredits
            .group(1)!
            .replaceAll(' ', '')
            .toUpperCase();
        final name = matchWithCredits.group(2)!.trim();
        final credits = int.tryParse(matchWithCredits.group(3)!) ?? 0;
        final isSpecialization =
            inSpecializationSection ||
            line.toLowerCase().contains('specialization');

        final unit = UnitModel(
          id: const Uuid().v4(),
          code: code,
          name: name,
          credits: credits,
          semester: inSpecializationSection
              ? 'Specialization'
              : '$currentYear $currentSemester',
          prerequisites: [],
          isCompleted: false,
          isOfferedThisSemester: false,
          isSpecializationUnit: isSpecialization,
        );

        units.add(unit);
        print(
          '[ROADMAP PARSER] Parsed unit: $code - $name ($credits credits) - Specialization: $isSpecialization',
        );
        continue;
      }

      // Try to parse simple format: "CODE Name Credits"
      final matchSimple = unitSimpleFormatRegex.firstMatch(line);
      if (matchSimple != null) {
        final code = matchSimple.group(1)!.replaceAll(' ', '').toUpperCase();
        final name = matchSimple.group(2)!.trim();
        final credits = int.tryParse(matchSimple.group(3)!) ?? 0;
        final hasSpecializationFlag = line.toUpperCase().contains(
          'SPECIALIZATION',
        );
        final isSpecialization =
            inSpecializationSection || hasSpecializationFlag;

        final unit = UnitModel(
          id: const Uuid().v4(),
          code: code,
          name: name,
          credits: credits,
          semester: inSpecializationSection
              ? 'Specialization'
              : '$currentYear $currentSemester',
          prerequisites: [],
          isCompleted: false,
          isOfferedThisSemester: false,
          isSpecializationUnit: isSpecialization,
        );

        units.add(unit);
        print(
          '[ROADMAP PARSER] Parsed unit (simple): $code - $name ($credits credits) - Specialization: $isSpecialization',
        );
        continue;
      }

      // Try to parse unit code only (fallback)
      final codeOnlyRegex = RegExp(r'^([A-Z]{2,4}\s?\d{3,4}[A-Z]?)$');
      final codeMatch = codeOnlyRegex.firstMatch(line);
      if (codeMatch != null && line.length < 50) {
        // Avoid matching long lines that happen to contain codes
        final code = codeMatch.group(1)!.replaceAll(' ', '').toUpperCase();

        // Look ahead for name in next line
        String name = '';
        if (i + 1 < lines.length) {
          final nextLine = lines[i + 1];
          // If next line doesn't look like another unit code, use it as name
          if (!codeOnlyRegex.hasMatch(nextLine) && nextLine.length > 3) {
            name = nextLine.trim();
            i++; // Skip the next line since we used it
          }
        }

        final unit = UnitModel(
          id: const Uuid().v4(),
          code: code,
          name: name,
          credits: 3, // Default credit value
          semester: inSpecializationSection
              ? 'Specialization'
              : '$currentYear $currentSemester',
          prerequisites: [],
          isCompleted: false,
          isOfferedThisSemester: false,
          isSpecializationUnit: inSpecializationSection,
        );

        units.add(unit);
        print(
          '[ROADMAP PARSER] Parsed unit (code only): $code - $name (3 credits) - Specialization: $inSpecializationSection',
        );
      }
    }

    print(
      '[ROADMAP PARSER] Successfully parsed ${units.length} units from roadmap',
    );

    // Debug: Print all parsed units
    for (final unit in units) {
      print(
        '[ROADMAP PARSER DEBUG] ${unit.code} - ${unit.name} - ${unit.credits} credits - Specialization: ${unit.isSpecializationUnit} - Semester: ${unit.semester}',
      );
    }

    return units;
  }

  /// Current-semester parser — optimized for the new PDF format
  static List<UnitModel> parseCurrentSemesterUnits(String text) {
    final List<UnitModel> units = [];

    final lines = text
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    print('[CURRENT SEMESTER PARSER] Processing ${lines.length} lines');

    // Enhanced regex patterns for current semester PDF
    final unitWithCreditsRegex = RegExp(
      r'^([A-Z]{2,4}\s?\d{3,4}[A-Z]?)\s+(.+?)\s*\((\d+)\s*credits\)$',
      caseSensitive: false,
    );
    final unitSimpleFormatRegex = RegExp(
      r'^([A-Z]{2,4}\s?\d{3,4}[A-Z]?)\s+(.+?)\s+(\d+)$',
    );
    final unitNameOnlyRegex = RegExp(r'^([A-Z]{2,4}\s?\d{3,4}[A-Z]?)\s+(.+)$');
    final codeOnlyRegex = RegExp(r'^([A-Z]{2,4}\s?\d{3,4}[A-Z]?)$');

    for (var line in lines) {
      // Skip header lines and section titles
      if (line.toLowerCase().contains('student registered units') ||
          line.toLowerCase().contains('year:') ||
          line.toLowerCase().contains('semester:') ||
          line.toLowerCase().contains('registered units:')) {
        continue;
      }

      // Try different parsing patterns in order of specificity
      UnitModel? unit;

      // Pattern 1: "CODE Name (X credits)"
      final matchWithCredits = unitWithCreditsRegex.firstMatch(line);
      if (matchWithCredits != null) {
        unit = UnitModel.create(
          code: matchWithCredits.group(1)!.replaceAll(' ', '').toUpperCase(),
          name: matchWithCredits.group(2)!.trim(),
          credits: int.tryParse(matchWithCredits.group(3)!) ?? 0,
          semester: 'Current Semester',
        );
      }
      // Pattern 2: "CODE Name X" (simple format)
      else if (unitSimpleFormatRegex.hasMatch(line)) {
        final match = unitSimpleFormatRegex.firstMatch(line);
        unit = UnitModel.create(
          code: match!.group(1)!.replaceAll(' ', '').toUpperCase(),
          name: match.group(2)!.trim(),
          credits: int.tryParse(match.group(3)!) ?? 0,
          semester: 'Current Semester',
        );
      }
      // Pattern 3: "CODE Name" (name only, no credits)
      else if (unitNameOnlyRegex.hasMatch(line)) {
        final match = unitNameOnlyRegex.firstMatch(line);
        unit = UnitModel.create(
          code: match!.group(1)!.replaceAll(' ', '').toUpperCase(),
          name: match.group(2)!.trim(),
          credits: 3, // Default credit value
          semester: 'Current Semester',
        );
      }
      // Pattern 4: "CODE" (code only)
      else if (codeOnlyRegex.hasMatch(line) && line.length < 20) {
        final match = codeOnlyRegex.firstMatch(line);
        unit = UnitModel.create(
          code: match!.group(1)!.replaceAll(' ', '').toUpperCase(),
          name: '', // Empty name, will be filled later if available
          credits: 3, // Default credit value
          semester: 'Current Semester',
        );
      }

      if (unit != null) {
        units.add(unit);
        print(
          '[CURRENT SEMESTER PARSER] Parsed: ${unit.code} - ${unit.name} - ${unit.credits} credits',
        );
      }
    }

    print(
      '[CURRENT SEMESTER PARSER] Successfully parsed ${units.length} current semester units',
    );
    return units;
  }

  /// Insert parsed roadmap units into Hive
  static Future<void> insertRoadmapUnitsIntoHive(File file) async {
    try {
      final text = await extractTextFromPdf(file);
      final units = parseRoadmapText(text);

      final box = await Hive.openBox<UnitModel>('units');

      // Clear existing units before inserting new ones
      await box.clear();

      for (var unit in units) {
        await box.put(unit.id, unit);
        print(
          '[HIVE INSERT] Inserted roadmap unit: ${unit.code} - ${unit.name} - Specialization: ${unit.isSpecializationUnit}',
        );
      }

      print(
        '[HIVE INSERT] Total units in Hive after roadmap insert: ${box.length}',
      );
    } catch (e) {
      print('[HIVE INSERT ERROR] Failed to insert roadmap units: $e');
      rethrow;
    }
  }

  /// Insert parsed current semester units into Hive
  static Future<void> insertCurrentSemesterUnitsIntoHive(File file) async {
    try {
      final text = await extractTextFromPdf(file);
      final units = parseCurrentSemesterUnits(text);

      final box = await Hive.openBox<UnitModel>('units');

      for (var unit in units) {
        // Update existing unit or add new one
        final existingUnits = box.values
            .where((u) => u.code == unit.code)
            .toList();
        if (existingUnits.isNotEmpty) {
          // Update existing unit
          final existingUnit = existingUnits.first;
          final updatedUnit = existingUnit.copyWith(
            isOfferedThisSemester: true,
            name: unit.name.isNotEmpty ? unit.name : existingUnit.name,
            credits: unit.credits > 0 ? unit.credits : existingUnit.credits,
          );
          await box.put(updatedUnit.id, updatedUnit);
          print(
            '[HIVE UPDATE] Updated unit: ${updatedUnit.code} - Offered: ${updatedUnit.isOfferedThisSemester}',
          );
        } else {
          // Add new unit
          final newUnit = unit.copyWith(isOfferedThisSemester: true);
          await box.put(newUnit.id, newUnit);
          print(
            '[HIVE INSERT] Added new current semester unit: ${newUnit.code}',
          );
        }
      }

      print(
        '[HIVE INSERT] Total units in Hive after current semester update: ${box.length}',
      );
    } catch (e) {
      print('[HIVE INSERT ERROR] Failed to insert current semester units: $e');
      rethrow;
    }
  }
}

extension StringCasingExtension on String {
  String capitalize() =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1).toLowerCase()}';
}
