import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Untuk fitur copy clipboard
import '../../services/api_service.dart';
import 'checkout_screen.dart';
import 'product_detail_screen.dart';

class RecommendationScreen extends StatefulWidget {
  const RecommendationScreen({super.key});

  @override
  State<RecommendationScreen> createState() => _RecommendationScreenState();
}

class _RecommendationScreenState extends State<RecommendationScreen> {
  final ApiService _apiService = ApiService();
  bool _isLoading = true;
  List<dynamic> _recommendations = [];
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchRecommendations();
  }

  Future<void> _fetchRecommendations() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    
    try {
      final response = await _apiService.getProducts();
      List<dynamic> allProducts = response.data['data'];
      
      // Fitur Rekomendasi Real-time: Mengacak produk dari database
      allProducts.shuffle();
      
      // Ambil maksimal 4 produk untuk direkomendasikan
      setState(() {
        _recommendations = allProducts.take(4).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Gagal mengambil data rekomendasi';
        _isLoading = false;
      });
    }
  }

  String _formatPrice(dynamic price) {
    final double parsedPrice = double.tryParse(price?.toString() ?? '0') ?? 0.0;
    final String priceStr = parsedPrice.toStringAsFixed(0);
    final buffer = StringBuffer();
    for (int i = 0; i < priceStr.length; i++) {
      if ((priceStr.length - i) % 3 == 0 && i != 0) buffer.write('.');
      buffer.write(priceStr[i]);
    }
    return 'Rp $buffer';
  }

  // Fungsi untuk menyalin kode voucher ke clipboard
  void _copyVoucher() {
    Clipboard.setData(const ClipboardData(text: "NANA20"));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Kode Voucher NANA20 berhasil disalin!'), 
        backgroundColor: Colors.green
      )
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Spesial Untukmu'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchRecommendations,
            tooltip: 'Acak Rekomendasi',
          )
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(_errorMessage!, style: const TextStyle(color: Colors.red)),
                      const SizedBox(height: 16),
                      ElevatedButton(onPressed: _fetchRecommendations, child: const Text('Coba Lagi'))
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // --- BANNER PROMO INTERAKTIF ---
                      GestureDetector(
                        onTap: _copyVoucher,
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Colors.purple, Colors.blue],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.purple.withValues(alpha: 0.3),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              )
                            ],
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.star, color: Colors.yellow, size: 50),
                              SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Diskon 20% Untuk Pembelian Pertamamu!',
                                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'Ketuk untuk menyalin kode: NANA20',
                                      style: TextStyle(color: Colors.white70, fontSize: 13),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),

                      // --- DAFTAR REKOMENDASI DINAMIS ---
                      const Text('Rekomendasi Spesial Hari Ini', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      
                      if (_recommendations.isEmpty)
                        const Center(child: Text('Belum ada produk yang tersedia.'))
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _recommendations.length,
                          itemBuilder: (context, index) {
                            final product = _recommendations[index];
                            final int stock = int.tryParse(product['stock']?.toString() ?? '0') ?? 0;
                            final isOutOfStock = stock <= 0;

                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                contentPadding: const EdgeInsets.all(12),
                                leading: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: product['imageUrl'] != null
                                      ? Image.network(product['imageUrl'], width: 60, height: 60, fit: BoxFit.cover, errorBuilder: (c, e, s) => const Icon(Icons.broken_image, size: 60))
                                      : const Icon(Icons.local_drink, size: 60, color: Colors.grey),
                                ),
                                title: Text(product['name']?.toString() ?? 'Nama Produk', style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 4),
                                    Text(_formatPrice(product['price']), style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w600)),
                                    Text('Stok: $stock', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                  ],
                                ),
                                trailing: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    ElevatedButton(
                                      onPressed: isOutOfStock ? null : () {
                                        Navigator.push(context, MaterialPageRoute(builder: (_) => CheckoutScreen(product: product)));
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Theme.of(context).colorScheme.primary,
                                        foregroundColor: Colors.white,
                                        minimumSize: const Size(70, 36),
                                        padding: const EdgeInsets.symmetric(horizontal: 12),
                                      ),
                                      child: Text(isOutOfStock ? 'Habis' : 'Pesan', style: const TextStyle(fontSize: 12)),
                                    ),
                                    const SizedBox(height: 4),
                                    GestureDetector(
                                      onTap: () {
                                        Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(product: product)));
                                      },
                                      child: const Text('Detail', style: TextStyle(fontSize: 11, color: Colors.blue, decoration: TextDecoration.underline)),
                                    )
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ),
    );
  }
}