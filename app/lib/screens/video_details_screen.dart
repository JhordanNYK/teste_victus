import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:async'; // Necessário para o Timer mágico
import '../core/api_constants.dart';

class VideoDetailsScreen extends StatefulWidget {
  final dynamic video;
  const VideoDetailsScreen({super.key, required this.video});

  @override
  State<VideoDetailsScreen> createState() => _VideoDetailsScreenState();
}

class _VideoDetailsScreenState extends State<VideoDetailsScreen> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;
  Timer? _progressTimer;
  final Color _corVictus = const Color(0xFFC1A33F);

  @override
  void initState() {
    super.initState();
    _inicializarPlayer();
  }

  Future<void> _inicializarPlayer() async {
    // 1. Carrega o vídeo a partir do Link da Base de Dados
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.video['url_video']))
      ..initialize().then((_) {
        setState(() {
          _isInitialized = true;
        });

        // 2. MAGIA DA REGRA DE OURO: Retomar de onde parou!
        int segundosSalvos = widget.video['progresso_segundos'] ?? 0;
        if (segundosSalvos > 0) {
          _controller.seekTo(Duration(seconds: segundosSalvos));
        }

        _controller.play();
        _iniciarSincronizacaoDeProgresso();
      });
  }

  // 3. O "Espião" que guarda o progresso a cada 5 segundos na BD
  void _iniciarSincronizacaoDeProgresso() {
    _progressTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (_controller.value.isPlaying) {
        _enviarProgressoParaAPI(_controller.value.position.inSeconds);
      }
    });
  }

  Future<void> _enviarProgressoParaAPI(int segundos) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await http.post(
        Uri.parse("${ApiConstants.baseUrl}/interacao"),
        headers: {"Authorization": "Bearer ${prefs.getString('jwt_token')}", "Content-Type": "application/json"},
        body: jsonEncode({
          'video_id': widget.video['id'] ?? widget.video['video_id'], 
          'tipo': 'progresso_segundos', // O nosso PHP já sabe lidar com isto!
          'valor': segundos
        })
      );
      print("Progresso salvo na BD: $segundos segundos"); // Apenas para veres na consola a funcionar
    } catch (e) {
      print("Erro ao salvar progresso invisível.");
    }
  }

  @override
  void dispose() {
    _progressTimer?.cancel(); // Mata o timer ao sair do ecrã
    _controller.dispose();    // Limpa a memória do vídeo
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Fundo escuro imersivo para o Player
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          widget.video['titulo'].toString().toUpperCase(), 
          // 👇 AQUI ESTAVA O ERRO! Removi a palavra "const" antes do TextStyle 👇
          style: TextStyle(color: _corVictus, fontWeight: FontWeight.bold, letterSpacing: 2)
        ),
      ),
      body: Center(
        child: _isInitialized
            ? AspectRatio(
                aspectRatio: _controller.value.aspectRatio,
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    VideoPlayer(_controller),
                    _ControlesVideo(controller: _controller, corDestaque: _corVictus),
                    VideoProgressIndicator(
                      _controller, 
                      allowScrubbing: true,
                      colors: VideoProgressColors(playedColor: _corVictus, bufferedColor: Colors.white24, backgroundColor: Colors.grey),
                    ),
                  ],
                ),
              )
            : CircularProgressIndicator(color: _corVictus),
      ),
    );
  }
}

// Widget extra para desenhar o botão Play/Pause por cima do vídeo
class _ControlesVideo extends StatelessWidget {
  final VideoPlayerController controller;
  final Color corDestaque;

  const _ControlesVideo({required this.controller, required this.corDestaque});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        controller.value.isPlaying ? controller.pause() : controller.play();
      },
      child: Container(
        color: Colors.transparent, // Fica invisível mas deteta o clique
        child: Center(
          child: ValueListenableBuilder(
            valueListenable: controller,
            builder: (context, VideoPlayerValue value, child) {
              if (!value.isPlaying && value.isInitialized) {
                return Container(
                  padding: const EdgeInsets.all(15),
                  decoration: const BoxDecoration(color: Colors.black45, shape: BoxShape.circle),
                  child: Icon(Icons.play_arrow, color: corDestaque, size: 60),
                );
              }
              return const SizedBox.shrink(); // Se estiver a tocar, esconde o botão
            },
          ),
        ),
      ),
    );
  }
}