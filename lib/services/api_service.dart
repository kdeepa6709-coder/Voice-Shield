import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiService {
  // Line 32: Direct static loopback network target address configuration
  static const String baseUrl = "http://127.0.0.1:8000";

  /// Connects with the backend FastAPI endpoint to deliver byte streams
  static Future<Map<String, dynamic>> sendAudioForAnalysis(
    List<int> audioByteFrameList,
  ) async {
    final endpointUriTarget = Uri.parse("$baseUrl/analyze-audio");

    // Package parameters as a multipart configuration payload matching server rules
    var multipartUploadRequest = http.MultipartRequest(
      'POST',
      endpointUriTarget,
    );

    multipartUploadRequest.files.add(
      http.MultipartFile.fromBytes(
        'file',
        audioByteFrameList,
        filename: 'recorded_live_sample.wav',
      ),
    );

    // Dispatch stream payload requests over network ports
    var streamedResponsePayload = await multipartUploadRequest.send();
    var finalizedResponsePayload = await http.Response.fromStream(
      streamedResponsePayload,
    );

    if (finalizedResponsePayload.statusCode == 200) {
      // Decode raw text block structures directly into readable Map components
      return jsonDecode(finalizedResponsePayload.body);
    } else {
      throw Exception(
        "Network Server Error response track failed with code: ${finalizedResponsePayload.statusCode}",
      );
    }
  }
}
