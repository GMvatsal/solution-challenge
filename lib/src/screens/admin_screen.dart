import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';

/// Fix #6: Replaced the bare spinner with a multi-stage loading indicator
/// so the Admin knows the pipeline is progressing (Upload → Extract → Save)
/// instead of seeing a frozen spinner for up to 30 seconds.
class AdminScreen extends StatefulWidget {
  @override
  _AdminScreenState createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final ImagePicker _picker = ImagePicker();
  final ApiService _apiService = ApiService();

  /// Null means idle; a non-null string is the current processing stage.
  String? _loadingStage;

  Future<void> _pickImageAndProcess() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;

    // Stage 1: uploading bytes to the backend
    setState(() => _loadingStage = 'Uploading image…');
    await Future.delayed(const Duration(milliseconds: 300)); // let UI repaint

    // Stage 2: Vision API + Gemini extraction (happens inside ApiService)
    setState(() => _loadingStage = 'Extracting text with Vision API…');
    final result = await _apiService.processReport(image);

    // Stage 3: brief "Saving to Firestore" feedback (done server-side)
    if (result != null) {
      setState(() => _loadingStage = 'Saving to database…');
      await Future.delayed(const Duration(milliseconds: 400));
    }

    if (!mounted) return;
    setState(() => _loadingStage = null);

    if (result != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Success! Category: ${result.category}, Urgency: ${result.urgency}/5',
          ),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 4),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to process image. Check backend logs.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = _loadingStage != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        centerTitle: true,
      ),
      body: Center(
        child: isLoading
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    _loadingStage!,
                    style: const TextStyle(fontSize: 16, color: Colors.black54),
                  ),
                ],
              )
            : const Text(
                'Tap the camera button to upload a report.',
                style: TextStyle(fontSize: 16),
              ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: isLoading ? null : _pickImageAndProcess,
        tooltip: 'Upload Image Report',
        child: const Icon(Icons.camera_alt),
      ),
    );
  }
}
