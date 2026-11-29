import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tentang Aplikasi')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: const Padding(
              padding: EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.local_drink, size: 80, color: Colors.blue),
                  SizedBox(height: 16),
                  Text('Nana Slush', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  Text('Versi 1.0.0', style: TextStyle(color: Colors.grey)),
                  SizedBox(height: 24),
                  Text(
                    'Nana Slush adalah aplikasi digital yang dirancang khusus untuk membantu operasional UMKM minuman. Aplikasi ini memungkinkan pelanggan untuk memesan minuman favorit mereka dengan mudah, serta membantu pengelola (Admin) dalam mengelola produk, memantau pesanan, dan melihat statistik pendapatan secara real-time.',
                    textAlign: TextAlign.center,
                    style: TextStyle(height: 1.5),
                  ),
                  SizedBox(height: 24),
                  Text('© 2026 Nana Slush UMKM. All Rights Reserved.', style: TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}