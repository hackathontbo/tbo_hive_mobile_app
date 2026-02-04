import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

class Video360Player extends StatefulWidget {
  const Video360Player({super.key});

  @override
  State<Video360Player> createState() => _Video360PlayerState();
}

class _Video360PlayerState extends State<Video360Player> {
  late final WebViewController controller;

  @override
  void initState() {
    super.initState();

    // 1. FIX: Switch to landscapeLeft (Primary Landscape)
    // This usually aligns the gyroscope correctly for VR (Camera on Left)
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
    ]);

    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    // Initialize WebView
    late final PlatformWebViewControllerCreationParams params;
    if (WebViewPlatform.instance is WebKitWebViewPlatform) {
      params = WebKitWebViewControllerCreationParams(
        allowsInlineMediaPlayback: true,
        mediaTypesRequiringUserAction: const <PlaybackMediaTypes>{},
      );
    } else {
      params = const PlatformWebViewControllerCreationParams();
    }

    final WebViewController controller =
    WebViewController.fromPlatformCreationParams(params);

    if (controller.platform is AndroidWebViewController) {
      AndroidWebViewController.enableDebugging(true);
      (controller.platform as AndroidWebViewController)
          .setMediaPlaybackRequiresUserGesture(false);
    }

    controller
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (String url) {
            // 2. INJECT JS: Force the browser to recognize Landscape Mode
            controller.runJavaScript('''
              // Force resize event to recalculate center
              window.dispatchEvent(new Event('resize'));
              
              // Force high-res rendering
              var canvas = document.querySelector('canvas');
              if(canvas) {
                 var dpr = window.devicePixelRatio || 1;
                 canvas.width = window.innerWidth * dpr;
                 canvas.height = window.innerHeight * dpr;
              }

              // Autoplay
              var videos = document.getElementsByTagName("video");
              for(var i=0; i<videos.length; i++){
                videos[i].muted = false;
                videos[i].play();
              }
              var playBtn = document.querySelector('.vjs-big-play-button');
              if(playBtn) playBtn.click();
            ''');
          },
        ),
      )
      ..loadRequest(Uri.parse('https://zvibe.s3.ap-south-1.amazonaws.com/360/stereo_player_tb.html?w=1.0.3'));

    this.controller = controller;
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );
    super.dispose();
  }

  // Helper to force rotation via JS if sensors are still stubborn
  void _fixRotation() {
    // Rotates the camera view by 90 degrees inside the web player
    // This is a common patch for A-Frame/Three.js players
    controller.runJavaScript('''
      var cam = document.querySelector('[camera]') || document.querySelector('a-camera');
      if(cam) {
        var currentRot = cam.getAttribute('rotation');
        // Add 90 degrees to Z or X axis depending on the specific misalignment
        // This is a generic "nudge" that often fixes locked sensors
        cam.object3D.rotation.z += 1.57; // ~90 degrees in radians
      }
    ''');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Fullscreen WebView
          Positioned.fill(
            child: WebViewWidget(controller: controller),
          ),

          // Back Button (Top Left)
          Positioned(
            top: 20,
            left: 20,
            child: Material(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                onTap: () => Navigator.of(context).pop(),
                borderRadius: BorderRadius.circular(20),
                child: const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Icon(Icons.arrow_back, color: Colors.white, size: 24),
                ),
              ),
            ),
          ),

          // 3. NEW: Manual Rotation Fix Button (Top Right)
          // Use this if the automatic fix doesn't work for your specific phone sensor
          Positioned(
            top: 20,
            right: 20,
            child: Material(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                onTap: _fixRotation,
                borderRadius: BorderRadius.circular(20),
                child: const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      Icon(Icons.screen_rotation, color: Colors.white, size: 24),
                      SizedBox(width: 8),
                      Text("Fix Rotate", style: TextStyle(color: Colors.white)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}