import 'dart:math';
import 'package:flutter/material.dart';

class MotivationPage extends StatefulWidget {
  const MotivationPage({super.key});

  @override
  State<MotivationPage> createState() => _MotivationPageState();
}

class _MotivationPageState extends State<MotivationPage> {
  final List<String> quotes = [
    "Mulai hari ini, lakukan hal kecil yang mendekatkanmu ke tujuan.",
    "Kemajuan kecil setiap hari lebih baik daripada tidak sama sekali.",
    "Catat keberhasilanmu, sekecil apa pun itu.",
    "Refleksi adalah kunci untuk berkembang.",
    "Beri dirimu waktu untuk tumbuh — sabar dan konsisten.",
  ];

  late String current;

  @override
  void initState() {
    super.initState();
    current = quotes[Random().nextInt(quotes.length)];
  }

  void refreshQuote() {
    setState(() {
      current = quotes[Random().nextInt(quotes.length)];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.lightbulb_outline,
              size: 56,
              color: Colors.teal.shade400,
            ),
            const SizedBox(height: 12),
            Text(
              '"$current"',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 14),
            ElevatedButton.icon(
              onPressed: refreshQuote,
              icon: const Icon(Icons.refresh),
              label: const Text('Kutipan Baru'),
            ),
          ],
        ),
      ),
    );
  }
}
