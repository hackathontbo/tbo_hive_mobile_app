import 'package:flutter/material.dart';
import 'package:panorama_viewer/panorama_viewer.dart';

class Tour360 extends StatefulWidget {
  const Tour360({super.key});

  @override
  State<Tour360> createState() => _Tour360State();
}

class _Tour360State extends State<Tour360> with SingleTickerProviderStateMixin {
  String currentRoom = 'entrance_main';
  bool isTransitioning = false;
  late AnimationController _transitionController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _transitionController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _transitionController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _transitionController.dispose();
    super.dispose();
  }

  // --- DATA ---
  final Map<String, Position> positions = {
    'entrance_main': Position(
      name: 'Entrance Hall',
      imagePath: 'assets/entrance_360.jpg',
      connections: [
        Connection(type: ConnectionType.walk, label: 'Living Room', targetPosition: 'living_room', direction: HotspotDirection.forward),
        Connection(type: ConnectionType.door, label: 'Bathroom', targetPosition: 'bathroom', direction: HotspotDirection.left),
        Connection(type: ConnectionType.door, label: 'Kitchen', targetPosition: 'kitchen', direction: HotspotDirection.right),
      ],
    ),
    'bathroom': Position(
      name: 'Bathroom',
      imagePath: 'assets/bathroom_360.jpg',
      connections: [
        Connection(type: ConnectionType.door, label: 'Exit to Hall', targetPosition: 'entrance_main', direction: HotspotDirection.backward),
      ],
    ),
    'kitchen': Position(
      name: 'Kitchen',
      imagePath: 'assets/kitchen_360.jpg',
      connections: [
        Connection(type: ConnectionType.door, label: 'Exit to Hall', targetPosition: 'entrance_main', direction: HotspotDirection.backward),
        Connection(type: ConnectionType.walk, label: 'Dining Room', targetPosition: 'dining_room', direction: HotspotDirection.forward),
      ],
    ),
    'living_room': Position(
      name: 'Living Room',
      imagePath: 'assets/living_room_360.jpg',
      connections: [
        Connection(type: ConnectionType.walk, label: 'Back to Hall', targetPosition: 'entrance_main', direction: HotspotDirection.backward),
      ],
    ),
    'dining_room': Position(
      name: 'Dining Room',
      imagePath: 'assets/dining_room_360.jpg',
      connections: [
        Connection(type: ConnectionType.walk, label: 'Back to Kitchen', targetPosition: 'kitchen', direction: HotspotDirection.backward),
      ],
    ),
  };

  void navigateToPosition(String positionId) async {
    if (isTransitioning || !mounted) return;
    if (!positions.containsKey(positionId)) return;

    setState(() => isTransitioning = true);

    try {
      await _transitionController.forward(); // Fade out
      if (!mounted) return;

      setState(() => currentRoom = positionId);
      await Future.delayed(const Duration(milliseconds: 150)); // Load time

      if (!mounted) return;
      await _transitionController.reverse(); // Fade in
    } finally {
      if (mounted) setState(() => isTransitioning = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final position = positions[currentRoom];

    if (position == null) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: ElevatedButton(
            onPressed: () => setState(() => currentRoom = 'entrance_main'),
            child: const Text('Reset to Entrance'),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black, // Cinema Mode Background
      appBar: AppBar(
        title: Text(position.name),
        backgroundColor: Colors.black87,
        foregroundColor: Colors.white,
      ),
      body: Center(
        // --- THE WINDOW CONTAINER ---
        child: Container(
          height: 400, // Reduced height increases pixel density (Sharpness!)
          width: double.infinity,
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.black,
            border: Border.all(color: Colors.white24, width: 1),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(color: Colors.white.withOpacity(0.1), blurRadius: 20, spreadRadius: 0),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(15),
            // LayoutBuilder gives us the size of the *Window*, not the Screen
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  children: [
                    // 1. THE VIEWER
                    PanoramaViewer(
                      key: ValueKey(currentRoom),
                      child: Image(
                        image: ResizeImage(
                          AssetImage(position.imagePath),
                          width: 4096, // Force High Res
                          policy: ResizeImagePolicy.fit,
                        ),
                        filterQuality: FilterQuality.high,
                        fit: BoxFit.cover,
                      ),
                    ),

                    // 2. FADE OVERLAY
                    AnimatedBuilder(
                      animation: _fadeAnimation,
                      builder: (context, child) {
                        if (_fadeAnimation.value == 0) return const SizedBox.shrink();
                        return Container(color: Colors.black.withOpacity(_fadeAnimation.value));
                      },
                    ),

                    // 3. HOTSPOTS (Relative to Window Size)
                    if (!isTransitioning)
                      ...position.connections.map((connection) =>
                          _buildHotspot(connection, constraints)
                      ),

                    // 4. ROOM LABEL
                    if (!isTransitioning)
                      Positioned(
                        bottom: 20,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.white30),
                            ),
                            child: Text(
                              position.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  // Updated to use BoxConstraints instead of MediaQuery
  Widget _buildHotspot(Connection connection, BoxConstraints constraints) {
    Offset position;
    final w = constraints.maxWidth;
    final h = constraints.maxHeight;

    // Relative positioning inside the 400px window
    switch (connection.direction) {
      case HotspotDirection.forward:
        position = Offset(w * 0.5, h * 0.65);
        break;
      case HotspotDirection.backward:
        position = Offset(w * 0.5, h * 0.35);
        break;
      case HotspotDirection.left:
        position = Offset(w * 0.2, h * 0.5);
        break;
      case HotspotDirection.right:
        position = Offset(w * 0.8, h * 0.5);
        break;
      case HotspotDirection.custom:
        position = Offset(w * 0.5, h * 0.5);
        break;
    }

    return Positioned(
      left: position.dx - 40, // Center the 80px wide button
      top: position.dy - 40,
      child: GestureDetector(
        onTap: () => navigateToPosition(connection.targetPosition),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: connection.type == ConnectionType.walk
                      ? [Colors.blue.withOpacity(0.7), Colors.blue.withOpacity(0.3)]
                      : [Colors.orange.withOpacity(0.7), Colors.orange.withOpacity(0.3)],
                ),
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(color: Colors.black45, blurRadius: 8, spreadRadius: 1)
                ],
              ),
              child: Icon(
                _getIconForDirection(connection.direction, connection.type),
                color: Colors.white,
                size: 30,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                connection.label,
                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getIconForDirection(HotspotDirection direction, ConnectionType type) {
    if (type == ConnectionType.door) return Icons.meeting_room;
    switch (direction) {
      case HotspotDirection.forward: return Icons.arrow_upward;
      case HotspotDirection.backward: return Icons.arrow_downward;
      case HotspotDirection.left: return Icons.arrow_back;
      case HotspotDirection.right: return Icons.arrow_forward;
      default: return Icons.circle;
    }
  }
}

// --- MODELS ---
class Position {
  final String name;
  final String imagePath;
  final List<Connection> connections;
  Position({required this.name, required this.imagePath, required this.connections});
}

class Connection {
  final ConnectionType type;
  final String label;
  final String targetPosition;
  final HotspotDirection direction;
  Connection({required this.type, required this.label, required this.targetPosition, required this.direction});
}

enum ConnectionType { walk, door }
enum HotspotDirection { forward, backward, left, right, custom }