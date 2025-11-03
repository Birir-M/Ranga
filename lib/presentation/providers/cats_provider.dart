import 'package:hooks_riverpod/legacy.dart';
import 'package:riverpod/riverpod.dart';
import 'package:academic_timetable/presentation/widgets/unit_recommendation.dart';

final catsProvider = StateNotifierProvider<CatsNotifier, List<CatModel>>(
  (ref) => CatsNotifier(),
);

// Provider to get all units that have CATs
final unitsWithCatsProvider = Provider<Set<String>>((ref) {
  final cats = ref.watch(catsProvider);
  return cats.map((cat) => cat.unitCode).toSet();
});
// Ensure CatModel supports Hive date field
