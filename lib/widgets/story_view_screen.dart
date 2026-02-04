import 'package:flutter/material.dart';

class StoryViewScreen extends StatefulWidget {
  const StoryViewScreen({super.key});

  @override
  State<StoryViewScreen> createState() => _StoryViewScreenState();
}

class _StoryViewScreenState extends State<StoryViewScreen> with TickerProviderStateMixin {
  late AnimationController _animController;
  int _currentIndex = 0;
  final int _totalStories = 3; // Example count

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this);

    // Start the first story
    _showStory();

    _animController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _nextStory();
      }
    });
  }

  void _previousStory() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
      });
      _showStory();
    } else {
      // If on the first story, just restart it
      _showStory();
    }
  }

  void _showStory() {
    _animController.stop();
    _animController.reset();
    // Duration for each story (e.g., 5 seconds)
    _animController.duration = const Duration(seconds: 5);
    _animController.forward();
  }

  void _nextStory() {
    if (_currentIndex < _totalStories - 1) {
      setState(() {
        _currentIndex++;
      });
      _showStory();
    } else {
      // All stories finished, close screen
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Get screen width to calculate the "Tap Zones"
    final double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        // Detects the specific location of the tap
        onTapDown: (details) {
          final double tapPositionX = details.globalPosition.dx;

          if (tapPositionX < screenWidth * 0.3) {
            // 1. LEFT 30%: Move to previous story
            _previousStory();
          } else {
            // 2. REMAINING 70%: Move to next story
            _nextStory();
          }
        },
        // Optional: Long press to pause the timer
        onLongPressStart: (_) => _animController.stop(),
        onLongPressEnd: (_) => _animController.forward(),

        child: Stack(
          children: [
            // Background Image
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Container(
                width: double.infinity,
                height: double.infinity,
                key: ValueKey(_currentIndex),
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: NetworkImage("https://picsum.photos/1080/1920?random=$_currentIndex"),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),

            // Progress Bar
            Positioned(
              top: 60,
              left: 10,
              right: 10,
              child: Row(
                children: List.generate(_totalStories, (index) {
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Stack(
                        children: [
                          Container(
                            height: 3,
                            decoration: BoxDecoration(
                              color: Colors.white30,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          AnimatedBuilder(
                            animation: _animController,
                            builder: (context, child) {
                              double val = 0.0;
                              if (index < _currentIndex) {
                                val = 1.0;
                              } else if (index == _currentIndex) {
                                val = _animController.value;
                              }

                              return FractionallySizedBox(
                                widthFactor: val,
                                child: Container(
                                  height: 3,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
            _buildHeader(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Positioned(
      top: 75,
      left: 15,
      right: 10,
      child: Row(
        children: [
          const CircleAvatar(
            radius: 18,
            backgroundImage: NetworkImage("https://i.pravatar.cc/150?img=10"),
          ),
          const SizedBox(width: 10),
          const Text("Your Story", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}