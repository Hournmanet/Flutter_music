import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'dart:math' as math;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
        brightness: Brightness.light,
      ),
      home: const VideoPlayerPage(),
    );
  }
}

class VideoPlayerPage extends StatefulWidget {
  const VideoPlayerPage({super.key});

  @override
  State<VideoPlayerPage> createState() => _VideoPlayerPageState();
}

class _VideoPlayerPageState extends State<VideoPlayerPage> {
  late YoutubePlayerController _controller;
  double _volume = 50; 
  final TextEditingController _textController = TextEditingController();
  bool _isPlayerReady = false;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController(
      initialVideoId: "dQw4w9WgXcQ",
      flags: const YoutubePlayerFlags(
        autoPlay: true,
        mute: false,
        isLive: false,
        disableDragSeek: false,
        loop: false,
      ),
    )..addListener(_onControllerUpdate);
  }

  void _onControllerUpdate() {
    if (mounted && _controller.value.isReady && !_isPlayerReady) {
      setState(() {
        _isPlayerReady = true;
      });
      _syncVolume();
    }
  }


  void _syncVolume() {
    if (_isPlayerReady) {
      if (_volume > 0) {
        _controller.unMute(); 

        
        double intensity = math.pow(_volume / 100, 3) * 100;
        
        _controller.setVolume(intensity.toInt()); 
      } else {
        _controller.mute();
      }
    }
  }

  void _playVideo() {
    if (_isPlayerReady) _controller.play();
  }

  void _pauseVideo() {
    if (_isPlayerReady) _controller.pause();
  }

  void _setVolume(double value) {
    setState(() {
      _volume = value;
    });
    _syncVolume();
  }

  void _changeVideo(String url) {
    final videoId = YoutubePlayer.convertUrlToId(url);
    if (videoId != null) {
      setState(() {
        _isPlayerReady = false; 
      });
      _controller.load(videoId);
      _textController.clear();
      FocusScope.of(context).unfocus();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid YouTube URL")),
      );
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerUpdate);
    _controller.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // UI remains exactly as you had it
    return Scaffold(
      appBar: AppBar(
        title: const Text("Music Player"),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: YoutubePlayer(
                  controller: _controller,
                  showVideoProgressIndicator: true,
                  progressIndicatorColor: Colors.blueAccent,
                  onReady: () {
                    setState(() => _isPlayerReady = true);
                    _syncVolume(); 
                  },
                ),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _textController,
                decoration: InputDecoration(
                  labelText: "Paste YouTube Link",
                  hintText: "https://youtube.com/watch?v=...",
                  prefixIcon: const Icon(Icons.link),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.play_circle_fill),
                    onPressed: () => _changeVideo(_textController.text),
                  ),
                ),
                onSubmitted: _changeVideo,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: _playVideo,
                    icon: const Icon(Icons.play_arrow),
                    label: const Text("Play"),
                  ),
                  ElevatedButton.icon(
                    onPressed: _pauseVideo,
                    icon: const Icon(Icons.pause),
                    label: const Text("Pause"),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    const Text("App Sound Control", 
                      style: TextStyle(fontWeight: FontWeight.bold)),
                    Row(
                      children: [
                        Icon(_volume == 0 ? Icons.volume_off : Icons.volume_up),
                        const SizedBox(width: 8),
                        Text("${_volume.toInt()}%"),
                        Expanded(
                          child: Slider(
                            value: _volume,
                            min: 0,
                            max: 100,
                            divisions: 100, 
                            label: "${_volume.toInt()}%",
                            onChanged: _setVolume, 
                          ),
                        ),
                      ],
                    ),
                    const Text(
                      "Note: Also check your phone's physical volume buttons!",
                      style: TextStyle(fontSize: 10, color: Colors.grey),
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}