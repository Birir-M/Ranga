import 'dart:io';

import 'package:academic_timetable/domain/repositories/timetable_repository.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:academic_timetable/presentation/providers/timetable_provider.dart';
import 'package:academic_timetable/data/models/unit_model.dart';
import 'package:academic_timetable/presentation/widgets/file_upload_card.dart';
import 'package:uuid/uuid.dart';

class CurrentSemesterUnitsPage extends HookConsumerWidget {
  const CurrentSemesterUnitsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final availableUnitsAsync = ref.watch(availableUnitsProvider);
    final allUnitsAsync = ref.watch(allUnitsProvider);
    final repository = ref.read(timetableRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Current Semester Units'),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
        elevation: 4,
        actions: [
          // PDF upload button
          IconButton(
            icon: const Icon(Icons.upload_file),
            tooltip: 'Upload Current Semester PDF',
            onPressed: () async {
              FilePickerResult? result = await FilePicker.platform.pickFiles(
                type: FileType.custom,
                allowedExtensions: ['pdf'],
              );

              if (result != null) {
                final file = File(result.files.single.path!);
                await repository.processCurrentSemesterPdf(file);
                ref.invalidate(availableUnitsProvider);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Current semester units processed successfully',
                    ),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
          ),
          // Existing add unit button
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Add New Unit',
            onPressed: () => _showAddUnitDialog(context, ref, repository),
          ),
        ],
      ),
      body: availableUnitsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                'Error loading units',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                error.toString(),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => ref.invalidate(availableUnitsProvider),
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
        data: (availableUnits) {
          if (availableUnits.isEmpty) {
            return _buildNoUnitsUI(context, ref, allUnitsAsync, repository);
          }

          return _buildUnitsList(context, availableUnits, repository, ref);
        },
      ),
    );
  }

  Widget _buildNoUnitsUI(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<List<UnitModel>> allUnitsAsync,
    TimetableRepository repository,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(Icons.school, size: 80, color: Colors.grey),
          const SizedBox(height: 20),
          Text(
            'No Units Available for This Semester',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.grey[700],
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            'You need to process the current semester PDF to see available units, '
            'or you can manually select from all units in your roadmap.',
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          FileUploadCard(
            title: 'Current Semester PDF',
            description:
                'Upload the PDF listing units offered this semester to automatically mark them as available',
            onFileSelected: (file) async {
              if (file.extension == 'pdf') {
                await repository.processCurrentSemesterPdf(File(file.path!));
                ref.invalidate(availableUnitsProvider);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Current semester units processed successfully',
                    ),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
          ),
          const SizedBox(height: 16),
          allUnitsAsync.when(
            loading: () => const CircularProgressIndicator(),
            error: (error, stack) => Text('Error: $error'),
            data: (allUnits) {
              if (allUnits.isEmpty) {
                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.warning, color: Colors.orange),
                            const SizedBox(width: 12),
                            Text(
                              'No Units Found',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Please upload your program roadmap PDF first to see all available units',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                );
              }

              return Card(
                elevation: 3,
                margin: const EdgeInsets.symmetric(vertical: 10),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.playlist_add_check,
                            color: Colors.green,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Manual Unit Selection',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Select from all units in your roadmap to mark them as offered this semester',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) => _buildUnitSelectionDialog(
                              context,
                              allUnits,
                              repository,
                              ref,
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green[700],
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Select Units Manually'),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildUnitsList(
    BuildContext context,
    List<UnitModel> availableUnits,
    TimetableRepository repository,
    WidgetRef ref,
  ) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.blue[50],
          child: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.green),
              const SizedBox(width: 12),
              Text(
                '${availableUnits.length} units available this semester',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[900],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: availableUnits.length,
            itemBuilder: (context, index) {
              final unit = availableUnits[index];
              return _buildUnitCard(context, unit, ref, repository);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildUnitCard(
    BuildContext context,
    UnitModel unit,
    WidgetRef ref,
    TimetableRepository repository,
  ) {
    // Convert semester to use numbers and y/sem
    final semesterParts = unit.semester.split(' ');
    final modifiedSemester = semesterParts
        .map((part) {
          if (part.toLowerCase() == 'first') return '1';
          if (part.toLowerCase() == 'second') return '2';
          if (part.toLowerCase() == 'semester') return 'sem';
          if (part.toLowerCase() == 'year') return 'y';
          return part;
        })
        .join(' ');

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.blue[100],
          child: Text(
            unit.code.substring(0, 2),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          unit.code,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(unit.name, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 4),
            _buildInfoChip(modifiedSemester, Icons.calendar_today),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, size: 16),
              onPressed: () =>
                  _showEditUnitDialog(context, unit, ref, repository),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16),
          ],
        ),
        onTap: () => _showUnitDetails(context, unit),
      ),
    );
  }

  Widget _buildInfoChip(String text, IconData icon) {
    return Chip(
      label: Text(text),
      avatar: Icon(icon, size: 16),
      backgroundColor: Colors.grey[100],
      labelStyle: const TextStyle(fontSize: 12),
      visualDensity: VisualDensity.compact,
    );
  }

  Widget _buildUnitSelectionDialog(
    BuildContext context,
    List<UnitModel> allUnits,
    TimetableRepository repository,
    WidgetRef ref,
  ) {
    final selectedUnits = useState<Set<String>>({});

    return AlertDialog(
      title: const Text('Select Units for This Semester'),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Select units that are offered this semester:',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 300,
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: allUnits.length,
                itemBuilder: (context, index) {
                  final unit = allUnits[index];
                  final isSelected = selectedUnits.value.contains(unit.id);

                  return CheckboxListTile(
                    title: Text(unit.code),
                    subtitle: Text(unit.name),
                    value: isSelected,
                    onChanged: (value) {
                      final newSelection = Set<String>.from(
                        selectedUnits.value,
                      );
                      if (value == true) {
                        newSelection.add(unit.id);
                      } else {
                        newSelection.remove(unit.id);
                      }
                      selectedUnits.value = newSelection;
                    },
                  );
                },
              ),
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
            if (selectedUnits.value.isNotEmpty) {
              await ref.read(
                updateUnitsOfferingProvider((
                  unitIds: selectedUnits.value.toList(),
                  isOffered: true,
                )).future,
              );
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    '${selectedUnits.value.length} units marked as offered this semester',
                  ),
                  backgroundColor: Colors.green,
                ),
              );
            }
          },
          child: const Text('Save Selection'),
        ),
      ],
    );
  }

  void _showAddUnitDialog(
    BuildContext context,
    WidgetRef ref,
    TimetableRepository repository,
  ) {
    final codeController = TextEditingController();
    final nameController = TextEditingController();
    final creditsController = TextEditingController();
    final semesterController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Unit'),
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
                decoration: const InputDecoration(
                  labelText: 'Semester (e.g., 1 y 1 sem)',
                ),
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
              try {
                final newUnit = UnitModel.create(
                  code: codeController.text.trim(),
                  name: nameController.text.trim(),
                  credits: int.parse(creditsController.text.trim()),
                  semester: semesterController.text.trim(),
                );
                await ref.read(unitAddProvider(newUnit).future);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Unit added successfully'),
                    backgroundColor: Colors.green,
                  ),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error adding unit: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Add Unit'),
          ),
        ],
      ),
    );
  }

  void _showEditUnitDialog(
    BuildContext context,
    UnitModel unit,
    WidgetRef ref,
    TimetableRepository repository,
  ) {
    final codeController = TextEditingController(text: unit.code);
    final nameController = TextEditingController(text: unit.name);
    final creditsController = TextEditingController(
      text: unit.credits.toString(),
    );
    final semesterController = TextEditingController(text: unit.semester);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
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
                decoration: const InputDecoration(
                  labelText: 'Semester (e.g., 1 y 1 sem)',
                ),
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
              try {
                final updatedUnit = unit.copyWith(
                  code: codeController.text.trim(),
                  name: nameController.text.trim(),
                  credits: int.parse(creditsController.text.trim()),
                  semester: semesterController.text.trim(),
                );
                await ref.read(unitUpdateProvider(updatedUnit).future);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Unit updated successfully'),
                    backgroundColor: Colors.green,
                  ),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error updating unit: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Save Changes'),
          ),
        ],
      ),
    );
  }

  void _showUnitDetails(BuildContext context, UnitModel unit) {
    // Convert semester to use numbers and y/sem
    final semesterParts = unit.semester.split(' ');
    final modifiedSemester = semesterParts
        .map((part) {
          if (part.toLowerCase() == 'one') return '1';
          if (part.toLowerCase() == 'two') return '2';
          if (part.toLowerCase() == 'semester') return 'sem';
          if (part.toLowerCase() == 'year') return 'y';
          return part;
        })
        .join(' ');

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
                unit.name,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _buildDetailRow('Semester', modifiedSemester),
              if (unit.prerequisites.isNotEmpty) ...[
                const SizedBox(height: 16),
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

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value),
        ],
      ),
    );
  }
}
