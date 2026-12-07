import 'package:flutter/material.dart';

class AboutAppScreen extends StatelessWidget {
  const AboutAppScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tentang Aplikasi')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.local_drink, size: 100, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 16),
              const Text('Nana Slush', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const Text('Versi 2.0.0', style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 24),
              const Text(
                'Aplikasi Nana Slush adalah sistem pemesanan minuman digital yang dirancang untuk mempermudah pelanggan dalam memesan minuman segar dan mengelola pesanan secara real-time.',
                textAlign: TextAlign.center,
                style: TextStyle(height: 1.5),
              ),
              const SizedBox(height: 32),
              const Text('© 2026 Muhammad Rafli - SMK Taruna Bhakti', style: TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }
}