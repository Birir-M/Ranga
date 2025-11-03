import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:academic_timetable/presentation/providers/timetable_provider.dart';
import 'package:academic_timetable/data/models/class_schedule_model.dart';
import 'package:academic_timetable/presentation/widgets/file_upload_card.dart';

class TimetableViewSection extends HookConsumerWidget {
  const TimetableViewSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timetableAsync = ref.watch(timetableProvider);
    final selectedDay = useState(DateTime.now());
    final calendarFormat = useState(CalendarFormat.week);
    final repository = ref.read(timetableRepositoryProvider);

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Timetable Upload Section
            FileUploadCard(
              title: 'Timetable Excel/CSV',
              description:
                  'Upload the Excel or CSV file with your class timetable',
              onFileSelected: (file) async {
                final ext = file.extension?.toLowerCase();
                if (ext == 'xlsx' || ext == 'xls') {
                  await repository.processTimetableExcel(File(file.path!));
                  ref.invalidate(timetableProvider);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Timetable Excel processed successfully'),
                      backgroundColor: Colors.green,
                    ),
                  );
                } else if (ext == 'csv') {
                  await repository.processTimetableCsv(File(file.path!));
                  ref.invalidate(timetableProvider);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Timetable CSV processed successfully'),
                      backgroundColor: Colors.green,
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Unsupported file format: .$ext'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
            ),
            const SizedBox(height: 24),

            _buildCalendar(selectedDay, calendarFormat),
            const SizedBox(height: 24),
            _buildDailyTimetable(timetableAsync, selectedDay.value),
          ],
        ),
      ),
    );
  }

  Widget _buildCalendar(
    ValueNotifier<DateTime> selectedDay,
    ValueNotifier<CalendarFormat> calendarFormat,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: TableCalendar(
          firstDay: DateTime.now().subtract(const Duration(days: 365)),
          lastDay: DateTime.now().add(const Duration(days: 365)),
          focusedDay: selectedDay.value,
          calendarFormat: calendarFormat.value,
          selectedDayPredicate: (day) => isSameDay(selectedDay.value, day),
          onDaySelected: (pickedDay, focusedDay) {
            selectedDay.value = pickedDay;
          },

          onFormatChanged: (format) {
            calendarFormat.value = format;
          },
          calendarStyle: CalendarStyle(
            selectedDecoration: BoxDecoration(
              color: Colors.blue,
              shape: BoxShape.circle,
            ),
            todayDecoration: BoxDecoration(
              color: Colors.blue.shade100,
              shape: BoxShape.circle,
            ),
          ),
          headerStyle: HeaderStyle(
            formatButtonVisible: true,
            titleCentered: true,
          ),
        ),
      ),
    );
  }

  Widget _buildDailyTimetable(
    AsyncValue<List<ClassScheduleModel>> timetableAsync,
    DateTime selectedDay,
  ) {
    return timetableAsync.when(
      loading: () => const CircularProgressIndicator(),
      error: (error, stack) => Text('Error: $error'),
      data: (schedules) {
        final dayName = _getDayName(selectedDay.weekday);
        final daySchedules = schedules
            .where(
              (schedule) =>
                  schedule.day.toUpperCase().contains(dayName.toUpperCase()),
            )
            .toList();
        for (final schedule in daySchedules) {
          print(
            '*** [TIMETABLE VIEW] unitCode=${schedule.unitCode}, unitName=${schedule.unitName} ***',
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Schedule for $dayName',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            daySchedules.isEmpty
                ? Column(
                    children: [
                      const Text('No classes scheduled for this day'),
                      if (schedules.isEmpty) ...[
                        const SizedBox(height: 16),
                        const Text(
                          'Upload your timetable file above to see your class schedule.',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ],
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: daySchedules.length,
                    itemBuilder: (context, index) {
                      return _buildScheduleCard(daySchedules[index]);
                    },
                  ),
          ],
        );
      },
    );
  }

  Widget _buildScheduleCard(ClassScheduleModel schedule) {
    print(
      '*** [TIMETABLE VIEW] CARD: unitCode=${schedule.unitCode}, unitName=${schedule.unitName} ***',
    );
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: const Icon(Icons.schedule, color: Colors.blue),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(schedule.unitCode),
            if (schedule.unitName.isNotEmpty)
              Text(
                schedule.unitName,
                style: TextStyle(fontSize: 12, color: Colors.blue[900]),
              ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(schedule.type),
            Text('Time: ${schedule.time}'),
            Text('Location: ${schedule.location}'),
            if (schedule.instructor.isNotEmpty)
              Text('Instructor: ${schedule.instructor}'),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.info_outline),
          onPressed: () {
            // Show more details
          },
        ),
      ),
    );
  }

  String _getDayName(int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return 'MONDAY';
      case DateTime.tuesday:
        return 'TUESDAY';
      case DateTime.wednesday:
        return 'WEDNESDAY';
      case DateTime.thursday:
        return 'THURSDAY';
      case DateTime.friday:
        return 'FRIDAY';
      case DateTime.saturday:
        return 'SATURDAY';
      case DateTime.sunday:
        return 'SUNDAY';
      default:
        return '';
    }
  }
}
