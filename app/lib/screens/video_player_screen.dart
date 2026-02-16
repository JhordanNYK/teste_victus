import 'dart:async';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../core/api_constants.dart';

class VideoPlayerScreen extends StatefulWidget {
  final int videoId;
  final String url;
  final int startAt; 

  const VideoPlayerScreen({super.key, required this.videoId, required this.url, required this.startAt});

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late VideoPlayerController _controller;
  Timer? _syncTimer;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.url))
      ..initialize().then((_) {
        if (widget.startAt > 0) {
          _controller.seekTo(Duration(seconds: widget.startAt));
        }
        _controller.play();
        setState(() {});
      });

    _syncTimer = Timer.periodic(const Duration(seconds: 5), (timer) => _sincronizarProgressoBD());
  }

  Future<void> _sincronizarProgressoBD() async {
    if (!_controller.value.isPlaying) return; 
    
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwt_token') ?? '';

    await http.post(
      Uri.parse("${ApiConstants.baseUrl}/interacao/progresso"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token" // JWT Injetado para salvar o tempo!
      },
      body: jsonEncode({
        'user_id': 1, 
        'video_id': widget.videoId, 
        'progresso': _controller.value.position.inSeconds
      }),
    );
  }

  @override
  void dispose() {
    _syncTimer?.cancel(); 
    _sincronizarProgressoBD(); 
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: const Text("A reproduzir"), backgroundColor: Colors.transparent, elevation: 0),
      body: Center(
        child: _controller.value.isInitialized
            ? AspectRatio(aspectRatio: _controller.value.aspectRatio, child: VideoPlayer(_controller))
            : const CircularProgressIndicator(color: Colors.blueAccent),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blueAccent,
        onPressed: () => setState(() => _controller.value.isPlaying ? _controller.pause() : _controller.play()),
        child: Icon(_controller.value.isPlaying ? Icons.pause : Icons.play_arrow, color: Colors.white),
      ),
    );
  }
}