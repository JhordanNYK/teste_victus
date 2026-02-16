import 'package:flutter/material.dart';

class RecoveryScreen extends StatefulWidget {
  const RecoveryScreen({super.key});
  @override
  State<RecoveryScreen> createState() => _RecoveryScreenState();
}

class _RecoveryScreenState extends State<RecoveryScreen> {
  final Color _corVictus = const Color(0xFFC1A33F);
  final Color _corFundoClaro = const Color(0xFFF4F1E6);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _corFundoClaro,
      appBar: AppBar(
        backgroundColor: Colors.transparent, elevation: 0,
        iconTheme: IconThemeData(color: _corVictus),
        title: Text("RECUPERAR CONTA", style: TextStyle(color: _corVictus, letterSpacing: 2, fontWeight: FontWeight.w300)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Introduza o seu e-mail para receber as instruções de recuperação.", textAlign: TextAlign.center, style: TextStyle(color: _corVictus)),
            const SizedBox(height: 30),
            TextField(
              decoration: InputDecoration(
                labelText: "E-mail", labelStyle: TextStyle(color: _corVictus),
                focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: _corVictus)),
              ),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity, height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: _corVictus, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero)),
                onPressed: () { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("E-mail enviado!"))); }, 
                child: const Text("ENVIAR INSTRUÇÕES", style: TextStyle(color: Colors.white, letterSpacing: 1)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}