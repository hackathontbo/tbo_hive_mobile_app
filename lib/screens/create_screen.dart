import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

// Ensure you have added these to pubspec.yaml:
// camera: ^0.11.0
// permission_handler: ^11.0.0 (Optional but recommended for real apps)

class CreateScreen extends StatefulWidget {
  const CreateScreen({super.key});

  @override
  State<CreateScreen> createState() => _CreateScreenState();
}

class _CreateScreenState extends State<CreateScreen> with WidgetsBindingObserver {
  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  bool _isCameraInitialized = false;
  bool _isRecording = false;

  // Modes: PHOTO, VIDEO, LIVE, 360
  final List<String> _modes = ["LIVE", "PHOTO", "VIDEO", "360"];
  int _selectedModeIndex = 1; // Default to PHOTO

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) return;

      // Select the back camera initially
      _onNewCameraSelected(_cameras.firstWhere(
            (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => _cameras.first,
      ));
    } catch (e) {
      debugPrint("Camera error: $e");
    }
  }

  void _onNewCameraSelected(CameraDescription cameraDescription) async {
    if (_controller != null) {
      await _controller!.dispose();
    }

    final CameraController cameraController = CameraController(
      cameraDescription,
      ResolutionPreset.high,
      enableAudio: true,
    );

    _controller = cameraController;

    // If the controller is updated then update the UI.
    cameraController.addListener(() {
      if (mounted) setState(() {});
      if (cameraController.value.hasError) {
        debugPrint('Camera error ${cameraController.value.errorDescription}');
      }
    });

    try {
      await cameraController.initialize();
      if (mounted) {
        setState(() {
          _isCameraInitialized = true;
        });
      }
    } catch (e) {
      debugPrint("Camera Init Error: $e");
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  // --- ACTIONS ---

  void _onShutterPressed() async {
    String mode = _modes[_selectedModeIndex];

    if (mode == "PHOTO") {
      final file = await _controller!.takePicture();
      _showSnackBar("Photo Captured: ${file.path}");
    }
    else if (mode == "VIDEO") {
      if (_isRecording) {
        final file = await _controller!.stopVideoRecording();
        setState(() => _isRecording = false);
        _showSnackBar("Video Recorded: ${file.path}");
      } else {
        await _controller!.startVideoRecording();
        setState(() => _isRecording = true);
      }
    }
    else if (mode == "LIVE") {
      // Logic to start RTMP stream would go here
      _showSnackBar("Starting Live Stream... 🔴");
    }
    else if (mode == "360") {
      // Usually opens file picker for 360 content
      _showSnackBar("Opening Gallery for 360° Video Upload...");
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void _flipCamera() {
    if (_cameras.length < 2) return;
    final lensDirection = _controller!.description.lensDirection;
    CameraDescription newDescription;
    if (lensDirection == CameraLensDirection.front) {
      newDescription = _cameras.firstWhere((c) => c.lensDirection == CameraLensDirection.back);
    } else {
      newDescription = _cameras.firstWhere((c) => c.lensDirection == CameraLensDirection.front);
    }
    _onNewCameraSelected(newDescription);
  }

  @override
  Widget build(BuildContext context) {
    // Show black screen if permission not granted or initializing
    if (!_isCameraInitialized || _controller == null) {
      return const Scaffold(backgroundColor: Colors.black, body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Camera Preview
          CameraPreview(_controller!),

          // 2. Recording Indicator (for Video/Live)
          if (_isRecording || _modes[_selectedModeIndex] == "LIVE")
            Positioned(
              top: 60,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(4)),
                  child: Text(
                      _isRecording ? "00:15" : "LIVE",
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)
                  ),
                ),
              ),
            ),

          // 3. Top Controls
          Positioned(
            top: 50,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white, size: 30),
                  onPressed: () => Navigator.pop(context),
                ),
                // Only show flash/settings if NOT uploading 360
                if (_modes[_selectedModeIndex] != "360")
                  IconButton(
                    icon: const Icon(Icons.flash_off, color: Colors.white),
                    onPressed: () {},
                  ),
              ],
            ),
          ),

          // 4. Bottom Control Area
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.only(bottom: 30, top: 20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.transparent, Colors.black87],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Column(
                children: [
                  // --- Mode Carousel ---
                  SizedBox(
                    height: 40,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _modes.length,
                      shrinkWrap: true, // Centers the list
                      itemBuilder: (context, index) {
                        final isSelected = _selectedModeIndex == index;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedModeIndex = index),
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 15),
                            alignment: Alignment.center,
                            child: Text(
                              _modes[index],
                              style: TextStyle(
                                color: isSelected ? Colors.yellowAccent : Colors.white54,
                                fontWeight: FontWeight.bold,
                                fontSize: isSelected ? 16 : 14,
                                shadows: isSelected ? [const Shadow(color: Colors.black, blurRadius: 4)] : null,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 20),

                  // --- Controls Row (Gallery, Shutter, Flip) ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Gallery / Upload Button
                      _buildGalleryButton(),

                      // Shutter Button
                      GestureDetector(
                        onTap: _onShutterPressed,
                        child: _buildShutterButton(),
                      ),

                      // Flip Camera
                      IconButton(
                        onPressed: _flipCamera,
                        icon: const Icon(Icons.flip_camera_ios, color: Colors.white, size: 30),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGalleryButton() {
    return Container(
      height: 40,
      width: 40,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white, width: 2),
        borderRadius: BorderRadius.circular(8),
        image: const DecorationImage(
          image: NetworkImage("https://picsum.photos/100"), // Last photo thumbnail
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _buildShutterButton() {
    String mode = _modes[_selectedModeIndex];
    Color btnColor = Colors.white;
    IconData? icon;

    if (mode == "VIDEO") btnColor = Colors.red;
    if (mode == "LIVE") { btnColor = Colors.redAccent; icon = Icons.sensors; }
    if (mode == "360") { btnColor = Colors.purpleAccent; icon = Icons.upload_file; }
    if (_isRecording) icon = Icons.stop;

    return Container(
      height: 80,
      width: 80,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 5),
      ),
      child: Center(
        child: Container(
          height: 60,
          width: 60,
          decoration: BoxDecoration(
            color: btnColor,
            shape: BoxShape.circle,
          ),
          child: icon != null
              ? Icon(icon, color: Colors.white, size: 30)
              : null,
        ),
      ),
    );
  }
}