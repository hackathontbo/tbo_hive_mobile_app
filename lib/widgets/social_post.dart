import 'package:flutter/material.dart';
import 'package:tbo_app/widgets/tour_360.dart';
import 'package:tbo_app/widgets/video_360_player.dart';
import 'package:tbo_app/widgets/live_stream_player.dart'; // Import the new player
import '../widgets/share_bottom_sheet.dart';
import 'comment_sheet.dart';

class SocialPost extends StatelessWidget {
  final int index;
  const SocialPost({super.key, required this.index});

  // --- Sheet Triggers ---
  void _showShareSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => const ShareBottomSheet(),
    );
  }

  void _showCommentsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const CommentsSheet(),
    );
  }

  // --- Navigation Methods ---

  // 1. Open HLS Live Stream (Index 0)
  void _openLiveStream(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const LiveStreamPlayer(
          streamUrl: "http://172.104.206.199/hls/live/index.m3u8",
        ),
      ),
    );
  }

  // 2. Open 360 Tour (Index 3)
  void _open360Tour(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const Tour360()),
    );
  }

  // 3. Open 360 Video (Index 4 - Existing S3 Video)
  void _open360Video(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const Video360Player()),
    );
  }

  @override
  Widget build(BuildContext context) {
    // --- POST TYPE CONFIGURATION ---

    final bool isLivePost = index == 0;      // 1. LIVE STREAM
    final bool isSponsored = index == 2;
    final bool isTour360 = index == 3;       // 2. VIRTUAL TOUR
    final bool isVideo360 = index == 4;      // 3. 360 VIDEO (Previous)

    return Container(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          ListTile(
            leading: CircleAvatar(
              backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=${index + 20}'),
            ),
            title: Row(
              children: [
                Text(
                    isLivePost
                        ? "Sudeep's Live" // Custom Title for Live
                        : (isSponsored
                        ? "Marriott Hotels"
                        : (isTour360 ? "Luxury Estate" : "Traveler ${index + 1}")),
                    style: const TextStyle(fontWeight: FontWeight.bold)
                ),
                if (isSponsored)
                  Container(
                    margin: const EdgeInsets.only(left: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(4)),
                    child: const Text("Sponsored",
                        style: TextStyle(fontSize: 10, color: Colors.grey)),
                  )
              ],
            ),
            subtitle: Text(
                isLivePost
                    ? "Streaming Now"
                    : (isSponsored ? "Nearest to you" : "2 hours ago")
            ),
            trailing: PopupMenuButton<String>(
              icon: const Icon(Icons.more_horiz),
              onSelected: (String value) {},
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'hide', child: Text("Hide post")),
                const PopupMenuItem(value: 'report', child: Text("Report")),
              ],
            ),
          ),

          // Post Content (Clickable)
          GestureDetector(
            onTap: () {
              if (isLivePost) _openLiveStream(context); // Opens HLS Player
              if (isTour360) _open360Tour(context);     // Opens Tour
              if (isVideo360) _open360Video(context);   // Opens S3 360 Video
            },
            child: Stack(
              alignment: Alignment.center,
              children: [
                // 1. Thumbnail Image
                Container(
                  height: 350,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: NetworkImage(
                          isTour360
                              ? 'https://picsum.photos/500/500?random=360'
                              : 'https://picsum.photos/500/500?random=$index'
                      ),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),

                // 2. OVERLAYS

                // A. LIVE POST (Index 0)
                if (isLivePost) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 15)
                        ]
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.play_arrow, color: Colors.white, size: 30),
                        SizedBox(width: 8),
                        Text("WATCH LIVE",
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                          color: Colors.redAccent,
                          borderRadius: BorderRadius.circular(4)),
                      child: const Text("LIVE", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],

                // B. 360 Video (Index 4)
                if (isVideo360)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.purple.withOpacity(0.8), // Different color for distinction
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.threesixty, color: Colors.white, size: 28),
                        SizedBox(width: 8),
                        Text("360° Video",
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)
                        ),
                      ],
                    ),
                  ),

                // C. Virtual Tour (Index 3)
                if (isTour360)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.blueAccent.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.map, color: Colors.white, size: 28),
                        SizedBox(width: 8),
                        Text("Virtual Tour",
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // Action Buttons
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                const Icon(Icons.favorite_border, size: 28),
                const SizedBox(width: 16),
                GestureDetector(
                  onTap: () => _showCommentsSheet(context),
                  child: const Icon(Icons.chat_bubble_outline, size: 26),
                ),
                const SizedBox(width: 16),
                GestureDetector(
                  onTap: () => _showShareSheet(context),
                  child: const Icon(Icons.send_outlined, size: 26),
                ),
                const Spacer(),
                const Icon(Icons.bookmark_border, size: 28),
              ],
            ),
          ),

          // Caption
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isLivePost)
                  const Text("🔴 Happening Now: I'm live! Tap to watch.", style: TextStyle(fontWeight: FontWeight.bold))
                else if (isVideo360)
                  const Text("Experience the concert in 360 degrees! 🎸")
                else if (isTour360)
                    const Text("Explore this amazing apartment.")
                  else
                    const Text("Liked by user_1 and 4,302 others", style: TextStyle(fontWeight: FontWeight.w500)),

                const SizedBox(height: 4),
                GestureDetector(
                  onTap: () => _showCommentsSheet(context),
                  child: const Text("View all 128 comments", style: TextStyle(color: Colors.grey)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}