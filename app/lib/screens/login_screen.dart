import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/api_constants.dart';
import 'dashboard_screen.dart';
import 'register_screen.dart'; 

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController(text: "teste@victus.com");
  final _passCtrl = TextEditingController(text: "123456");
  
  bool _isLoading = false;
  String _errorMessage = "";
  final Color _corVictus = const Color(0xFFC1A33F);

  Future<void> _fazerLogin() async {
    setState(() {
      _isLoading = true;
      _errorMessage = "";
    });

    try {
      final res = await http.post(
        Uri.parse("${ApiConstants.baseUrl}/login"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": _emailCtrl.text.trim(),
          "password": _passCtrl.text.trim()
        }),
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['status'] == 'success') {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('jwt_token', data['token']);
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (c) => DashboardScreen(nomeUsuario: data['user']['nome'])),
            );
          }
        } else {
          setState(() => _errorMessage = data['message'] ?? "Erro no login.");
        }
      } else {
        setState(() => _errorMessage = "Erro do servidor: ${res.statusCode}");
      }
    } catch (e) {
      setState(() => _errorMessage = "Erro de ligação. Verifica se a API está a correr.");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // 👇 NOVA FUNÇÃO: MODAL DE RECUPERAR SENHA 👇
  void _recuperarSenha() {
    final emailRecuperacaoCtrl = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text("Recuperar Palavra-passe", style: TextStyle(color: _corVictus, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Insira o seu e-mail associado à conta. Enviaremos as instruções de recuperação."),
            const SizedBox(height: 20),
            TextField(
              controller: emailRecuperacaoCtrl,
              decoration: const InputDecoration(labelText: "E-mail", prefixIcon: Icon(Icons.email_outlined)),
              keyboardType: TextInputType.emailAddress,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), // Fecha o modal
            child: const Text("CANCELAR", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: _corVictus),
            onPressed: () {
              if (emailRecuperacaoCtrl.text.isNotEmpty) {
                Navigator.pop(context); // Fecha o modal
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Se o e-mail existir, receberá as instruções em breve!"), 
                    backgroundColor: Colors.green
                  ),
                );
              }
            },
            child: const Text("ENVIAR", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _corVictus, 
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("VICTUS", style: TextStyle(fontSize: 40, letterSpacing: 8, color: Colors.white, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              const Text("CLÍNICA", style: TextStyle(fontSize: 16, letterSpacing: 5, color: Colors.white)),
              const SizedBox(height: 50),
              
              Container(
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                child: Column(
                  children: [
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
                        onPressed: _isLoading ? null : _fazerLogin,
                        child: _isLoading 
                            ? const CircularProgressIndicator(color: Colors.white) 
                            : const Text("ENTRAR", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              
              // 👇 BOTÃO ATUALIZADO PARA CHAMAR A FUNÇÃO 👇
              TextButton(
                onPressed: _recuperarSenha, 
                child: const Text("Esqueceu a senha?", style: TextStyle(color: Colors.white))
              ),
              
              TextButton(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (c) => const RegisterScreen()));
                }, 
                child: const Text("Ainda não tem conta? Registe-se", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16))
              ),
            ],
          ),
        ),
      ),
    );
  }
}