import 'package:flutter/material.dart';
import 'package:flutter_essentials/features/video_streaming/domain/entity/video.dart';
import 'package:flutter_essentials/features/video_streaming/presentation/widgets/download_icon.dart';
import 'package:video_player/video_player.dart';

class VidPlayer extends StatefulWidget {
  const VidPlayer({super.key});

  @override
  State<VidPlayer> createState() => _VidPlayerState();
}

class _VidPlayerState extends State<VidPlayer> {
  VideoPlayerController? _videoController;

  static final sampleVideos = [
    Video(
      id: 'butterfly',
      title: 'Butterfly',
      url:
          'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
    ),
    Video(
      id: 'cat',
      title: 'Kitty kat',
      url:
          'https://videos.pexels.com/video-files/855029/855029-hd_1920_1080_30fps.mp4',
    ),
    Video(
      id: 'meditation',
      title: 'Meditation time',
      url:
          'https://videos.pexels.com/video-files/4057408/4057408-uhd_2732_1440_25fps.mp4',
    ),
  ];

  @override
  void initState() {
    super.initState();

    _initVideo();
  }

  void _initVideo() {
    _videoController =
        VideoPlayerController.networkUrl(Uri.parse(sampleVideos[2].url))
          ..initialize().then((_) {
            if (!mounted) return;
            setState(() {}); // rebuild when initialized
          });

    // Listen for changes to update UI
    _videoController!.addListener(() {
      if (!mounted) return;
      setState(() {});
    });
  }

  @override
  void dispose() {
    _videoController?.removeListener(() {});
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _videoController;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Center(
          child: controller == null
              ? const CircularProgressIndicator()
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Video + overlay controls
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        // Video player
                        if (controller.value.hasError)
                          Container(
                            color: Colors.black12,
                            child: SizedBox(
                              height: 250,
                              child: Center(
                                child: Text(
                                  'Error loading video:\n${controller.value.errorDescription}',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.red,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ),
                          )
                        else if (!controller.value.isInitialized)
                          const SizedBox(
                            height: 250,
                            child: Center(child: CircularProgressIndicator()),
                          )
                        else
                          AspectRatio(
                            aspectRatio: controller.value.aspectRatio,
                            child: VideoPlayer(controller),
                          ),

                        // Centered play button when paused
                        if (!controller.value.isPlaying &&
                            !controller.value.hasError &&
                            controller.value.isInitialized)
                          Container(
                            decoration: const BoxDecoration(
                              color: Colors.black45,
                              shape: BoxShape.circle,
                            ),
                            child: IconButton(
                              iconSize: 64,
                              color: Colors.white,
                              icon: const Icon(Icons.play_arrow),
                              onPressed: () {
                                controller.play();
                                setState(() {});
                              },
                            ),
                          ),
                      ],
                    ),

                    // Progress indicator
                    if (controller.value.isInitialized &&
                        !controller.value.hasError)
                      VideoProgressIndicator(
                        controller,
                        allowScrubbing: true,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        colors: VideoProgressColors(
                          playedColor: Colors.lightBlue,
                          bufferedColor: Colors.grey,
                          backgroundColor: Colors.white24,
                        ),
                      ),

                    const SizedBox(height: 8),

                    // Bottom controls row
                    if (!controller.value.hasError &&
                        controller.value.isInitialized)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            onPressed: () {
                              // Implement skip previous if needed
                            },
                            icon: const Icon(Icons.skip_previous),
                            color: Colors.white,
                          ),
                          IconButton(
                            onPressed: () {
                              controller.value.isPlaying
                                  ? controller.pause()
                                  : controller.play();
                              setState(() {});
                            },
                            icon: Icon(
                              controller.value.isPlaying
                                  ? Icons.pause
                                  : Icons.play_arrow,
                            ),
                            color: Colors.white,
                          ),
                          IconButton(
                            onPressed: () {
                              // Implement skip next if needed
                            },
                            icon: const Icon(Icons.skip_next),
                            color: Colors.white,
                          ),
                          DownloadIcon(video: sampleVideos[2]),
                        ],
                      ),

                    // Retry button if error occurs
                    if (controller.value.hasError)
                      ElevatedButton(
                        onPressed: _initVideo,
                        child: const Text('Retry'),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}
