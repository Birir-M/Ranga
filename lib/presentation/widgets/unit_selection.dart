import 'dart:io';
// import 'package:academic_timetable/domain/repositories/timetable_repository.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:academic_timetable/presentation/providers/timetable_provider.dart';
import 'package:academic_timetable/data/models/unit_model.dart';
import 'package:academic_timetable/presentation/widgets/file_upload_card.dart';

class UnitSelectionSection extends HookConsumerWidget {
  const UnitSelectionSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allUnitsAsync = ref.watch(allUnitsProvider);
    final completedUnitsAsync = ref.watch(completedUnitsProvider);
    final pageState = useState<int>(0); // 0: All Units, 1: Completed Units

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Roadmap PDF Upload Section
          FileUploadCard(
            title: 'Program Roadmap PDF',
            description:
                'Upload the PDF containing your program roadmap with all units',
            onFileSelected: (file) async {
              if (file.extension == 'pdf') {
                try {
                  final repository = ref.read(timetableRepositoryProvider);
                  await repository.processRoadmapPdf(File(file.path!));
                  final _ = ref.refresh(allUnitsProvider);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Roadmap processed successfully'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Error processing roadmap: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              }
            },
          ),
          const SizedBox(height: 24),

          // Stats Header
          allUnitsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(child: Text('Error: $error')),
            data: (allUnits) {
              return completedUnitsAsync.when(
                loading: () => const SizedBox.shrink(),
                error: (error, stack) => const SizedBox.shrink(),
                data: (completedUnits) {
                  final completedUnitModels = allUnits
                      .where((unit) => completedUnits.contains(unit.id))
                      .toList();
                  final specializationUnits = completedUnitModels
                      .where((u) => u.isSpecializationUnit == true)
                      .toList();
                  final percent = completedUnits.isEmpty
                      ? 0
                      : ((completedUnits.length / 56) * 100)
                            .clamp(0, 100)
                            .toInt();
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blueGrey[50],
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blueGrey.withOpacity(0.08),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildStatItem(
                          'Total Units',
                          '${allUnits.length}',
                          Icons.list_alt,
                          Colors.blue,
                        ),
                        _buildStatItem(
                          'Completed',
                          '${completedUnits.length}/56',
                          Icons.check_circle,
                          Colors.green,
                        ),
                        _buildStatItem(
                          'Specialization',
                          '${specializationUnits.length}/6',
                          Icons.star,
                          Colors.purple,
                        ),
                        _buildStatItem(
                          'Completion',
                          '$percent%',
                          Icons.percent,
                          Colors.teal,
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
          const SizedBox(height: 12),

          // Toggle Buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: () => pageState.value = 0,
                style: ElevatedButton.styleFrom(
                  backgroundColor: pageState.value == 0
                      ? Colors.blue
                      : Colors.blueGrey[100],
                  foregroundColor: pageState.value == 0
                      ? Colors.white
                      : Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('All Units'),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: () => pageState.value = 1,
                style: ElevatedButton.styleFrom(
                  backgroundColor: pageState.value == 1
                      ? Colors.green
                      : Colors.blueGrey[100],
                  foregroundColor: pageState.value == 1
                      ? Colors.white
                      : Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('Completed Units'),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Switchable Views
          pageState.value == 0
              ? _buildAllUnitsSectionRestrict(
                  allUnitsAsync,
                  completedUnitsAsync,
                  context,
                  ref,
                )
              : _buildCompletedUnitsSectionRestrict(
                  allUnitsAsync,
                  completedUnitsAsync,
                  ref,
                ),
        ],
      ),
    );
  }

  // Restrict logic: max 56 units, max 6 specialization units
  Widget _buildAllUnitsSectionRestrict(
    AsyncValue<List<UnitModel>> allUnitsAsync,
    AsyncValue<List<String>> completedUnitsAsync,
    BuildContext context,
    WidgetRef ref,
  ) {
    return allUnitsAsync.when(
      loading: () => const CircularProgressIndicator(),
      error: (error, stack) => Text('Error: $error'),
      data: (allUnits) {
        return completedUnitsAsync.when(
          loading: () => const SizedBox.shrink(),
          error: (error, stack) => const SizedBox.shrink(),
          data: (completedUnits) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'All Units from Roadmap (${allUnits.length})',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                allUnits.isEmpty
                    ? Column(
                        children: [
                          const Text(
                            'No units found. Please upload the roadmap PDF above.',
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => _showAddUnitDialog(context, ref),
                            child: const Text('Add Unit Manually'),
                          ),
                        ],
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: allUnits.length,
                        itemBuilder: (context, index) {
                          final unit = allUnits[index];
                          final isCompleted = completedUnits.contains(unit.id);
                          final completedUnitModels = allUnits
                              .where((u) => completedUnits.contains(u.id))
                              .toList();
                          final specializationUnits = completedUnitModels
                              .where((u) => u.isSpecializationUnit == true)
                              .toList();
                          final canMarkCompleted =
                              (!isCompleted && completedUnits.length < 56) &&
                              (!(unit.isSpecializationUnit == true &&
                                  specializationUnits.length >= 6));
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            color: isCompleted ? Colors.green[50] : null,
                            child: ListTile(
                              leading: isCompleted
                                  ? const Icon(
                                      Icons.check_circle,
                                      color: Colors.green,
                                    )
                                  : const Icon(
                                      Icons.radio_button_unchecked,
                                      color: Colors.grey,
                                    ),
                              title: Text(unit.code),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    unit.name.isNotEmpty
                                        ? unit.name
                                        : 'No name provided',
                                  ),
                                  Text(
                                    '${unit.credits} credits • ${unit.semester}',
                                  ),
                                  if (unit.isSpecializationUnit == true)
                                    Container(
                                      margin: const EdgeInsets.only(top: 4),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.blue[100],
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        'Specialization Unit',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.blue[800],
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit),
                                    onPressed: () =>
                                        _showEditUnitDialog(context, ref, unit),
                                    tooltip: 'Edit Unit',
                                  ),
                                  isCompleted
                                      ? IconButton(
                                          icon: const Icon(
                                            Icons.remove_circle,
                                            color: Colors.red,
                                          ),
                                          onPressed: () => _unmarkUnitCompleted(
                                            unit.id,
                                            ref,
                                          ),
                                        )
                                      : IconButton(
                                          icon: Icon(
                                            Icons.add_circle,
                                            color: canMarkCompleted
                                                ? Colors.green
                                                : Colors.grey,
                                          ),
                                          onPressed: canMarkCompleted
                                              ? () => _markUnitCompleted(
                                                  unit.id,
                                                  unit.code,
                                                  context,
                                                  ref,
                                                )
                                              : null,
                                          tooltip: canMarkCompleted
                                              ? 'Mark as completed'
                                              : (completedUnits.length >= 56
                                                    ? 'Max 56 completed units reached'
                                                    : (unit.isSpecializationUnit ==
                                                                  true &&
                                                              specializationUnits
                                                                      .length >=
                                                                  6
                                                          ? 'Max 6 specialization units reached'
                                                          : 'Cannot mark as completed')),
                                        ),
                                ],
                              ),
                              onTap: () => _showUnitDetails(context, unit),
                            ),
                          );
                        },
                      ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildCompletedUnitsSectionRestrict(
    AsyncValue<List<UnitModel>> allUnitsAsync,
    AsyncValue<List<String>> completedUnitsAsync,
    WidgetRef ref,
  ) {
    return allUnitsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(child: Text('Error: $error')),
      data: (allUnits) {
        return completedUnitsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(child: Text('Error: $error')),
          data: (completedUnits) {
            final completedUnitModels = allUnits
                .where((unit) => completedUnits.contains(unit.id))
                .toList();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                completedUnitModels.isEmpty
                    ? Container(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        alignment: Alignment.center,
                        child: Text(
                          'No units marked as completed yet.',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.blueGrey[400],
                          ),
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: completedUnitModels.length,
                        separatorBuilder: (context, idx) =>
                            const Divider(height: 1, color: Colors.blueGrey),
                        itemBuilder: (context, idx) {
                          final unit = completedUnitModels[idx];
                          return ListTile(
                            leading: unit.isSpecializationUnit == true
                                ? Icon(
                                    Icons.star,
                                    color: Colors.purple[700],
                                    size: 22,
                                  )
                                : Icon(
                                    Icons.circle,
                                    color: Colors.green[700],
                                    size: 14,
                                  ),
                            title: Text(
                              unit.name.isNotEmpty ? unit.name : unit.code,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.blueGrey[900],
                              ),
                            ),
                            subtitle: Text(
                              '${unit.code} • ${unit.credits} credits • ${unit.semester}',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.blueGrey[600],
                              ),
                            ),
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.close,
                                color: Colors.red,
                                size: 20,
                              ),
                              tooltip: 'Unmark as completed',
                              onPressed: () =>
                                  _unmarkUnitCompleted(unit.id, ref),
                            ),
                          );
                        },
                      ),
              ],
            );
          },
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
            color: Colors.black87,
          ),
        ),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.black54)),
      ],
    );
  }

  // Helper methods for unit operations
  Future<void> _markUnitCompleted(
    String unitId,
    String unitCode,
    BuildContext context,
    WidgetRef ref,
  ) async {
    try {
      final repository = ref.read(timetableRepositoryProvider);
      await repository.markUnitCompleted(unitId);

      // Use refresh instead of invalidate
      final _ = ref.refresh(completedUnitsProvider);
      final _ = ref.refresh(allUnitsProvider);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$unitCode marked as completed')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error marking unit as completed: $e')),
        );
      }
    }
  }

  Future<void> _unmarkUnitCompleted(String unitId, WidgetRef ref) async {
    try {
      final repository = ref.read(timetableRepositoryProvider);
      await repository.unmarkUnitCompleted(unitId);
      final _ = ref.refresh(completedUnitsProvider);
      final _ = ref.refresh(allUnitsProvider);
    } catch (e) {
      debugPrint('Error unmarking unit: $e');
    }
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
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text('Credits: ${unit.credits}'),
              Text('Semester: ${unit.semester}'),
              if (unit.isSpecializationUnit == true)
                Text(
                  'Type: Specialization Unit',
                  style: TextStyle(
                    color: Colors.blue[700],
                    fontWeight: FontWeight.bold,
                  ),
                ),
              const SizedBox(height: 8),
              if (unit.prerequisites.isNotEmpty) ...[
                const Text(
                  'Prerequisites:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                ...unit.prerequisites.map((prereq) => Text('• $prereq')),
              ],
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

  void _showEditUnitDialog(
    BuildContext context,
    WidgetRef ref,
    UnitModel unit,
  ) {
    final codeController = TextEditingController(text: unit.code);
    final nameController = TextEditingController(text: unit.name);
    final creditsController = TextEditingController(
      text: unit.credits.toString(),
    );
    final semesterController = TextEditingController(text: unit.semester);
    final isSpecializationController = ValueNotifier<bool>(
      unit.isSpecializationUnit ?? false,
    );

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Edit Unit'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: codeController,
                    decoration: const InputDecoration(labelText: 'Unit Code'),
                  ),
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Unit Name'),
                  ),
                  TextField(
                    controller: creditsController,
                    decoration: const InputDecoration(labelText: 'Credits'),
                    keyboardType: TextInputType.number,
                  ),
                  TextField(
                    controller: semesterController,
                    decoration: const InputDecoration(labelText: 'Semester'),
                  ),
                  const SizedBox(height: 16),
                  ValueListenableBuilder<bool>(
                    valueListenable: isSpecializationController,
                    builder: (context, isSpecialization, child) {
                      return Row(
                        children: [
                          Checkbox(
                            value: isSpecialization,
                            onChanged: (value) {
                              isSpecializationController.value = value ?? false;
                            },
                          ),
                          const Text('Specialization Unit'),
                        ],
                      );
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
                onPressed: () async {
                  final updatedUnit = unit.copyWith(
                    code: codeController.text.trim(),
                    name: nameController.text.trim(),
                    credits:
                        int.tryParse(creditsController.text) ?? unit.credits,
                    semester: semesterController.text.trim(),
                    isSpecializationUnit: isSpecializationController.value,
                  );

                  // Validate input
                  if (updatedUnit.code.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Unit code is required')),
                    );
                    return;
                  }

                  try {
                    await ref.read(unitUpdateProvider(updatedUnit).future);

                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${unit.code} updated successfully'),
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error updating unit: $e')),
                      );
                    }
                  }
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showAddUnitDialog(BuildContext context, WidgetRef ref) {
    final codeController = TextEditingController();
    final nameController = TextEditingController();
    final creditsController = TextEditingController();
    final semesterController = TextEditingController();
    final isSpecializationController = ValueNotifier<bool>(false);

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Add New Unit'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: codeController,
                    decoration: const InputDecoration(labelText: 'Unit Code*'),
                  ),
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Unit Name'),
                  ),
                  TextField(
                    controller: creditsController,
                    decoration: const InputDecoration(labelText: 'Credits'),
                    keyboardType: TextInputType.number,
                  ),
                  TextField(
                    controller: semesterController,
                    decoration: const InputDecoration(labelText: 'Semester'),
                  ),
                  const SizedBox(height: 16),
                  ValueListenableBuilder<bool>(
                    valueListenable: isSpecializationController,
                    builder: (context, isSpecialization, child) {
                      return Row(
                        children: [
                          Checkbox(
                            value: isSpecialization,
                            onChanged: (value) {
                              isSpecializationController.value = value ?? false;
                            },
                          ),
                          const Text('Specialization Unit'),
                        ],
                      );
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
                onPressed: () async {
                  if (codeController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Unit code is required')),
                    );
                    return;
                  }

                  final newUnit = UnitModel.create(
                    code: codeController.text.trim(),
                    name: nameController.text.trim(),
                    credits: int.tryParse(creditsController.text) ?? 0,
                    semester: semesterController.text.trim(),
                    prerequisites: [],
                    isCompleted: false,
                    isOfferedThisSemester: true,
                    isSpecializationUnit: isSpecializationController.value,
                  );

                  try {
                    await ref.read(unitAddProvider(newUnit).future);

                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${newUnit.code} added successfully'),
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error adding unit: $e')),
                      );
                    }
                  }
                },
                child: const Text('Add'),
              ),
            ],
          );
        },
      ),
    );
  }
}
