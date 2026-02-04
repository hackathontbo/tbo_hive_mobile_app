import 'package:flutter/material.dart';
import 'package:apivideo_live_stream/apivideo_live_stream.dart'; // Correct Package
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/services.dart'; // For device orientation

class StoryCreatorScreen extends StatefulWidget {
  const StoryCreatorScreen({super.key});

  @override
  State<StoryCreatorScreen> createState() => _StoryCreatorScreenState();
}

class _StoryCreatorScreenState extends State<StoryCreatorScreen> with WidgetsBindingObserver {
  // 1. Use the correct Controller class for v1.2.0
  late final ApiVideoLiveStreamController _controller;

  // RTMP Config
  final String _rtmpUrl = "rtmp://172.104.206.199/incoming";
  final String _streamKey = "live";

  bool _isStreaming = false;
  String _activeMode = "IMAGE";
  bool _hasPermissions = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initController();
  }

  Future<void> _initController() async {
    // Check Permissions
    await [Permission.camera, Permission.microphone].request();
    var cameraStatus = await Permission.camera.status;
    var micStatus = await Permission.microphone.status;

    if (cameraStatus.isGranted && micStatus.isGranted) {

      // Initialize Controller with default settings (720p, 30fps)
      _controller = ApiVideoLiveStreamController(
        initialAudioConfig: AudioConfig(),
        initialVideoConfig: VideoConfig.withDefaultBitrate(
            resolution: Resolution.RESOLUTION_720,
            fps: 30
        ),
      );

      // Initialize the controller (Required in v1.2.0)
      await _controller.initialize();

      if (mounted) {
        setState(() => _hasPermissions = true);
      }
    }
  }

  // Handle Lifecycle changes (Background/Foreground)
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_hasPermissions) return;
    if (state == AppLifecycleState.inactive) {
      _controller.stopPreview();
    } else if (state == AppLifecycleState.resumed) {
      _controller.startPreview();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_hasPermissions) {
      _controller.stop();
    }
    super.dispose();
  }

  // --- ACTIONS ---

  Future<void> _onShutterPressed() async {
    if (_activeMode == "LIVE") {
      if (_isStreaming) {
        await _controller.stopStreaming();
        setState(() => _isStreaming = false);
        _showSnack("Stream Stopped");
      } else {
        try {
          await _controller.startStreaming(
            streamKey: _streamKey,
            url: _rtmpUrl,
          );
          setState(() => _isStreaming = true);
          _showSnack("🔴 LIVE STREAM STARTED");
        } catch (e) {
          _showSnack("Error starting stream: $e");
          print(e);
        }
      }
    } else {
      _showSnack("Switch to LIVE mode to stream.");
    }
  }

  Future<void> _toggleCamera() async {
    if (_hasPermissions) {
      await _controller.switchCamera();
    }
  }

  void _showSnack(String msg) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  // --- UI BUILD ---

  @override
  Widget build(BuildContext context) {
    if (!_hasPermissions) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: Text("Permissions Denied", style: TextStyle(color: Colors.white))),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. PREVIEW WIDGET (Handles texture automatically)
          Positioned.fill(
            child: ApiVideoCameraPreview(
              controller: _controller,
            ),
          ),

          // 2. LIVE BADGE
          if (_isStreaming)
            Positioned(
              top: 50, left: 0, right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(4)),
                  child: const Text("LIVE", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ),

          // 3. CONTROLS
          _buildTopControls(),
          _buildBottomControls(),
        ],
      ),
    );
  }

  Widget _buildTopControls() {
    return Positioned(
      top: 50, left: 20, right: 20,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white, size: 30),
            onPressed: () => Navigator.pop(context),
          ),
          IconButton(
            icon: const Icon(Icons.flip_camera_ios, color: Colors.white),
            onPressed: _toggleCamera,
          ),
        ],
      ),
    );
  }

  Widget _buildBottomControls() {
    return Positioned(
      bottom: 40, left: 0, right: 0,
      child: Column(
        children: [
          GestureDetector(
            onTap: _onShutterPressed,
            child: Container(
              height: 80, width: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 4),
              ),
              child: Container(
                margin: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: _isStreaming ? Colors.red : Colors.white,
                  shape: _isStreaming ? BoxShape.rectangle : BoxShape.circle,
                  borderRadius: _isStreaming ? BorderRadius.circular(10) : null,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          _modeSelector(),
        ],
      ),
    );
  }

  Widget _modeSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: ["LIVE", "IMAGE", "VIDEO"].map((mode) {
        bool isSelected = _activeMode == mode;
        return GestureDetector(
          onTap: () {
            if (_isStreaming) return;
            setState(() => _activeMode = mode);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Text(
              mode,
              style: TextStyle(
                color: isSelected ? Colors.yellowAccent : Colors.white54,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}