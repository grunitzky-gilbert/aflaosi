import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:audio_waveforms/audio_waveforms.dart';

class AudioMessagePlayer extends StatefulWidget {
  final String url;

  const AudioMessagePlayer({super.key, required this.url});

  @override
  State<AudioMessagePlayer> createState() => _AudioMessagePlayerState();
}

class _AudioMessagePlayerState extends State<AudioMessagePlayer> {
  PlayerController? _playerController;
  bool isPlaying = false;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _initWaveform();
  }

  Future<void> _initWaveform() async {
    try {
      // Download remote file to local temp
      final response = await http.get(Uri.parse(widget.url));
      final dir = await getTemporaryDirectory();
      final file = File("${dir.path}/temp_audio.mp3");
      await file.writeAsBytes(response.bodyBytes);

      // Setup waveform controller
      _playerController = PlayerController();
      await _playerController!.preparePlayer(
        path: file.path,
        shouldExtractWaveform: true,
        noOfSamples: 100,
      );
      _playerController!.setFinishMode(finishMode: FinishMode.pause);

      setState(() => isLoading = false);
    } catch (e) {
      debugPrint("Error preparing waveform: $e");
    }
  }

  void _togglePlayPause() async {
    if (isPlaying) {
      await _playerController?.pausePlayer();
    } else {
      await _playerController?.startPlayer();
    }
    setState(() => isPlaying = !isPlaying);
  }

  void _stop() async {
    await _playerController?.stopPlayer();
    setState(() => isPlaying = false);
  }

  @override
  void dispose() {
    _playerController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading || _playerController == null) {
      return const CircularProgressIndicator();
    }

    return Row(
      children: [
        IconButton(
          icon: Icon(
            isPlaying ? Icons.pause_circle : Icons.play_circle,
            color: Colors.deepPurple,
            size: 36,
          ),
          onPressed: _togglePlayPause,
        ),
        IconButton(
          icon: const Icon(Icons.stop_circle, color: Colors.red, size: 36),
          onPressed: _stop,
        ),
        Expanded(
          child: AudioFileWaveforms(
            size: Size(MediaQuery.of(context).size.width * 0.5, 50),
            playerController: _playerController!,
            enableSeekGesture: true,
            playerWaveStyle: const PlayerWaveStyle(
                fixedWaveColor: Colors.deepPurple,
                liveWaveColor: Colors.purpleAccent,
                seekLineColor: Colors.black,
                waveCap: StrokeCap.round,
                scaleFactor: 80,
                spacing: 6,
            ),
          ),
        ),
      ],
    );
  }
}
