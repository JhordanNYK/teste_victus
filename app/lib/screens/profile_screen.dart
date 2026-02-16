import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/api_constants.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nomeCtrl = TextEditingController();
  final _telefoneCtrl = TextEditingController();
  final _aniversarioCtrl = TextEditingController();
  String _fotoUrl = "";
  
  bool _isLoading = true;
  final Color _corVictus = const Color(0xFFC1A33F);

  @override
  void initState() {
    super.initState();
    _carregarPerfil();
  }

  // 1. VAI BUSCAR OS DADOS REAIS AO PHP
  Future<void> _carregarPerfil() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final res = await http.get(
        Uri.parse("${ApiConstants.baseUrl}/perfil"),
        headers: {"Authorization": "Bearer ${prefs.getString('jwt_token')}"}
      );
      
      if (res.statusCode == 200) {
        // O utf8.decode MATA O ERRO DOS SÍMBOLOS ESTRANHOS 
        final data = jsonDecode(utf8.decode(res.bodyBytes));
        if (data['status'] == 'success' && data['user'] != null) {
          setState(() {
            _nomeCtrl.text = data['user']['nome'] ?? "";
            _telefoneCtrl.text = data['user']['telefone'] ?? "";
            _aniversarioCtrl.text = data['user']['data_nascimento'] ?? "";
            _fotoUrl = data['user']['foto_url'] ?? "";
          });
        }
      }
    } catch (e) {
      print("Erro ao carregar perfil: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // 2. GUARDA OS DADOS NO PHP
  Future<void> _guardarPerfil() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      await http.put(
        Uri.parse("${ApiConstants.baseUrl}/perfil"),
        headers: {"Authorization": "Bearer ${prefs.getString('jwt_token')}", "Content-Type": "application/json"},
        body: jsonEncode({
          "nome": _nomeCtrl.text.trim(),
          "telefone": _telefoneCtrl.text.trim(),
          "data_nascimento": _aniversarioCtrl.text.trim(),
          "foto_url": _fotoUrl,
        })
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Perfil atualizado e guardado!"), backgroundColor: Colors.green));
      }
    } catch (e) {
      print("Erro ao guardar");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // 3. CAIXA PARA COLAR O LINK DA NOVA FOTO
  void _mudarFoto() {
    final fotoCtrl = TextEditingController(text: _fotoUrl);
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text("Alterar Foto de Perfil", style: TextStyle(color: _corVictus, fontWeight: FontWeight.bold)),
        content: TextField(
          controller: fotoCtrl,
          decoration: const InputDecoration(labelText: "Colar Link (URL) da Imagem", prefixIcon: Icon(Icons.link)),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text("CANCELAR", style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: _corVictus),
            onPressed: () {
              setState(() => _fotoUrl = fotoCtrl.text.trim());
              Navigator.pop(c);
            }, 
            child: const Text("ATUALIZAR", style: TextStyle(color: Colors.white))
          )
        ],
      )
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: _corVictus,
        title: const Text("PERFIL", style: TextStyle(color: Colors.white, letterSpacing: 4, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
      ),
      body: _isLoading 
        ? Center(child: CircularProgressIndicator(color: _corVictus))
        : SingleChildScrollView(
            padding: const EdgeInsets.all(35),
            child: Column(
              children: [
                // FOTOGRAFIA DE PERFIL CLICÁVEL
                GestureDetector(
                  onTap: _mudarFoto,
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        radius: 65,
                        backgroundColor: _corVictus.withOpacity(0.1),
                        backgroundImage: _fotoUrl.isNotEmpty ? NetworkImage(_fotoUrl) : null,
                        child: _fotoUrl.isEmpty ? Icon(Icons.person, size: 60, color: _corVictus.withOpacity(0.5)) : null,
                      ),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: _corVictus, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                        child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 40),
                
                // CAMPOS DE TEXTO
                TextField(
                  controller: _nomeCtrl, 
                  decoration: const InputDecoration(labelText: "Nome Completo", prefixIcon: Icon(Icons.person_outline))
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _telefoneCtrl, 
                  decoration: const InputDecoration(labelText: "Telemóvel", prefixIcon: Icon(Icons.phone_android))
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _aniversarioCtrl, 
                  decoration: const InputDecoration(labelText: "Aniversário", prefixIcon: Icon(Icons.cake_outlined))
                ),
                
                const SizedBox(height: 50),
                
                // BOTÃO DE GUARDAR
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white, 
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30), side: BorderSide(color: _corVictus, width: 2))
                    ),
                    onPressed: _guardarPerfil,
                    child: Text("GUARDAR", style: TextStyle(color: _corVictus, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 2)),
                  ),
                )
              ],
            ),
          ),
    );
  }
}