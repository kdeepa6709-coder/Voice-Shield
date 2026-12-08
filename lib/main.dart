import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const VoiceShieldApp());
}

class VoiceShieldApp extends StatelessWidget {
  const VoiceShieldApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Voice-Shield Verification',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: Colors.blueGrey,
        scaffoldBackgroundColor: const Color(0xFF121212),
      ),
      home: const VerificationScreen(),
    );
  }
}

class VerificationScreen extends StatefulWidget {
  const VerificationScreen({super.key});

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  bool _isLoading = false;
  String _statusMessage = "Ready to upload voice sample.";
  Map<String, dynamic>? _riskResult;
  Map<String, dynamic>? _fullResponse;

  // The function that connects everything to your FastAPI server
  Future<void> uploadAndVerifyVoice() async {
    setState(() {
      _isLoading = true;
      _statusMessage = "Processing pipeline active...";
      _riskResult = null;
      _fullResponse = null;
    });

    // 1. Point this exactly to the audio file we preprocessed in Day 9/10
    String targetAudioPath =
        "C:/Users/naray/Documents/Voice-Shield/backend/temp_uploads/audio.mp3";

    // 2. Local loopback address to talk to the FastAPI backend running on port 8000
    var url = Uri.parse("http://127.0.0");

    try {
      var request = http.MultipartRequest("POST", url);

      // Attach the audio payload file block matching your FastAPI parameter
      request.files.add(
        await http.MultipartFile.fromPath('file', targetAudioPath),
      );

      // Pass the placeholder multi-signal vectors required by your Day 13/14 risk engine
      request.fields['speaker_match_score'] = '0.85';
      request.fields['contextual_anomaly_score'] = '0.10';

      setState(() {
        _statusMessage = "Transmitting audio matrix to API server...";
      });

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        var jsonResponse = jsonDecode(response.body);

        if (jsonResponse['status'] == 'error') {
          setState(() {
            _isLoading = false;
            _statusMessage = "Backend Error: ${jsonResponse['message']}";
          });
          return;
        }

        setState(() {
          _isLoading = false;
          _statusMessage = "Verification analysis complete!";
          _fullResponse = jsonResponse;
          _riskResult = jsonResponse['risk_analysis'];
        });
      } else {
        setState(() {
          _isLoading = false;
          _statusMessage =
              "Server communication failure: HTTP ${response.statusCode}";
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _statusMessage = "Connection failed! Check if your FastAPI server terminal is active.";
      });
    }
  }

  Color _getRiskColor(String? action) {
    if (action == 'BLOCK') return Colors.redAccent;
    if (action == 'MFA_CHALLENGE') return Colors.orangeAccent;
    return Colors.greenAccent;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("🛡️ Voice-Shield Control Terminal"),
        backgroundColor: const Color(0xFF1F1F1F),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Pipeline Tracking Message
              Text(
                _statusMessage,
                style: const TextStyle(fontSize: 16, color: Colors.white70),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 25),

              if (_isLoading) ...[
                const CircularProgressIndicator(),
                const SizedBox(height: 20),
              ],

              // Multi-Signal Risk Engine Decision Display UI Dashboard
              if (_riskResult != null) ...[
                Card(
                  color: const Color(0xFF1E1E1E),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Text(
                          "RISK ENGINE ANALYSIS",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Divider(color: Colors.white24, height: 20),

                        Text(
                          "Risk Score: ${_riskResult!['risk_score']}",
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),

                        Text(
                          "Threat: ${_riskResult!['risk_level']}",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: _getRiskColor(
                              _riskResult!['recommended_action'],
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),

                        Text(
                          "System Policy Action: ${_riskResult!['recommended_action']}",
                          style: const TextStyle(
                            fontSize: 15,
                            color: Colors.white60,
                            fontStyle: FontStyle.italic,
                          ),
                        ),

                        if (_fullResponse != null) ...[
                          const Divider(color: Colors.white12, height: 25),
                          Text(
                            "Model Fake Prob: ${_fullResponse!['deepfake_probability']}",
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.white54,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 35),

              // Action Execution Button
              ElevatedButton.icon(
                onPressed: _isLoading ? null : uploadAndVerifyVoice,
                icon: const Icon(Icons.security, size: 22),
                label: const Text(
                  "Upload and Run Risk Verification",
                  style: TextStyle(fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueGrey[700],
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
