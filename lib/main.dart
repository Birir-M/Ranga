import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive/hive.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:academic_timetable/core/hive/hive_setup.dart';
import 'package:academic_timetable/presentation/pages/loading_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveSetup.init();

  runApp(const ProviderScope(child: AcademicTimetableApp()));
}

class AcademicTimetableApp extends HookConsumerWidget {
  const AcademicTimetableApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'Academic Timetable',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        textTheme: GoogleFonts.robotoTextTheme(Theme.of(context).textTheme),
      ),
      home: const LoadingPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}
