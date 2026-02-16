import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../core/api_constants.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nomeCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  
  bool _isLoading = false;
  String _errorMessage = "";
  final Color _corVictus = const Color(0xFFC1A33F);

  Future<void> _registarConta() async {
    if (_nomeCtrl.text.isEmpty || _emailCtrl.text.isEmpty || _passCtrl.text.isEmpty) {
      setState(() => _errorMessage = "Preenche todos os campos!");
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = "";
    });

    try {
      final res = await http.post(
        Uri.parse("${ApiConstants.baseUrl}/register"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "nome": _nomeCtrl.text.trim(),
          "email": _emailCtrl.text.trim(),
          "password": _passCtrl.text.trim()
        }),
      );

      final data = jsonDecode(res.body);

      if (res.statusCode == 200 && data['status'] == 'success') {
        // Registo com sucesso! Volta para o ecrã de Login com uma mensagem
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Conta criada com sucesso! Podes entrar agora."), backgroundColor: Colors.green),
          );
          Navigator.pop(context); // Fecha o ecrã de registo
        }
      } else {
        setState(() => _errorMessage = data['message'] ?? "Erro ao criar conta.");
      }
    } catch (e) {
      setState(() => _errorMessage = "Erro de ligação ao servidor.");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _corVictus,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("CRIAR CONTA", style: TextStyle(fontSize: 32, letterSpacing: 4, color: Colors.white, fontWeight: FontWeight.bold)),
              const SizedBox(height: 40),
              
              Container(
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                child: Column(
                  children: [
                    TextField(
                      controller: _nomeCtrl,
                      decoration: const InputDecoration(labelText: "Nome Completo", prefixIcon: Icon(Icons.person_outline)),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _emailCtrl,
                      decoration: const InputDecoration(labelText: "E-mail", prefixIcon: Icon(Icons.email_outlined)),
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _passCtrl,
                      decoration: const InputDecoration(labelText: "Palavra-passe", prefixIcon: Icon(Icons.lock_outline)),
                      obscureText: true,
                    ),
                    
                    if (_errorMessage.isNotEmpty) ...[
                      const SizedBox(height: 15),
                      Text(_errorMessage, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                    ],
                    
                    const SizedBox(height: 30),
                    
                    SizedBox(
                      width: double.infinity, height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: _corVictus, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4))),
                        onPressed: _isLoading ? null : _registarConta,
                        child: _isLoading 
                            ? const CircularProgressIndicator(color: Colors.white) 
                            : const Text("REGISTAR", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      ),
                    ),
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