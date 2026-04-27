import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';

class AdminScreen extends StatefulWidget {
  @override
  _AdminScreenState createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final ImagePicker _picker = ImagePicker();
  final ApiService _apiService = ApiService();
  bool _isLoading = false;

  Future<void> _pickImageAndProcess() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    
    if (image != null) {
      setState(() {
        _isLoading = true;
      });
      
      // Pass the XFile directly (dart:io is illegal on web)
      final result = await _apiService.processReport(image);
      
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      
      // 3. Success Feedback (SnackBar)
      if (result != null) {
         ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(
             content: Text('Success! Category: ${result.category}, Urgency: ${result.urgency}'),
             backgroundColor: Colors.green,
             duration: Duration(seconds: 4),
           ),
         );
      } else {
         ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(
             content: Text('Failed to process image.'),
             backgroundColor: Colors.red,
           ),
         );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        centerTitle: true,
      ),
      body: Center(
        child: _isLoading 
            ? const CircularProgressIndicator()
            : const Text('Tap the camera button to upload a report.'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _isLoading ? null : _pickImageAndProcess,
        child: const Icon(Icons.camera_alt),
        tooltip: 'Upload Image Report',
      ),
    );
  }
}
