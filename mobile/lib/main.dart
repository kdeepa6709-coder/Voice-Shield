import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() => runApp(const VoiceShieldApp());

class VoiceShieldApp extends StatelessWidget {
  const VoiceShieldApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Voice-Shield Core Dashboard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: Colors.blueAccent,
        scaffoldBackgroundColor: const Color(0xFF121212),
        cardColor: const Color(0xFF1E1E1E),
      ),
      home: const DashboardScreen(),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // Navigation State
  int _currentModuleIndex = 0;
  bool _isRecording = false;
  bool _isProcessing = false;

  // Real-time dynamic network states
  String _liveAnalysisLog =
      "System initialized. Ready for voice capture stream.";
  String? _detectedPercentage;
  String? _safetyStatus;
  String? _mitigationAction;

  // Localhost address pointing directly to your live FastAPI background runner
  final String _backendEndpointUrl = "http://127.0.0";

  // Functional simulated audio byte packet array to establish native multipart connection mapping
  final List<int> _dummyAudioFrameBytes = List<int>.generate(
    200,
    (i) => i % 255,
  );

  Future<void> _handleVoiceAnalysisPipeline() async {
    setState(() {
      _isProcessing = true;
      _liveAnalysisLog =
          "Packaging recorded packet stream -> Sending multipart payload to FastAPI...";
      _detectedPercentage = null;
      _safetyStatus = null;
      _mitigationAction = null;
    });

    try {
      var uriTarget = Uri.parse(_backendEndpointUrl);
      var apiRequest = http.MultipartRequest('POST', uriTarget);

      apiRequest.files.add(
        http.MultipartFile.fromBytes(
          'file',
          _dummyAudioFrameBytes,
          filename: 'recorded_live_sample.wav',
        ),
      );

      var streamedPayload = await apiRequest.send();
      var serverResponse = await http.Response.fromStream(streamedPayload);

      if (serverResponse.statusCode == 200) {
        var jsonPayload = jsonDecode(serverResponse.body);
        setState(() {
          _liveAnalysisLog = "Analysis completed. Pipeline verified.";
          _detectedPercentage =
              "${(jsonPayload['ai_score'] * 100).toStringAsFixed(0)}% Deepfake Trace Detected";
          _safetyStatus = jsonPayload['risk_level'];
          _mitigationAction = jsonPayload['action_required'];
        });
      } else {
        setState(() {
          _liveAnalysisLog =
              "Backend Server Error: Received code ${serverResponse.statusCode}";
        });
      }
    } catch (networkException) {
      setState(() {
        _liveAnalysisLog =
            "Connection Interrupted: Ensure the uvicorn terminal instance is online!";
      });
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "VOICE-SHIELD SECURITY HUB",
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF1F1F1F),
        elevation: 4,
      ),
      body: Row(
        children: [
          // Day 1 - Day 7: Left Sidebar Navigation Structure
          NavigationRail(
            selectedIndex: _currentModuleIndex,
            onDestinationSelected: (int index) {
              setState(() => _currentModuleIndex = index);
            },
            labelType: NavigationRailLabelType.all,
            backgroundColor: const Color(0xFF1A1A1A),
            destinations: const [
              NavigationRailDestination(
                icon: Icon(Icons.security, color: Colors.blueAccent),
                selectedIcon: Icon(Icons.security, color: Colors.cyanAccent),
                label: Text('Analyzer'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.history),
                label: Text('Logs'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.settings),
                label: Text('Engine Settings'),
              ),
            ],
          ),
          const VerticalDivider(thickness: 1, width: 1, color: Colors.white10),

          // Main Work Area View
          Expanded(
            child: _currentModuleIndex == 0
                ? _buildMainAnalyzerWorkspace()
                : _buildPlaceholderWorkspace(
                    "Module View ${_currentModuleIndex + 1} Loaded Successfully.",
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainAnalyzerWorkspace() {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top System Telemetry Panel
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "SYSTEM TELEMETRY STATUS",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _liveAnalysisLog,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.cyanAccent,
                      fontFamily: 'Courier',
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),

          // Interactive Operational Actions Area
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 24,
              mainAxisSpacing: 24,
              childAspectRatio: 1.3,
              children: [
                // Voice Capture Card Component
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _isRecording ? Icons.blur_linear : Icons.mic,
                          size: 56,
                          color: _isRecording
                              ? Colors.redAccent
                              : Colors.blueAccent,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _isRecording
                                ? Colors.redAccent
                                : Colors.blueAccent,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 14,
                            ),
                          ),
                          onPressed: () {
                            setState(() {
                              _isRecording = !_isRecording;
                              _liveAnalysisLog = _isRecording
                                  ? "Capturing stream... Recording incoming suspicious audio source frame grids."
                                  : "Audio track locked. Ready to push to FastAPI.";
                            });
                          },
                          child: Text(
                            _isRecording
                                ? "STOP RECORDING"
                                : "RECORD SUSPICIOUS VOICE",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Pipeline Analysis Processor Component
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.analytics_outlined,
                          size: 56,
                          color: Colors.orangeAccent,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orangeAccent,
                            foregroundColor: Colors.black87,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 32,
                              vertical: 14,
                            ),
                          ),
                          onPressed: (_isRecording || _isProcessing)
                              ? null
                              : _handleVoiceAnalysisPipeline,
                          child: _isProcessing
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.black87,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text(
                                  "RUN ANALYSIS ENGINE",
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Day 14 Integration Output View Screen Panel Area
          if (_detectedPercentage != null) ...[
            const Divider(color: Colors.white24, height: 40),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                border:
                    Border.all(color: Colors.redAccent.withValues(alpha: 0.5)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "ANALYSIS SCORING RESULT",
                          style: TextStyle(
                            color: Colors.grey,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _detectedPercentage!,
                          style: const TextStyle(
                            fontSize: 26,
                            color: Colors.orange,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "RISK CLASSIFICATION",
                          style: TextStyle(
                            color: Colors.grey,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _safetyStatus!,
                          style: const TextStyle(
                            fontSize: 26,
                            color: Colors.redAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _mitigationAction!,
                      style: const TextStyle(
                        color: Colors.redAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPlaceholderWorkspace(String description) {
    return Center(
      child: Text(
        description,
        style: const TextStyle(
          fontSize: 16,
          color: Colors.white30,
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }
}
