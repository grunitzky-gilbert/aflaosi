import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

class WebAudioPlayer extends StatefulWidget {
  final String fileUrl;
  const WebAudioPlayer({super.key, required this.fileUrl});

  @override
  State<WebAudioPlayer> createState() => _WebAudioPlayerState();
}

class _WebAudioPlayerState extends State<WebAudioPlayer>
    with SingleTickerProviderStateMixin {
   final AudioPlayer _audioPlayer= AudioPlayer();
  late final AnimationController _controller;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

     // Ensures async code runs after build
  WidgetsBinding.instance.addPostFrameCallback((_) {
    _initAudio();
  });
  }

  Future<void> _initAudio() async {
    try {
      await _audioPlayer.setUrl(widget.fileUrl);
      _audioPlayer.playerStateStream.listen((state) {
        final playing = state.playing;
        if (playing != _isPlaying) {
          setState(() => _isPlaying = playing);
          if (playing) {
            _controller.repeat(reverse: true);
          } else {
            _controller.stop();
          }
        }
      });
    } catch (e) {
      debugPrint("Error loading audio: $e");
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          icon: Icon(
            _isPlaying ? Icons.pause_circle : Icons.play_circle,
            color: Colors.deepPurple,
            size: 32,
          ),
          onPressed: () async {

            if (_isPlaying) {
               _audioPlayer.pause();
            } else {
               _audioPlayer.play();
            }
          },
        ),
        Expanded(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (_, __) {
              final value = _isPlaying ? _controller.value : 0.3;
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(20, (i) {
                  final height = (value * 50) * ((i % 5) + 1) / 5;
                  return Container(
                    width: 3,
                    height: height,
                    margin: const EdgeInsets.symmetric(horizontal: 1),
                    color: Colors.deepPurple,
                  );
                }),
              );
            },
          ),
        ),
      ],
    );
  }
}
