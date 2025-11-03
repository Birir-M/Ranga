import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:academic_timetable/presentation/providers/timetable_provider.dart';
import 'package:academic_timetable/presentation/widgets/file_upload_card.dart';

class FileUploadSection extends HookConsumerWidget {
  const FileUploadSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repository = ref.read(timetableRepositoryProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          FileUploadCard(
            title: 'Program Roadmap PDF',
            description:
                'Upload the PDF containing your program roadmap with all units',
            onFileSelected: (file) async {
              if (file.extension == 'pdf') {
                await repository.processRoadmapPdf(File(file.path!));
                ref.invalidate(allUnitsProvider);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Roadmap processed successfully'),
                  ),
                );
              }
            },
          ),
          const SizedBox(height: 16),
          FileUploadCard(
            title: 'Current Semester PDF',
            description: 'Upload the PDF listing units offered this semester',
            onFileSelected: (file) async {
              if (file.extension == 'pdf') {
                await repository.processCurrentSemesterPdf(File(file.path!));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Current semester units processed'),
                  ),
                );
              }
            },
          ),
          const SizedBox(height: 16),
          FileUploadCard(
            title: 'Timetable Excel',
            description: 'Upload the Excel file with class timetable',
            onFileSelected: (file) async {
              final ext = file.extension?.toLowerCase();
              if (ext == 'xlsx') {
                await repository.processTimetableExcel(File(file.path!));
              } else if (ext == 'csv') {
                await repository.processTimetableCsv(File(file.path!));
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Unsupported file format: .$ext')),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
