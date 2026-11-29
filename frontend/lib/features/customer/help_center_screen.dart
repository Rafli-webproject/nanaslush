import 'package:flutter/material.dart';

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pusat Bantuan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: const Padding(
                padding: EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Pertanyaan yang Sering Diajukan (FAQ)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    SizedBox(height: 16),
                    Text('1. Bagaimana cara memesan minuman?', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text('Pilih menu di Beranda, klik "Pesan", isi jumlah, alamat (jika diantar), lalu konfirmasi pesanan.', style: TextStyle(color: Colors.grey)),
                    SizedBox(height: 12),
                    Text('2. Metode pembayaran apa saja yang tersedia?', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text('Kami menerima Transfer Bank (BCA) dan Bayar di Tempat (COD).', style: TextStyle(color: Colors.grey)),
                    SizedBox(height: 12),
                    Text('3. Berapa lama proses pengiriman?', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text('Pesanan akan diproses maksimal 15-30 menit setelah pembayaran diverifikasi oleh Admin.', style: TextStyle(color: Colors.grey)),
                    SizedBox(height: 12),
                    Text('4. Bagaimana cara menggunakan Voucher?', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text('Masukkan kode voucher pada halaman Checkout sebelum Anda menekan tombol Konfirmasi Pesanan.', style: TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            const Text('Masih ada kendala? Hubungi Admin', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () {
                // Di aplikasi nyata, ini bisa menggunakan url_launcher untuk membuka WhatsApp
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Menghubungi Admin via WhatsApp: 0812-3456-7890'), backgroundColor: Colors.green)
                );
              },
              icon: const Icon(Icons.chat),
              label: const Text('Hubungi Admin (WhatsApp)'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade50,
                foregroundColor: Colors.green.shade800,
                minimumSize: const Size(double.infinity, 50),
              ),
            )
          ],
        ),
      ),
    );
  }
}