import 'package:academic_timetable/presentation/widgets/current_semester_units.dart';
import 'package:academic_timetable/presentation/widgets/unit_recommendation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:academic_timetable/presentation/providers/timetable_provider.dart';
import 'package:academic_timetable/presentation/widgets/file_upload_section.dart';
import 'package:academic_timetable/presentation/widgets/unit_selection.dart';
import 'package:academic_timetable/presentation/widgets/timetable_view.dart';
import 'package:academic_timetable/notification_service.dart';
import 'package:academic_timetable/data/models/class_schedule_model.dart';

class HomePage extends HookConsumerWidget {
  const HomePage({super.key});

  // Helper to get next class DateTime from schedule - MOVED BEFORE USE
  DateTime? _nextClassDateTime(ClassScheduleModel schedule, DateTime now) {
    final days = {
      'monday': 1,
      'tuesday': 2,
      'wednesday': 3,
      'thursday': 4,
      'friday': 5,
      'saturday': 6,
      'sunday': 7,
    };
    final dayNum = days[schedule.day.toLowerCase()];
    if (dayNum == null) return null;

    // Handle time parsing more robustly
    final timeParts = schedule.time.split(RegExp(r'[:\-\.\s]'));
    if (timeParts.isEmpty) return null;

    final hour = int.tryParse(timeParts[0]) ?? 0;
    final minute = timeParts.length > 1 ? int.tryParse(timeParts[1]) ?? 0 : 0;

    // Find next occurrence of the class day
    DateTime classDate = DateTime(now.year, now.month, now.day, hour, minute);
    int diff = (dayNum - now.weekday);
    if (diff < 0 || (diff == 0 && classDate.isBefore(now))) diff += 7;
    classDate = classDate.add(Duration(days: diff));
    return classDate;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Check if Hive is initialized
    final hiveInit = ref.watch(hiveInitializerProvider);

    // Initialize notifications once
    useEffect(() {
      NotificationService.initialize();
      return null;
    }, []);

    return hiveInit.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, stack) =>
          Scaffold(body: Center(child: Text('Error: $error'))),
      data: (_) {
        // Listen for schedule changes and schedule notifications
        final schedulesAsync = ref.watch(eligibleUnitsSchedulesProvider);
        useEffect(() {
          if (schedulesAsync
              is AsyncData<Map<String, List<ClassScheduleModel>>>) {
            final now = DateTime.now();
            final todayWeekday = now.weekday;
            final todayName = [
              "Monday",
              "Tuesday",
              "Wednesday",
              "Thursday",
              "Friday",
              "Saturday",
              "Sunday",
            ][todayWeekday - 1];
            int notifId = 1000;
            List<ClassScheduleModel> todayClasses = [];

            for (final entry in schedulesAsync.value.entries) {
              for (final schedule in entry.value) {
                // Schedule notification 30 min before class
                final classDateTime = _nextClassDateTime(schedule, now);
                if (classDateTime != null) {
                  final notifTime = classDateTime.subtract(
                    const Duration(minutes: 30),
                  );
                  if (notifTime.isAfter(now)) {
                    NotificationService.scheduleClassNotification(
                      id: notifId++,
                      title: 'Upcoming Class: ${schedule.unitCode}',
                      body:
                          '${schedule.unitName} at ${schedule.time} in ${schedule.location}',
                      dateTime: notifTime,
                    );
                  }
                  // Collect today's classes for summary
                  if (schedule.day.toLowerCase() == todayName.toLowerCase()) {
                    todayClasses.add(schedule);
                  }
                }
              }
            }

            // Schedule daily summary at 7am
            if (todayClasses.isNotEmpty) {
              final summaryBody = todayClasses
                  .map(
                    (s) =>
                        '${s.unitCode} (${s.unitName}) at ${s.time} in ${s.location}',
                  )
                  .join('\n');
              final summaryTime = DateTime(now.year, now.month, now.day, 7, 0);
              if (summaryTime.isAfter(now)) {
                NotificationService.scheduleDailySummary(
                  id: 9999,
                  title: 'Today\'s Classes',
                  body: summaryBody,
                  time: summaryTime,
                );
              }
            }
          }
          return null;
        }, [schedulesAsync]);

        return DefaultTabController(
          length: 4,
          child: Scaffold(
            appBar: AppBar(
              title: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/icon/app_icon.png',
                    height: 32,
                    width: 32,
                  ),
                  const SizedBox(width: 12),
                  const Text('Ranga'),
                ],
              ),
              bottom: const TabBar(
                tabs: [
                  Tab(icon: Icon(Icons.recommend), text: 'Units'),
                  Tab(icon: Icon(Icons.list_alt), text: 'Select Units'),
                  Tab(icon: Icon(Icons.school), text: 'Current Semester'),
                  Tab(icon: Icon(Icons.calendar_today), text: 'Timetable'),
                ],
              ),
            ),
            body: const TabBarView(
              children: [
                UnitRecommendationSection(),
                UnitSelectionSection(),
                CurrentSemesterUnitsPage(),
                TimetableViewSection(),
              ],
            ),
            floatingActionButton: FloatingActionButton(
              onPressed: () async {
                debugPrint('Test notification button clicked');
                try {
                  await NotificationService.scheduleClassNotification(
                    id: 999,
                    title: 'Test Notification',
                    body: 'This is a test notification!',
                    dateTime: DateTime.now().add(const Duration(seconds: 5)),
                  );
                  debugPrint('Notification scheduled for 5 seconds from now');
                } catch (e) {
                  debugPrint('Error scheduling notification: $e');
                }
              },
              child: const Icon(Icons.notifications),
              tooltip: 'Send Test Notification',
            ),
          ),
        );
      },
    );
  }
}
