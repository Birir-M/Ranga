import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:file_picker/file_picker.dart';

class FileUploadCard extends HookWidget {
  final String title;
  final String description;
  final ValueChanged<PlatformFile> onFileSelected;

  const FileUploadCard({
    super.key,
    required this.title,
    required this.description,
    required this.onFileSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isLoading = useState(false);

    Future<void> pickFile(List<String> allowedExtensions) async {
      try {
        isLoading.value = true;
        final result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: allowedExtensions,
        );

        if (result != null && result.files.single.path != null) {
          onFileSelected(result.files.single);
        }
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      } finally {
        isLoading.value = false;
      }
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(description, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 16),
            isLoading.value
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: () => pickFile(['pdf', 'xlsx', 'xls', 'csv']),
                    child: const Text('Select File'),
                  ),
          ],
        ),
      ),
    );
  }
}
