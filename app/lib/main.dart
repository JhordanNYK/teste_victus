import 'package:flutter/material.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const MeuAppTeste());
}

class MeuAppTeste extends StatelessWidget {
  const MeuAppTeste({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Plataforma de Vídeos',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const LoginScreen(), 
    );
  }
}