import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class EventDetailScreen extends StatelessWidget {
  final dynamic evento;
  const EventDetailScreen({super.key, required this.evento});

  final Color _corVictus = const Color(0xFFC1A33F);
  final Color _corFundoClaro = const Color(0xFFF4F1E6);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _corFundoClaro,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: _corVictus),
        title: Text("DETALHES", style: TextStyle(color: _corVictus, letterSpacing: 4, fontWeight: FontWeight.w300)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(evento['titulo'].toString().toUpperCase(), 
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w300, color: _corVictus, letterSpacing: 2)),
            const SizedBox(height: 20),
            Divider(color: _corVictus, thickness: 1),
            const SizedBox(height: 20),
            _buildInfoRow(Icons.calendar_today_outlined, "DATA", "${evento['data_formatada']} às ${evento['hora']}"),
            const SizedBox(height: 20),
            _buildInfoRow(Icons.description_outlined, "DESCRIÇÃO", evento['descricao'] ?? "Sem descrição disponível."),
            const SizedBox(height: 40),
            if (evento['link_meeting'] != null)
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _corVictus,
                    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                  ),
                  onPressed: () => launchUrl(Uri.parse(evento['link_meeting'])),
                  child: const Text("ACEDER À REUNIÃO", style: TextStyle(color: Colors.white, letterSpacing: 2)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: _corVictus),
            const SizedBox(width: 10),
            Text(label, style: TextStyle(color: _corVictus, fontWeight: FontWeight.bold, letterSpacing: 1.5, fontSize: 12)),
          ],
        ),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(fontSize: 16, color: Colors.black87, height: 1.5)),
      ],
    );
  }
}