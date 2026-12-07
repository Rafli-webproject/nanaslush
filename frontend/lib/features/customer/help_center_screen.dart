import 'package:flutter/material.dart';

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pusat Bantuan')),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          const Text('FAQ (Pertanyaan yang Sering Diajukan)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          ExpansionTile(
            title: const Text('Bagaimana cara memesan minuman?'),
            children: const [Padding(padding: EdgeInsets.all(16), child: Text('Pilih menu di Beranda, klik Pesan, isi jumlah dan alamat, lalu lakukan pembayaran.'))],
          ),
          ExpansionTile(
            title: const Text('Berapa lama estimasi pengiriman?'),
            children: const [Padding(padding: EdgeInsets.all(16), child: Text('Estimasi pengiriman adalah 30-45 menit tergantung jarak lokasi Anda.'))],
          ),
          ExpansionTile(
            title: const Text('Metode pembayaran apa saja yang tersedia?'),
            children: const [Padding(padding: EdgeInsets.all(16), child: Text('Kami menerima Transfer Bank (BCA) dan Bayar di Tempat (COD).'))],
          ),
          const SizedBox(height: 32),
          const Text('Butuh bantuan lain?', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Membuka WhatsApp Admin: 0812-3456-7890')));
            },
            icon: const Icon(Icons.chat),
            label: const Text('Hubungi Admin via WhatsApp'),
          )
        ],
      ),
    );
  }
}