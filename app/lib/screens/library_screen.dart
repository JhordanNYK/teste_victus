import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../core/api_constants.dart';
import 'video_details_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  bool _isLoading = true;
  List<dynamic> _playlists = [];
  final Color _corVictus = const Color(0xFFC1A33F);

  @override
  void initState() {
    super.initState();
    _carregarBiblioteca();
  }

  Future<void> _carregarBiblioteca() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final h = {"Authorization": "Bearer ${prefs.getString('jwt_token')}", "Content-Type": "application/json"};
      
      final res = await http.get(Uri.parse("${ApiConstants.baseUrl}/biblioteca"), headers: h);
      
      if (mounted) {
        setState(() {
          _playlists = jsonDecode(utf8.decode(res.bodyBytes))['playlists'] ?? [];
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Interagir via API (Favorito ou Concluído)
  Future<void> _toggleInteracao(int videoId, String tipo, bool valorAtual) async {
    final prefs = await SharedPreferences.getInstance();
    await http.post(
      Uri.parse("${ApiConstants.baseUrl}/interacao"),
      headers: {"Authorization": "Bearer ${prefs.getString('jwt_token')}", "Content-Type": "application/json"},
      body: jsonEncode({
        'video_id': videoId,
        'tipo': tipo,
        'valor': valorAtual ? 0 : 1 // Inverte o valor
      })
    );
    _carregarBiblioteca(); // Recarrega para refletir as mudanças
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F1E6),
      appBar: AppBar(
        backgroundColor: _corVictus,
        centerTitle: true,
        title: const Text("BIBLIOTECA", style: TextStyle(letterSpacing: 4, fontSize: 24, fontWeight: FontWeight.bold)),
      ),
      body: _isLoading 
        ? Center(child: CircularProgressIndicator(color: _corVictus))
        : RefreshIndicator(
            onRefresh: _carregarBiblioteca,
            color: _corVictus,
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 20),
              itemCount: _playlists.length,
              itemBuilder: (context, index) {
                final playlist = _playlists[index];
                final videos = playlist['videos'] as List<dynamic>;

                if (videos.isEmpty) return const SizedBox.shrink();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // TÍTULO DA PLAYLIST
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
                      child: Text(
                        playlist['nome'].toString().toUpperCase(),
                        style: TextStyle(color: _corVictus, fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                      ),
                    ),
                    
                    // CARROSSEL DE VÍDEOS DA PLAYLIST
                    SizedBox(
                      height: 280,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: videos.length,
                        itemBuilder: (context, vIndex) {
                          final video = videos[vIndex];
                          // Cálculo do progresso
                          double progresso = 0.0;
                          if (video['duracao_total'] != null && video['duracao_total'] > 0) {
                            progresso = (video['progresso_segundos'] ?? 0) / video['duracao_total'];
                            if (progresso > 1.0) progresso = 1.0;
                          }

                          bool isFavorito = video['favorito'] == 1 || video['favorito'] == '1';
                          bool isConcluido = video['concluido'] == 1 || video['concluido'] == '1';

                          return GestureDetector(
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (c) => VideoDetailsScreen(video: video))).then((_) => _carregarBiblioteca()),
                            child: Container(
                              width: 320,
                              margin: const EdgeInsets.only(right: 20, bottom: 10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // THUMBNAIL
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          Image.network(video['url_thumbnail'] ?? 'https://via.placeholder.com/320x180', fit: BoxFit.cover),
                                          if (isConcluido)
                                            Container(color: Colors.black54, child: const Icon(Icons.check_circle, color: Colors.greenAccent, size: 60)),
                                        ],
                                      ),
                                    ),
                                  ),
                                  
                                  // BARRA DE PROGRESSO
                                  LinearProgressIndicator(value: progresso, backgroundColor: Colors.grey[200], color: _corVictus, minHeight: 6),
                                  
                                  // INFO DO VÍDEO & BOTÕES
                                  Padding(
                                    padding: const EdgeInsets.all(15),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            video['titulo'].toString().toUpperCase(),
                                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                            maxLines: 1, overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        Row(
                                          children: [
                                            IconButton(
                                              icon: Icon(isFavorito ? Icons.favorite : Icons.favorite_border, color: _corVictus),
                                              onPressed: () => _toggleInteracao(video['id'], 'favorito', isFavorito),
                                            ),
                                            IconButton(
                                              icon: Icon(isConcluido ? Icons.check_circle : Icons.check_circle_outline, color: isConcluido ? Colors.green : Colors.grey),
                                              onPressed: () => _toggleInteracao(video['id'], 'concluido', isConcluido),
                                            ),
                                          ],
                                        )
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 15),
                  ],
                );
              },
            ),
          ),
    );
  }
}