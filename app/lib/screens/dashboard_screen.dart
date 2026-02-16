import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:convert';
import '../core/api_constants.dart';
import 'profile_screen.dart';
import 'login_screen.dart';
import 'video_details_screen.dart';
import 'library_screen.dart'; // Importação do novo ecrã da Biblioteca

class DashboardScreen extends StatefulWidget {
  final String nomeUsuario;
  const DashboardScreen({super.key, required this.nomeUsuario});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _isLoading = true;
  List<dynamic> _favoritos = [];
  List<dynamic> _eventos = [];
  final Color _corVictus = const Color(0xFFC1A33F);
  
  // Controllers para os modais
  final _tituloCtrl = TextEditingController();
  final _linkCtrl = TextEditingController();
  final _videoUrlCtrl = TextEditingController();

  @override
  void initState() { 
    super.initState(); 
    _carregarDados(); 
  }

  Future<void> _carregarDados() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final h = {"Authorization": "Bearer ${prefs.getString('jwt_token')}", "Content-Type": "application/json"};
      final resEv = await http.get(Uri.parse("${ApiConstants.baseUrl}/dashboard"), headers: h);
      final resFav = await http.get(Uri.parse("${ApiConstants.baseUrl}/biblioteca?filtro=favoritos"), headers: h);
      
      if (mounted) {
        setState(() {
          _eventos = jsonDecode(utf8.decode(resEv.bodyBytes))['eventos'] ?? [];
          _favoritos = jsonDecode(utf8.decode(resFav.bodyBytes))['favoritos'] ?? [];
          _isLoading = false;
        });
      }
    } catch (e) { 
      if (mounted) setState(() => _isLoading = false); 
    }
  }

  // --- FUNÇÃO: LOGOUT ---
  void _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (c) => const LoginScreen()));
  }

  // --- FUNÇÃO: EDITAR EVENTO (LINK MEETING) ---
  void _abrirModalEdicao(dynamic ev) {
    _tituloCtrl.text = ev['titulo'] ?? "";
    _linkCtrl.text = ev['link_meeting'] ?? "";
    showModalBottomSheet(context: context, isScrollControlled: true, builder: (c) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(c).viewInsets.bottom, left: 30, right: 30, top: 30),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text("EDITAR EVENTO", style: TextStyle(color: _corVictus, fontWeight: FontWeight.bold, fontSize: 22)),
        TextField(controller: _tituloCtrl, decoration: const InputDecoration(labelText: "Título")),
        TextField(controller: _linkCtrl, decoration: const InputDecoration(labelText: "Link Meeting")),
        const SizedBox(height: 20),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: _corVictus, minimumSize: const Size(double.infinity, 55)),
          onPressed: () async {
            final prefs = await SharedPreferences.getInstance();
            await http.put(Uri.parse("${ApiConstants.baseUrl}/dashboard"), 
              headers: {"Authorization": "Bearer ${prefs.getString('jwt_token')}", "Content-Type": "application/json"},
              body: jsonEncode({'id': ev['id'], 'titulo': _tituloCtrl.text, 'link_meeting': _linkCtrl.text, 'descricao': ev['descricao'], 'data_hora': ev['data_iso']}));
            if (mounted) Navigator.pop(context); 
            _carregarDados();
          }, child: const Text("GUARDAR", style: TextStyle(color: Colors.white, fontSize: 18))),
        const SizedBox(height: 30),
      ]),
    ));
  }

  // --- FUNÇÃO: ENVIAR VÍDEO ---
  void _abrirModalUpload() {
    _tituloCtrl.clear(); _videoUrlCtrl.clear();
    showModalBottomSheet(context: context, isScrollControlled: true, builder: (c) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(c).viewInsets.bottom, left: 30, right: 30, top: 30),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text("ENVIAR VÍDEO", style: TextStyle(color: _corVictus, fontWeight: FontWeight.bold, fontSize: 22)),
        TextField(controller: _tituloCtrl, decoration: const InputDecoration(labelText: "Título")),
        TextField(controller: _videoUrlCtrl, decoration: const InputDecoration(labelText: "Link .mp4")),
        const SizedBox(height: 20),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: _corVictus, minimumSize: const Size(double.infinity, 55)),
          onPressed: () async {
            final prefs = await SharedPreferences.getInstance();
            await http.post(Uri.parse("${ApiConstants.baseUrl}/video"), 
              headers: {"Authorization": "Bearer ${prefs.getString('jwt_token')}", "Content-Type": "application/json"},
              body: jsonEncode({'titulo': _tituloCtrl.text, 'url_video': _videoUrlCtrl.text}));
            if (mounted) Navigator.pop(context); 
            _carregarDados();
          }, child: const Text("ENVIAR", style: TextStyle(color: Colors.white, fontSize: 18))),
        const SizedBox(height: 30),
      ]),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F1E6),
      appBar: AppBar(
        backgroundColor: _corVictus, 
        centerTitle: true, 
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.logout, color: Colors.white), onPressed: _logout),
        title: const Text("VICTUS", style: TextStyle(letterSpacing: 8, fontSize: 28, color: Colors.white)),
        actions: [
          // BOTÃO DA BIBLIOTECA
          IconButton(
            icon: const Icon(Icons.video_library, size: 28, color: Colors.white),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const LibraryScreen())).then((_) => _carregarDados()),
          ),
          // BOTÃO DO PERFIL
          IconButton(
            icon: const Icon(Icons.person_outline, size: 32, color: Colors.white), 
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const ProfileScreen()))
          ),
        ],
      ),
      body: _isLoading 
        ? Center(child: CircularProgressIndicator(color: _corVictus)) 
        : RefreshIndicator(
            onRefresh: _carregarDados,
            color: _corVictus,
            child: ListView(
              padding: const EdgeInsets.all(25),
              children: [
                Text("EVENTOS", style: TextStyle(color: _corVictus, fontSize: 26, fontWeight: FontWeight.bold)),
                const SizedBox(height: 15),
                ..._eventos.map((ev) => _buildEventCard(ev)),
                
                const SizedBox(height: 45),
                
                Text("VÍDEOS FAVORITOS", style: TextStyle(color: _corVictus, fontSize: 26, fontWeight: FontWeight.bold)),
                const SizedBox(height: 15),
                _buildCarousel(),
              ],
            ),
          ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: _corVictus, 
        onPressed: _abrirModalUpload,
        child: const Icon(Icons.video_call, color: Colors.white, size: 30),
      ),
    );
  }

  Widget _buildCarousel() {
    if (_favoritos.isEmpty) return const Padding(padding: EdgeInsets.all(20), child: Text("Ainda sem favoritos.", style: TextStyle(fontSize: 18)));
    return SizedBox(
      height: 220, 
      child: ListView.builder(
        scrollDirection: Axis.horizontal, 
        itemCount: _favoritos.length, 
        itemBuilder: (context, i) => Container(
          width: 300, 
          margin: const EdgeInsets.only(right: 20), 
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
          child: Column(children: [
            Expanded(child: ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(12)), child: Image.network(_favoritos[i]['url_thumbnail'] ?? 'https://via.placeholder.com/300', fit: BoxFit.cover, width: 300, errorBuilder: (c,e,s) => const Icon(Icons.video_library, size: 50)))),
            Padding(padding: const EdgeInsets.all(15), child: Text(_favoritos[i]['titulo'].toUpperCase(), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis)),
          ])
        )
      )
    );
  }

  Widget _buildEventCard(dynamic ev) {
    bool temLink = ev['link_meeting'] != null && ev['link_meeting'].toString().isNotEmpty;
    return Card(
      elevation: 4, 
      margin: const EdgeInsets.only(bottom: 20), 
      child: ListTile(
        contentPadding: const EdgeInsets.all(15),
        onTap: () async { 
          if (temLink) {
            final uri = Uri.parse(ev['link_meeting']);
            if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
          } 
        },
        leading: Icon(Icons.videocam, color: temLink ? Colors.green : _corVictus, size: 40),
        title: Text(ev['titulo'].toUpperCase(), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        subtitle: Text("ÀS ${ev['hora']}${temLink ? ' • ENTRAR NA REUNIÃO' : ''}", style: TextStyle(color: temLink ? Colors.green : _corVictus, fontSize: 17, fontWeight: FontWeight.w600)),
        trailing: IconButton(icon: const Icon(Icons.edit_outlined, size: 30), onPressed: () => _abrirModalEdicao(ev)),
      )
    );
  }
}