import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../services/api_service.dart';
import 'checkout_screen.dart'; 
import 'order_history_screen.dart';
import 'product_detail_screen.dart'; 
import 'cart_provider.dart'; 
import 'cart_screen.dart';   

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

  String _formatPrice(dynamic price) {
    try {
      final double parsedPrice = double.tryParse(price?.toString() ?? '0') ?? 0.0;
      return NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(parsedPrice);
    } catch (e) {
      final double parsedPrice = double.tryParse(price?.toString() ?? '0') ?? 0.0;
      return 'Rp ${parsedPrice.toStringAsFixed(0)}';
    }
  }

  // --- FUNGSI POP-UP PILIH JUMLAH SEBELUM MASUK KERANJANG ---
  void _showAddToCartSheet(Map<String, dynamic> product, int maxStock) {
    int selectedQty = 1;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, top: 24, left: 24, right: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Tambah ke Keranjang', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: product['imageUrl'] != null
                            ? Image.network(product['imageUrl'], width: 70, height: 70, fit: BoxFit.cover)
                            : const Icon(Icons.local_drink, size: 70),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(product['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            Text('Stok tersedia: $maxStock', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Jumlah Pesanan', style: TextStyle(fontWeight: FontWeight.bold)),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                            onPressed: selectedQty > 1 ? () => setModalState(() => selectedQty--) : null,
                          ),
                          Text('$selectedQty', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline, color: Colors.green),
                            // Tombol plus mati jika sudah mencapai max stock
                            onPressed: selectedQty < maxStock ? () => setModalState(() => selectedQty++) : null,
                          ),
                        ],
                      )
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        context.read<CartProvider>().addToCart(product, amount: selectedQty);
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text('$selectedQty ${product['name']} masuk keranjang!'),
                          backgroundColor: Colors.green,
                          duration: const Duration(seconds: 2),
                        ));
                      },
                      child: const Text('Masukkan Keranjang'),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          }
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    final cartProvider = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Menu Nana Slush'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OrderHistoryScreen())),
          ),
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart_outlined),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen())),
              ),
              if (cartProvider.totalItems > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                    child: Text(
                      '${cartProvider.totalItems}',
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
            ],
          )
        ],
      ),
      body: Column(
        children: [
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
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 0.68, // Sedikit disesuaikan agar muat teks stok
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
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
                                      Expanded(
                                        child: Stack(
                                          children: [
                                            product['imageUrl'] != null
                                                ? Image.network(product['imageUrl'], width: double.infinity, fit: BoxFit.cover, errorBuilder: (c, e, s) => const Center(child: Icon(Icons.broken_image, color: Colors.grey)))
                                                : const Center(child: Icon(Icons.local_drink, size: 50, color: Colors.grey)),
                                            if (isOutOfStock)
                                              Container(
                                                color: Colors.black.withValues(alpha: 0.5),
                                                child: const Center(child: Text('HABIS', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                                              )
                                          ],
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.all(12.0),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(product['name']?.toString() ?? 'Nama Produk', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                                            const SizedBox(height: 4),
                                            Text(_formatPrice(product['price']), style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w600)),
                                            
                                            // MENAMPILKAN STOK DI CARD
                                            Text('Stok: $stock', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                            const SizedBox(height: 8),
                                            
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: SizedBox(
                                                    height: 32,
                                                    child: ElevatedButton(
                                                      onPressed: isOutOfStock ? null : () {
                                                        Navigator.push(context, MaterialPageRoute(builder: (_) => CheckoutScreen(product: product)));
                                                      },
                                                      style: ElevatedButton.styleFrom(padding: EdgeInsets.zero, textStyle: const TextStyle(fontSize: 11)),
                                                      child: Text(isOutOfStock ? 'Habis' : 'Pesan'),
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 4),
                                                
                                                // TOMBOL BUKA POP-UP KERANJANG
                                                SizedBox(
                                                  height: 32,
                                                  width: 32,
                                                  child: ElevatedButton(
                                                    onPressed: isOutOfStock ? null : () {
                                                      _showAddToCartSheet(product, stock);
                                                    },
                                                    style: ElevatedButton.styleFrom(
                                                      padding: EdgeInsets.zero,
                                                      backgroundColor: Colors.orange, 
                                                    ),
                                                    child: const Icon(Icons.add_shopping_cart, size: 16, color: Colors.white),
                                                  ),
                                                )
                                              ],
                                            )
                                          ],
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