import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'checkout_screen.dart'; 
import 'order_history_screen.dart';
import 'product_detail_screen.dart'; 
import 'cart_screen.dart'; // <-- Import Halaman Keranjang

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final ApiService _apiService = ApiService();
  bool _isLoading = true;
  List<dynamic> _products = [];
  List<dynamic> _filteredProducts = [];
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  Future<void> _fetchProducts() async {
    try {
      final response = await _apiService.getProducts();
      setState(() {
        _products = response.data['data'];
        _filteredProducts = _products;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Gagal mengambil data produk';
        _isLoading = false;
      });
    }
  }

  void _filterProducts(String query) {
    setState(() {
      _filteredProducts = _products.where((product) {
        final name = product['name']?.toString().toLowerCase() ?? '';
        return name.contains(query.toLowerCase());
      }).toList();
    });
  }

  // FUNGSI TAMBAH KE KERANJANG
  Future<void> _addToCart(int productId) async {
    try {
      await _apiService.addToCart(productId, 1);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Berhasil masuk ke keranjang!'), backgroundColor: Colors.green)
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal menambah ke keranjang'), backgroundColor: Colors.red)
        );
      }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Menu Nana Slush'),
        actions: [
          // Tombol Menuju Halaman Keranjang
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            tooltip: 'Keranjang Belanja',
            onPressed: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen()));
              _fetchProducts(); // Refresh produk jika stok berubah
            },
          ),
          // Tombol Menuju Riwayat Pesanan
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Riwayat Pesanan',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OrderHistoryScreen())),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              onChanged: _filterProducts,
              decoration: InputDecoration(
                hintText: 'Cari minuman favoritmu...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
          ),
          
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage != null
                    ? Center(child: Text(_errorMessage!, style: const TextStyle(color: Colors.red)))
                    : _filteredProducts.isEmpty
                        ? const Center(child: Text('Minuman tidak ditemukan.'))
                        : GridView.builder(
                            // Padding bottom 120 agar card terakhir tidak tertutup navigasi bawah
                            padding: const EdgeInsets.only(left: 16, right: 16, top: 0, bottom: 120), 
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 0.55, // Disesuaikan agar tidak overflow
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                            ),
                            itemCount: _filteredProducts.length,
                            itemBuilder: (context, index) {
                              final product = _filteredProducts[index];
                              final int stock = int.tryParse(product['stock']?.toString() ?? '0') ?? 0;
                              final isOutOfStock = stock <= 0;

                              return Card(
                                clipBehavior: Clip.antiAlias,
                                child: InkWell(
                                  onTap: () {
                                    Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(product: product)));
                                  },
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Gambar produk
                                      Expanded(
                                        flex: 5,
                                        child: Stack(
                                          fit: StackFit.expand,
                                          children: [
                                            product['imageUrl'] != null
                                                ? Image.network(
                                                    product['imageUrl'], 
                                                    fit: BoxFit.cover,
                                                    errorBuilder: (c, e, s) => const Center(child: Icon(Icons.broken_image, color: Colors.grey))
                                                  )
                                                : const Center(child: Icon(Icons.local_drink, size: 50, color: Colors.grey)),
                                            if (isOutOfStock)
                                              Container(
                                                color: Colors.black.withValues(alpha: 0.5),
                                                child: const Center(child: Text('HABIS', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                                              )
                                          ],
                                        ),
                                      ),
                                      
                                      // Teks dan Tombol
                                      Expanded(
                                        flex: 4,
                                        child: Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    product['name']?.toString() ?? 'Nama Produk', 
                                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13), 
                                                    maxLines: 1, 
                                                    overflow: TextOverflow.ellipsis
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    _formatPrice(product['price']), 
                                                    style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w600, fontSize: 13)
                                                  ),
                                                  Text('Stok: $stock', style: const TextStyle(fontSize: 10, color: Colors.grey)),
                                                ],
                                              ),
                                              
                                              // Tombol Pesan & Keranjang
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: SizedBox(
                                                      height: 28,
                                                      child: ElevatedButton(
                                                        onPressed: isOutOfStock ? null : () {
                                                          Navigator.push(context, MaterialPageRoute(builder: (_) => CheckoutScreen(product: product)));
                                                        },
                                                        style: ElevatedButton.styleFrom(
                                                          padding: EdgeInsets.zero, 
                                                          textStyle: const TextStyle(fontSize: 11)
                                                        ),
                                                        child: Text(isOutOfStock ? 'Habis' : 'Pesan'),
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 4),
                                                  SizedBox(
                                                    height: 28,
                                                    width: 28,
                                                    child: ElevatedButton(
                                                      onPressed: isOutOfStock ? null : () => _addToCart(product['id']), // <-- PANGGIL FUNGSI KERANJANG
                                                      style: ElevatedButton.styleFrom(
                                                        padding: EdgeInsets.zero, 
                                                        backgroundColor: Colors.orange,
                                                      ),
                                                      child: const Icon(Icons.shopping_cart_outlined, size: 14, color: Colors.white),
                                                    ),
                                                  ),
                                                ],
                                              )
                                            ],
                                          ),
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}