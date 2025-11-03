import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:academic_timetable/presentation/providers/timetable_provider.dart';
import 'package:academic_timetable/presentation/providers/cats_provider.dart';
import 'package:academic_timetable/data/models/unit_model.dart';
import 'package:academic_timetable/data/models/class_schedule_model.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:state_notifier/state_notifier.dart';
// Run: flutter packages pub run build_runner build to generate unit_recommendation.g.dart
part 'unit_recommendation.g.dart';

@HiveType(typeId: 1)
class CatModel extends HiveObject {
  @HiveField(0)
  String unitCode;
  @HiveField(1)
  int catNumber;
  @HiveField(2)
  String time;
  @HiveField(5)
  DateTime? date;
  @HiveField(3)
  String type;
  @HiveField(4)
  bool completed;

  CatModel({
    required this.unitCode,
    required this.catNumber,
    required this.time,
    required this.type,
    this.date,
    this.completed = false,
  });
}

class CatsNotifier extends StateNotifier<List<CatModel>> {
  static const String boxName = 'catsBox';
  late Box<CatModel> _box;

  CatsNotifier() : super([]) {
    _init();
  }

  Future<void> _init() async {
    _box = await Hive.openBox<CatModel>(boxName);
    state = _box.values.where((cat) => !cat.completed).toList();
  }

  Future<void> addCat(CatModel cat) async {
    print(
      '[DEBUG] Saving CAT to Hive: unitCode=${cat.unitCode}, catNumber=${cat.catNumber}, time=${cat.time}, date=${cat.date}, type=${cat.type}',
    );
    await _box.add(cat);
    print('[DEBUG] CAT saved. Hive box length: ${_box.length}');
    state = _box.values.where((cat) => !cat.completed).toList();
  }

  Future<void> markCompleted(CatModel cat) async {
    cat.completed = true;
    await cat.save();
    state = _box.values.where((cat) => !cat.completed).toList();
  }

  Future<void> removeCat(CatModel cat) async {
    await cat.delete();
    state = _box.values.where((cat) => !cat.completed).toList();
  }

  // New method to get all units that have CATs
  Set<String> getUnitsWithCats() {
    return _box.values.map((cat) => cat.unitCode).toSet();
  }
}

class UnitRecommendationSection extends HookConsumerWidget {
  const UnitRecommendationSection({Key? key}) : super(key: key);

  // Shared helper to fetch schedules for a unit code
  List<ClassScheduleModel> getUnitSchedules(
    String code,
    Map<String, List<ClassScheduleModel>> schedulesByUnitCode,
  ) {
    final normalizedCode = code.replaceAll(' ', '');
    return schedulesByUnitCode[normalizedCode] ?? [];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recommendationsAsync = ref.watch(unitRecommendationsProvider);
    final selectedUnitsAsync = ref.watch(selectedUnitsProvider);
    final timeConflictsAsync = ref.watch(timeConflictsProvider);
    final showSchedule = useState(false);
    final selectedDay = useState(DateTime.now().weekday);
    final showFullWeek = useState(false);

    // Fetch schedules for all eligible units
    final schedulesAsync = ref.watch(eligibleUnitsSchedulesProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with stats
          _buildStatsHeader(recommendationsAsync),
          const SizedBox(height: 24),

          // Toggle buttons
          _buildToggleButtons(showSchedule),
          const SizedBox(height: 24),

          // Main content
          schedulesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) =>
                Center(child: Text('Error loading schedules: $error')),
            data: (schedulesByUnitCode) => showSchedule.value
                ? _buildScheduleView(
                    context,
                    selectedUnitsAsync,
                    timeConflictsAsync,
                    selectedDay,
                    showFullWeek,
                    ref,
                  )
                : _buildRecommendationsView(
                    context,
                    recommendationsAsync,
                    selectedUnitsAsync,
                    schedulesByUnitCode,
                    ref,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsHeader(
    AsyncValue<UnitRecommendationStats> recommendationsAsync,
  ) {
    const int maxUnits = 56;
    const int maxUnitsPerSemester = 7;
    return recommendationsAsync.when(
      loading: () => const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: CircularProgressIndicator(),
        ),
      ),
      error: (error, stack) => Card(
        color: Colors.blue[50],
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(Icons.info_outline, color: Colors.blueGrey, size: 32),
              const SizedBox(height: 12),
              Text(
                'No unit data found.',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.blueGrey[700],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Please upload your program roadmap PDF to get personalized unit recommendations.',
                style: TextStyle(fontSize: 14, color: Colors.blueGrey[500]),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
      data: (stats) {
        // Progress over 56 units
        final completedUnits = stats.completedCount;
        final selectedUnits = stats.selectedCount;
        final totalProgressUnits = (completedUnits + selectedUnits).clamp(
          0,
          maxUnits,
        );
        final completedProgress = ((completedUnits / maxUnits) * 100).round();
        final projectedProgress = ((totalProgressUnits / maxUnits) * 100)
            .round();

        // Expected semester calculation
        final remainingUnits = (maxUnits - completedUnits - selectedUnits)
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
        final expectedSemesterString =
            '${year} ${semesterNames[semesterIndex]}';

        return Card(
          elevation: 4,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: LinearGradient(
                colors: [Colors.blue[600]!, Colors.blue[800]!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    'Unit Recommendations',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildStatItem(
                        'Eligible',
                        stats.eligibleUnits.length.toString(),
                        Icons.school,
                        Colors.white,
                      ),
                      _buildStatItem(
                        'Selected',
                        stats.selectedCount.toString(),
                        Icons.check_circle,
                        Colors.green[200]!,
                      ),
                      _buildStatItem(
                        'Completed',
                        '$completedProgress%',
                        Icons.done_all,
                        Colors.blue[200]!,
                      ),
                      _buildStatItem(
                        'Projected',
                        '$projectedProgress%',
                        Icons.trending_up,
                        Colors.orange[200]!,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Expected semester of completion: $expectedSemesterString',
                    style: TextStyle(fontSize: 16, color: Colors.white70),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatItem(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.white70)),
      ],
    );
  }

  Widget _buildToggleButtons(ValueNotifier<bool> showSchedule) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => showSchedule.value = false,
            icon: const Icon(Icons.recommend),
            label: const Text('Recommendations'),
            style: ElevatedButton.styleFrom(
              backgroundColor: !showSchedule.value
                  ? Colors.blue[600]
                  : Colors.grey[300],
              foregroundColor: !showSchedule.value
                  ? Colors.white
                  : Colors.black54,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => showSchedule.value = true,
            icon: const Icon(Icons.calendar_today),
            label: const Text('My Timetable'),
            style: ElevatedButton.styleFrom(
              backgroundColor: showSchedule.value
                  ? Colors.blue[600]
                  : Colors.grey[300],
              foregroundColor: showSchedule.value
                  ? Colors.white
                  : Colors.black54,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRecommendationsView(
    BuildContext context,
    AsyncValue<UnitRecommendationStats> recommendationsAsync,
    AsyncValue<List<String>> selectedUnitsAsync,
    Map<String, List<ClassScheduleModel>> schedulesByUnitCode,
    WidgetRef ref,
  ) {
    return recommendationsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(child: Text('Error: $error')),
      data: (stats) {
        if (stats.eligibleUnits.isEmpty) {
          return _buildEmptyState();
        }

        return selectedUnitsAsync.when(
          loading: () => const CircularProgressIndicator(),
          error: (error, stack) => Text('Error: $error'),
          data: (selectedUnitIds) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Eligible Units (${stats.eligibleUnits.length})',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (selectedUnitIds.isNotEmpty)
                      Flexible(
                        child: TextButton.icon(
                          onPressed: () async {
                            await ref.read(clearSelectedUnitsProvider.future);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('All units deselected'),
                              ),
                            );
                          },
                          icon: const Icon(Icons.clear_all),
                          label: const Text('Clear All'),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                // Batch lookup: collect all eligible unit codes, normalize, and lookup schedules once
                (() {
                  final eligibleUnitCodes = stats.eligibleUnits
                      .map((u) => u.code.replaceAll(' ', '').toUpperCase())
                      .toList();
                  // Normalize schedule map keys for lookup
                  final normalizedSchedulesByUnitCode =
                      <String, List<ClassScheduleModel>>{};
                  schedulesByUnitCode.forEach((key, value) {
                    final normalizedKey = key.replaceAll(' ', '').toUpperCase();
                    normalizedSchedulesByUnitCode[normalizedKey] = value;
                  });
                  print(
                    '*** [RECOMMENDATION] Eligible unit codes: ${eligibleUnitCodes.join(', ')} ***',
                  );
                  print(
                    '*** [RECOMMENDATION] SchedulesByUnitCode keys: ${normalizedSchedulesByUnitCode.keys.join(', ')} ***',
                  );
                  final batchSchedules = <String, List<ClassScheduleModel>>{};
                  for (final code in eligibleUnitCodes) {
                    // Only include schedules with location starting with 'LMR'
                    final allSchedules =
                        normalizedSchedulesByUnitCode[code] ?? [];
                    batchSchedules[code] = allSchedules
                        .where(
                          (schedule) => schedule.location
                              .trim()
                              .toUpperCase()
                              .startsWith('LMR'),
                        )
                        .toList();
                    print(
                      '*** [RECOMMENDATION] Lookup for code=$code, found=${batchSchedules[code]?.length ?? 0} LMR schedules ***',
                    );
                  }
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: stats.eligibleUnits.length,
                    itemBuilder: (context, index) {
                      final unit = stats.eligibleUnits[index];
                      final normalizedCode = unit.code
                          .replaceAll(' ', '')
                          .toUpperCase();
                      final isSelected = selectedUnitIds.contains(unit.code);
                      final unitSchedules =
                          batchSchedules[normalizedCode] ?? [];
                      print(
                        '*** [RECOMMENDATION] Card for unit.code=${unit.code}, normalized=$normalizedCode, schedules found=${unitSchedules.length} ***',
                      );
                      // Sort schedules by day and time for better display
                      final sortedSchedules = _sortSchedulesByDayAndTime(
                        unitSchedules,
                      );
                      return Card(
                        elevation: isSelected ? 6 : 3,
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        color: isSelected ? Colors.blue[50] : null,
                        child: Container(
                          decoration: isSelected
                              ? BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.blue[300]!,
                                    width: 2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.blue.withOpacity(0.1),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                )
                              : null,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Header Row
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? Colors.blue[100]
                                            : Colors.grey[200],
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            isSelected
                                                ? Icons.check_circle
                                                : Icons.school,
                                            color: isSelected
                                                ? Colors.blue[700]
                                                : Colors.grey[600],
                                            size: 24,
                                          ),
                                          // Show red star if CAT exists for this unit
                                          Builder(
                                            builder: (context) {
                                              final catsBox =
                                                  Hive.isBoxOpen(
                                                    CatsNotifier.boxName,
                                                  )
                                                  ? Hive.box<CatModel>(
                                                      CatsNotifier.boxName,
                                                    )
                                                  : null;
                                              if (catsBox != null) {
                                                print(
                                                  '[DEBUG] UI checking Hive for CAT: unitCode=${unit.code}, box length=${catsBox.length}',
                                                );
                                                final count = catsBox.values
                                                    .where(
                                                      (cat) =>
                                                          cat.unitCode ==
                                                          unit.code,
                                                    )
                                                    .length;
                                                print(
                                                  '[DEBUG] UI found $count CAT(s) for unitCode=${unit.code}',
                                                );
                                              }
                                              final hasCat =
                                                  catsBox != null &&
                                                  catsBox.values.any(
                                                    (cat) =>
                                                        cat.unitCode ==
                                                        unit.code,
                                                  );
                                              return hasCat
                                                  ? Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                            left: 4,
                                                          ),
                                                      child: Icon(
                                                        Icons.star,
                                                        color: Colors.red,
                                                        size: 18,
                                                      ),
                                                    )
                                                  : SizedBox.shrink();
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            unit.code,
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 18,
                                              color: isSelected
                                                  ? Colors.blue[800]
                                                  : Colors.black87,
                                            ),
                                          ),
                                          Text(
                                            unit.name.isNotEmpty
                                                ? unit.name
                                                : 'No name provided',
                                            style: TextStyle(
                                              fontSize: isSelected ? 16 : 14,
                                              fontWeight: isSelected
                                                  ? FontWeight.w500
                                                  : FontWeight.normal,
                                              color: isSelected
                                                  ? Colors.blue[900]
                                                  : Colors.grey[700],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    ElevatedButton.icon(
                                      onPressed: () async {
                                        print(
                                          '[DEBUG] Add/Remove button pressed for unit: code=${unit.code}, isSelected=$isSelected',
                                        );
                                        if (isSelected) {
                                          print(
                                            '[DEBUG] Attempting to deselect unit: ${unit.code}',
                                          );
                                          await ref.read(
                                            deselectUnitProvider(
                                              unit.code,
                                            ).future,
                                          );
                                        } else {
                                          print(
                                            '[DEBUG] Attempting to select unit: ${unit.code}',
                                          );
                                          await ref.read(
                                            selectUnitProvider(
                                              unit.code,
                                            ).future,
                                          );
                                        }
                                        ref.invalidate(
                                          unitRecommendationsProvider,
                                        );
                                        ref.invalidate(selectedUnitsProvider);
                                        ref.invalidate(
                                          selectedUnitsScheduleProvider,
                                        );
                                        ref.invalidate(
                                          eligibleUnitsSchedulesProvider,
                                        );
                                      },
                                      icon: Icon(
                                        isSelected ? Icons.remove : Icons.add,
                                        size: 18,
                                      ),
                                      label: Text(
                                        isSelected ? 'Remove' : 'Add',
                                      ),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: isSelected
                                            ? Colors.red[100]
                                            : Colors.blue[100],
                                        foregroundColor: isSelected
                                            ? Colors.red[700]
                                            : Colors.blue[700],
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 10,
                                        ),
                                        textStyle: const TextStyle(
                                          fontSize: 13,
                                        ),
                                        elevation: 0,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                // Info chips
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 4,
                                  children: [
                                    Chip(
                                      label: Text('${unit.credits} credits'),
                                      backgroundColor: Colors.green[100],
                                      labelStyle: const TextStyle(fontSize: 11),
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    Chip(
                                      label: Text(unit.semester),
                                      backgroundColor: Colors.orange[100],
                                      labelStyle: const TextStyle(fontSize: 11),
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    if (unit.isSpecializationUnit == true)
                                      Chip(
                                        avatar: Icon(
                                          Icons.star,
                                          size: 16,
                                          color: Colors.purple[700],
                                        ),
                                        label: const Text('Specialization'),
                                        backgroundColor: Colors.purple[100],
                                        labelStyle: const TextStyle(
                                          fontSize: 11,
                                        ),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                    if (unit.prerequisites.isNotEmpty)
                                      Chip(
                                        label: Text(
                                          '${unit.prerequisites.length} prereq',
                                        ),
                                        backgroundColor: Colors.blue[100],
                                        labelStyle: const TextStyle(
                                          fontSize: 11,
                                        ),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                // Schedule Section with Date & Time
                                if (sortedSchedules.isNotEmpty) ...[
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.grey[50],
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: Colors.grey[200]!,
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.schedule,
                                              size: 16,
                                              color: Colors.blue[600],
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              'Class Schedule (${sortedSchedules.length} session${sortedSchedules.length > 1 ? 's' : ''})',
                                              style: TextStyle(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 13,
                                                color: Colors.blue[800],
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        ...sortedSchedules
                                            .map(
                                              (schedule) => Container(
                                                margin: const EdgeInsets.only(
                                                  bottom: 8,
                                                ),
                                                padding: const EdgeInsets.all(
                                                  10,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: Colors.white,
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  border: Border.all(
                                                    color: Colors.grey[300]!,
                                                  ),
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: Colors.grey
                                                          .withOpacity(0.1),
                                                      blurRadius: 2,
                                                      offset: const Offset(
                                                        0,
                                                        1,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                child: Row(
                                                  children: [
                                                    // Day badge
                                                    Container(
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 8,
                                                            vertical: 4,
                                                          ),
                                                      decoration: BoxDecoration(
                                                        color: _getDayColor(
                                                          schedule.day,
                                                        ),
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              6,
                                                            ),
                                                      ),
                                                      child: Column(
                                                        children: [
                                                          Text(
                                                            schedule.day
                                                                .substring(0, 3)
                                                                .toUpperCase(),
                                                            style:
                                                                const TextStyle(
                                                                  fontSize: 12,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  color: Colors
                                                                      .white,
                                                                ),
                                                          ),
                                                          Text(
                                                            _getDayEmoji(
                                                              schedule.day,
                                                            ),
                                                            style:
                                                                const TextStyle(
                                                                  fontSize: 10,
                                                                ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    const SizedBox(width: 12),
                                                    // Time and details
                                                    Expanded(
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Row(
                                                            children: [
                                                              Icon(
                                                                Icons
                                                                    .access_time,
                                                                size: 12,
                                                                color: Colors
                                                                    .grey[600],
                                                              ),
                                                              const SizedBox(
                                                                width: 4,
                                                              ),
                                                              Text(
                                                                schedule.time,
                                                                style: TextStyle(
                                                                  fontSize: 12,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w600,
                                                                  color: Colors
                                                                      .grey[800],
                                                                ),
                                                              ),
                                                              const Spacer(),
                                                              Container(
                                                                padding:
                                                                    const EdgeInsets.symmetric(
                                                                      horizontal:
                                                                          6,
                                                                      vertical:
                                                                          2,
                                                                    ),
                                                                decoration: BoxDecoration(
                                                                  color:
                                                                      _getTypeColor(
                                                                        schedule
                                                                            .type,
                                                                      ),
                                                                  borderRadius:
                                                                      BorderRadius.circular(
                                                                        4,
                                                                      ),
                                                                ),
                                                                child: Text(
                                                                  schedule.type
                                                                      .toUpperCase(),
                                                                  style: TextStyle(
                                                                    fontSize: 9,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .bold,
                                                                    color: Colors
                                                                        .white,
                                                                  ),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                          const SizedBox(
                                                            height: 4,
                                                          ),
                                                          Row(
                                                            children: [
                                                              Icon(
                                                                Icons
                                                                    .location_on,
                                                                size: 12,
                                                                color: Colors
                                                                    .grey[600],
                                                              ),
                                                              const SizedBox(
                                                                width: 4,
                                                              ),
                                                              Expanded(
                                                                child: Text(
                                                                  schedule
                                                                      .location,
                                                                  style: TextStyle(
                                                                    fontSize:
                                                                        11,
                                                                    color: Colors
                                                                        .grey[700],
                                                                  ),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                          if (schedule
                                                              .instructor
                                                              .isNotEmpty) ...[
                                                            const SizedBox(
                                                              height: 2,
                                                            ),
                                                            Row(
                                                              children: [
                                                                Icon(
                                                                  Icons.person,
                                                                  size: 12,
                                                                  color: Colors
                                                                      .grey[600],
                                                                ),
                                                                const SizedBox(
                                                                  width: 4,
                                                                ),
                                                                Expanded(
                                                                  child: Text(
                                                                    schedule
                                                                        .instructor,
                                                                    style: TextStyle(
                                                                      fontSize:
                                                                          10,
                                                                      color: Colors
                                                                          .grey[600],
                                                                      fontStyle:
                                                                          FontStyle
                                                                              .italic,
                                                                    ),
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          ],
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            )
                                            .toList(),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                ] else ...[
                                  // No schedule available
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.orange[50],
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: Colors.orange[200]!,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.info_outline,
                                          size: 16,
                                          color: Colors.orange[600],
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'No schedule available',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.orange[800],
                                                ),
                                              ),
                                              Text(
                                                'Upload timetable file to see class times',
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  color: Colors.orange[700],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                ],
                                // Prerequisites (if any)
                                if (unit.prerequisites.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.blue[50],
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                        color: Colors.blue[200]!,
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.link,
                                              size: 14,
                                              color: Colors.blue[600],
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              'Prerequisites:',
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.blue[800],
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          unit.prerequisites.join(', '),
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.blue[700],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                                // Quick info button
                                const SizedBox(height: 12),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton.icon(
                                    onPressed: () =>
                                        _showUnitDetails(context, unit),
                                    icon: const Icon(
                                      Icons.info_outline,
                                      size: 16,
                                    ),
                                    label: const Text('More Details'),
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 4,
                                      ),
                                      textStyle: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                })(),
              ],
            );
          },
        );
      },
    );
  }

  // Helper method to sort schedules by day and time
  List<ClassScheduleModel> _sortSchedulesByDayAndTime(
    List<ClassScheduleModel> schedules,
  ) {
    final dayOrder = {
      'monday': 1,
      'tuesday': 2,
      'wednesday': 3,
      'thursday': 4,
      'friday': 5,
      'saturday': 6,
      'sunday': 7,
    };

    schedules.sort((a, b) {
      final dayA = dayOrder[a.day.toLowerCase()] ?? 8;
      final dayB = dayOrder[b.day.toLowerCase()] ?? 8;

      if (dayA != dayB) {
        return dayA.compareTo(dayB);
      }

      // If same day, sort by time
      return _parseTime(a.time).compareTo(_parseTime(b.time));
    });

    return schedules;
  }

  // Helper method to parse time for sorting
  DateTime _parseTime(String timeStr) {
    try {
      final timeRegex = RegExp(r'(\d{1,2}):(\d{2})');
      final match = timeRegex.firstMatch(timeStr);

      if (match != null) {
        final hour = int.parse(match.group(1)!);
        final minute = int.parse(match.group(2)!);
        return DateTime(2023, 1, 1, hour, minute);
      }
    } catch (e) {
      // If parsing fails, return a default time
    }
    return DateTime(2023, 1, 1, 23, 59);
  }

  // Helper method to get emoji for days
  String _getDayEmoji(String day) {
    switch (day.toLowerCase()) {
      case 'monday':
        return '📅';
      case 'tuesday':
        return '🔥';
      case 'wednesday':
        return '🌊';
      case 'thursday':
        return '⚡';
      case 'friday':
        return '🎉';
      case 'saturday':
        return '🌞';
      case 'sunday':
        return '☀️';
      default:
        return '📚';
    }
  }

  // Helper method to get color for class type
  Color _getTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'lecture':
        return Colors.blue[400]!;
      case 'tutorial':
        return Colors.green[400]!;
      case 'lab':
        return Colors.orange[400]!;
      case 'seminar':
        return Colors.purple[400]!;
      case 'workshop':
        return Colors.red[400]!;
      default:
        return Colors.grey[400]!;
    }
  }

  Color _getDayColor(String day) {
    switch (day.toLowerCase()) {
      case 'monday':
        return Colors.red[400]!;
      case 'tuesday':
        return Colors.orange[400]!;
      case 'wednesday':
        return Colors.green[400]!;
      case 'thursday':
        return Colors.blue[400]!;
      case 'friday':
        return Colors.purple[400]!;
      case 'saturday':
        return Colors.teal[400]!;
      case 'sunday':
        return Colors.pink[400]!;
      default:
        return Colors.grey[400]!;
    }
  }

  Widget _buildScheduleView(
    BuildContext context,
    AsyncValue<List<String>> selectedUnitsAsync,
    AsyncValue<Map<String, List<ClassScheduleModel>>> timeConflictsAsync,
    ValueNotifier<int> selectedDay,
    ValueNotifier<bool> showFullWeek,
    WidgetRef ref,
  ) {
    return selectedUnitsAsync.when(
      loading: () => const CircularProgressIndicator(),
      error: (error, stack) => Text('Error: $error'),
      data: (selectedUnitIds) {
        if (selectedUnitIds.isEmpty) {
          return Card(
            child: const Padding(
              padding: EdgeInsets.all(32),
              child: Column(
                children: [
                  Icon(Icons.calendar_month, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No Units Selected',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text('Select some units to see your timetable'),
                ],
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with filter controls
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Your Timetable (${selectedUnitIds.length} units)',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  children: [
                    Switch.adaptive(
                      value: showFullWeek.value,
                      onChanged: (value) => showFullWeek.value = value,
                    ),
                    const Text('Full Week'),
                  ],
                ),
              ],
            ),
            // Move Add CAT button below header row to avoid overflow
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Add CAT'),
                onPressed: () {
                  _showAddCatDialog(context, selectedUnitIds);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange[600],
                  foregroundColor: Colors.white,
                ),
              ),
            ),

            // Day selector (when not showing full week)
            if (!showFullWeek.value) ...[
              const SizedBox(height: 16),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (int i = 1; i <= 7; i++)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(_getDayNameShort(i)),
                          selected: selectedDay.value == i,
                          onSelected: (selected) {
                            if (selected) selectedDay.value = i;
                          },
                          selectedColor: Colors.blue[100],
                          checkmarkColor: Colors.blue[700],
                        ),
                      ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 16),

            // Time conflicts warning
            timeConflictsAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (error, stack) => const SizedBox.shrink(),
              data: (conflicts) {
                if (conflicts.isNotEmpty) {
                  return Card(
                    color: Colors.red[50],
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.warning, color: Colors.red),
                              const SizedBox(width: 8),
                              Text(
                                'Time Conflicts Detected!',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red[800],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'The following classes have conflicting schedules:',
                            style: TextStyle(color: Colors.red[700]),
                          ),
                          ...conflicts.entries.map(
                            (entry) => Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                '• ${entry.value.map((s) => s.unitCode).join(" & ")} on ${entry.value.first.day}',
                                style: TextStyle(color: Colors.red[600]),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),

            const SizedBox(height: 16),

            // Schedule display
            Consumer(
              builder: (context, ref, child) {
                final scheduleAsync = ref.watch(selectedUnitsScheduleProvider);

                return scheduleAsync.when(
                  loading: () => const CircularProgressIndicator(),
                  error: (error, stack) =>
                      Text('Error loading schedule: $error'),
                  data: (schedules) {
                    final allUnits = ref.read(allUnitsProvider).value ?? [];
                    final selectedUnitCodes = selectedUnitIds
                        .map((id) {
                          final unit = allUnits.firstWhere(
                            (u) => u.id == id,
                            orElse: () => UnitModel.create(
                              code: '',
                              name: '',
                              credits: 0,
                              semester: '',
                            ),
                          );
                          return unit.code.replaceAll(' ', '');
                        })
                        .where((code) => code.isNotEmpty)
                        .toList();

                    return _buildEnhancedWeeklySchedule(
                      schedules,
                      selectedUnitCodes,
                      showFullWeek.value,
                      selectedDay.value,
                      ref, // Pass ref here
                    );
                  },
                );
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildEnhancedWeeklySchedule(
    List<ClassScheduleModel> schedules,
    List<String> selectedUnitCodes,
    bool showFullWeek,
    int selectedDayNum,
    WidgetRef ref,
  ) {
    if (schedules.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              const Icon(Icons.calendar_month, size: 64, color: Colors.grey),
              const SizedBox(height: 16),
              const Text(
                'No Schedule Found',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Upload your timetable Excel/CSV file to see class schedules.',
                style: TextStyle(color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    final normalizedSchedules = schedules
        .map((schedule) {
          return ClassScheduleModel(
            unitCode: schedule.unitCode.replaceAll(' ', ''),
            unitName: schedule.unitName,
            day: schedule.day,
            time: schedule.time,
            location: schedule.location,
            type: schedule.type,
            instructor: schedule.instructor,
          );
        })
        .where(
          (schedule) =>
              schedule.location.trim().toUpperCase().startsWith('LMR'),
        )
        .toList();

    final dayGroups = <String, List<ClassScheduleModel>>{};
    for (final schedule in normalizedSchedules) {
      final day = schedule.day.toUpperCase();
      dayGroups.putIfAbsent(day, () => []).add(schedule);
    }

    const dayNames = [
      'MONDAY',
      'TUESDAY',
      'WEDNESDAY',
      'THURSDAY',
      'FRIDAY',
      'SATURDAY',
      'SUNDAY',
    ];

    if (showFullWeek) {
      return _buildWeeklyTable(dayGroups, dayNames, ref);
    } else {
      final selectedDayName = dayNames[selectedDayNum - 1];
      final daySchedules = dayGroups[selectedDayName] ?? [];
      return _buildDailySchedule(selectedDayName, daySchedules, ref);
    }
  }

  Widget _buildWeeklyTable(
    Map<String, List<ClassScheduleModel>> dayGroups,
    List<String> dayNames,
    WidgetRef ref,
  ) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Weekly Schedule',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blue[800],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: dayNames.map((day) {
                  final daySchedules = dayGroups[day] ?? [];
                  final isLast = day == dayNames.last;

                  return Container(
                    decoration: BoxDecoration(
                      border: isLast
                          ? null
                          : Border(
                              bottom: BorderSide(color: Colors.grey[200]!),
                            ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 80,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _getDayColor(day),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    day.substring(0, 3),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${daySchedules.length} classes',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: daySchedules.isEmpty
                                ? Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 8,
                                    ),
                                    child: Text(
                                      'No classes',
                                      style: TextStyle(
                                        color: Colors.grey[500],
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                  )
                                : Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: daySchedules
                                        .map(
                                          (schedule) =>
                                              _buildScheduleChip(schedule, ref),
                                        )
                                        .toList(),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDailySchedule(
    String dayName,
    List<ClassScheduleModel> daySchedules,
    WidgetRef ref,
  ) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _getDayColor(dayName),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    dayName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '${daySchedules.length} classes',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (daySchedules.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.free_breakfast,
                        size: 48,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'No classes scheduled',
                        style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                      ),
                      Text(
                        'Enjoy your free day!',
                        style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                ),
              )
            else
              Column(
                children: daySchedules
                    .map(
                      (schedule) => _buildDetailedScheduleItem(schedule, ref),
                    )
                    .toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildScheduleChip(ClassScheduleModel schedule, WidgetRef ref) {
    final unitsWithCats = ref.watch(unitsWithCatsProvider);
    final hasCat = unitsWithCats.contains(schedule.unitCode);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: hasCat ? Colors.red[50] : Colors.blue[100],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: hasCat ? Colors.red[200]! : Colors.blue[200]!,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    schedule.unitCode,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: hasCat ? Colors.red[800] : Colors.blue[800],
                    ),
                  ),
                  if (hasCat)
                    Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: Icon(Icons.star, size: 12, color: Colors.red),
                    ),
                ],
              ),
              if (schedule.unitName.isNotEmpty)
                Text(
                  schedule.unitName,
                  style: TextStyle(
                    fontSize: 10,
                    color: hasCat ? Colors.red[900] : Colors.blue[900],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              Text(
                schedule.time,
                style: TextStyle(
                  fontSize: 10,
                  color: hasCat ? Colors.red[700] : Colors.blue[700],
                ),
              ),
              Text(
                schedule.location,
                style: TextStyle(
                  fontSize: 9,
                  color: hasCat ? Colors.red[600] : Colors.blue[600],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailedScheduleItem(
    ClassScheduleModel schedule,
    WidgetRef ref,
  ) {
    // Use the provider to check if this unit has CATs
    final unitsWithCats = ref.watch(unitsWithCatsProvider);
    final hasCat = unitsWithCats.contains(schedule.unitCode);

    // Get CAT details for display
    final catsForUnit = ref
        .watch(catsProvider)
        .where((cat) => cat.unitCode == schedule.unitCode)
        .toList();

    String dateString = '';
    if (catsForUnit.isNotEmpty && catsForUnit.first.date != null) {
      final d = catsForUnit.first.date!;
      dateString =
          '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.blue[400],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Unit code row with star indicator
                Row(
                  children: [
                    Text(
                      schedule.unitCode,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (hasCat) Icon(Icons.star, color: Colors.red, size: 18),
                  ],
                ),

                if (schedule.unitName.isNotEmpty)
                  Text(
                    schedule.unitName,
                    style: TextStyle(fontSize: 13, color: Colors.blue[900]),
                    maxLines: null,
                    overflow: TextOverflow.visible,
                  ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.access_time, size: 14, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(
                      schedule.time +
                          (dateString.isNotEmpty ? ' ($dateString)' : ''),
                      style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                    ),
                    const SizedBox(width: 16),
                    Icon(Icons.location_on, size: 14, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        schedule.location,
                        style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                      ),
                    ),
                  ],
                ),
                if (schedule.instructor.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.person, size: 14, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text(
                        schedule.instructor,
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ],
                // Show CAT details if available
                if (hasCat && catsForUnit.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  ...catsForUnit
                      .map(
                        (cat) => Container(
                          padding: const EdgeInsets.all(8),
                          margin: const EdgeInsets.only(bottom: 4),
                          decoration: BoxDecoration(
                            color: Colors.red[50],
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: Colors.red[200]!),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.quiz,
                                size: 14,
                                color: Colors.red[600],
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'CAT ${cat.catNumber} - ${cat.time}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.red[800],
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                cat.type,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.red[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getDayNameShort(int weekday) {
    switch (weekday) {
      case 1:
        return 'Mon';
      case 2:
        return 'Tue';
      case 3:
        return 'Wed';
      case 4:
        return 'Thu';
      case 5:
        return 'Fri';
      case 6:
        return 'Sat';
      case 7:
        return 'Sun';
      default:
        return '';
    }
  }

  Widget _buildEmptyState() {
    return Card(
      child: const Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(Icons.school_outlined, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No Eligible Units Found',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'Make sure you have:\n'
              '• Uploaded your roadmap PDF\n'
              '• Marked completed units\n'
              '• Uploaded current semester PDF',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  void _showUnitDetails(BuildContext context, UnitModel unit) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(unit.code),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                unit.name.isNotEmpty ? unit.name : 'No name provided',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 12),
              _buildDetailRow('Credits', unit.credits.toString()),
              _buildDetailRow('Semester', unit.semester),
              if (unit.prerequisites.isNotEmpty) ...[
                const SizedBox(height: 8),
                const Text(
                  'Prerequisites:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                ...unit.prerequisites.map(
                  (prereq) => Padding(
                    padding: const EdgeInsets.only(left: 16, top: 4),
                    child: Text('• $prereq'),
                  ),
                ),
              ],
              const SizedBox(height: 8),
              _buildDetailRow(
                'Offered This Semester',
                unit.isOfferedThisSemester == null
                    ? 'Unknown'
                    : (unit.isOfferedThisSemester! ? 'Yes' : 'No'),
              ),
              _buildDetailRow(
                'Completed',
                unit.isCompleted == null
                    ? 'Unknown'
                    : (unit.isCompleted! ? 'Yes' : 'No'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  // Show dialog to add CAT
  void _showAddCatDialog(BuildContext context, List<String> selectedUnitIds) {
    showDialog(
      context: context,
      builder: (context) => Consumer(
        builder: (context, ref, child) {
          String? selectedUnit;
          int catNumber = 1;
          String catTime = '';
          String catType = 'Physical';
          DateTime? selectedDate;

          return StatefulBuilder(
            builder: (context, setState) {
              return AlertDialog(
                title: const Text('Add CAT'),
                content: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Select Unit:'),
                      DropdownButton<String>(
                        value: selectedUnit,
                        isExpanded: true,
                        items: selectedUnitIds.map((unit) {
                          return DropdownMenuItem<String>(
                            value: unit,
                            child: Text(unit),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedUnit = value;
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      const Text('CAT Number:'),
                      DropdownButton<int>(
                        value: catNumber,
                        items: [1, 2, 3].map((num) {
                          return DropdownMenuItem<int>(
                            value: num,
                            child: Text('CAT $num'),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            catNumber = value ?? 1;
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      const Text('CAT Date:'),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              selectedDate == null
                                  ? 'No date selected'
                                  : '${selectedDate!.year}-${selectedDate!.month.toString().padLeft(2, '0')}-${selectedDate!.day.toString().padLeft(2, '0')}',
                            ),
                          ),
                          TextButton(
                            onPressed: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: DateTime.now(),
                                firstDate: DateTime(2020),
                                lastDate: DateTime(2100),
                              );
                              if (picked != null) {
                                setState(() {
                                  selectedDate = picked;
                                });
                              }
                            },
                            child: const Text('Pick Date'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text('CAT Time:'),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              catTime.isEmpty ? 'No time selected' : catTime,
                            ),
                          ),
                          TextButton(
                            onPressed: () async {
                              final picked = await showTimePicker(
                                context: context,
                                initialTime: TimeOfDay.now(),
                              );
                              if (picked != null) {
                                setState(() {
                                  catTime = picked.format(context);
                                });
                              }
                            },
                            child: const Text('Pick Time'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text('CAT Type:'),
                      DropdownButton<String>(
                        value: catType,
                        items: ['Physical', 'Online'].map((type) {
                          return DropdownMenuItem<String>(
                            value: type,
                            child: Text(type),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            catType = value ?? 'Physical';
                          });
                        },
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed:
                        selectedUnit == null ||
                            catTime.isEmpty ||
                            selectedDate == null
                        ? null
                        : () async {
                            final cat = CatModel(
                              unitCode: selectedUnit!,
                              catNumber: catNumber,
                              time: catTime,
                              type: catType,
                              date: selectedDate,
                            );

                            try {
                              await ref.read(catsProvider.notifier).addCat(cat);

                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'CAT $catNumber for $selectedUnit added at $catTime on ${selectedDate!.year}-${selectedDate!.month.toString().padLeft(2, '0')}-${selectedDate!.day.toString().padLeft(2, '0')} ($catType)',
                                  ),
                                ),
                              );
                            } catch (e) {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Error adding CAT: $e'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          },
                    child: const Text('Add'),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
