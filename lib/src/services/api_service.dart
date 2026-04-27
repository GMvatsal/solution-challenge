import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import '../models/need_model.dart';

class ApiService {
  // Changed for Web/Chrome testing! (10.0.2.2 only works for Android Emulator)
  static const String baseUrl = 'http://127.0.0.1:8000';

  Future<NeedModel?> processReport(XFile imageFile) async {
    final uri = Uri.parse('$baseUrl/process-report');
    
    try {
      var request = http.MultipartRequest('POST', uri);
      
      // Use bytes instead of File path for web compatibility
      final bytes = await imageFile.readAsBytes();
      request.files.add(
        http.MultipartFile.fromBytes('file', bytes, filename: imageFile.name)
      );
      
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonMap = json.decode(response.body);
        return NeedModel.fromJson(jsonMap);
      } else {
        print('Error processing report: HTTP ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Exception during processReport API call: $e');
      return null;
    }
  }
}

