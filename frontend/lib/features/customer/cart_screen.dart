import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'cart_provider.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  String _formatPrice(dynamic price) {
    final double parsedPrice = double.tryParse(price?.toString() ?? '0') ?? 0.0;
    return NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(parsedPrice);
  }

  @override
  Widget build(BuildContext context) {
    final cartProvider = context.watch<CartProvider>();
    final cartItems = cartProvider.cartItems.values.toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Keranjang Belanja')),
      body: cartItems.isEmpty
          ? const Center(child: Text('Keranjang Anda masih kosong.'))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: cartItems.length,
                    itemBuilder: (context, index) {
                      final item = cartItems[index];
                      final id = item['id'].toString();

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Row(
                            children: [
                              // Gambar
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: item['imageUrl'] != null
                                    ? Image.network(item['imageUrl'], width: 70, height: 70, fit: BoxFit.cover)
                                    : const Icon(Icons.local_drink, size: 70),
                              ),
                              const SizedBox(width: 16),
                              
                              // Info & Harga
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                    Text(_formatPrice(item['price']), style: TextStyle(color: Theme.of(context).colorScheme.primary)),
                                  ],
                                ),
                              ),
                              
                              // Tombol + / - 
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                                    onPressed: () => cartProvider.decreaseQuantity(id),
                                  ),
                                  Text('${item['quantity']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                  IconButton(
                                    icon: const Icon(Icons.add_circle_outline, color: Colors.green),
                                    onPressed: () => cartProvider.addToCart(item),
                                  ),
                                ],
                              )
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                
                // Total & Tombol Checkout
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -5))],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          Text(_formatPrice(cartProvider.totalPrice), style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            // FITUR CHECKOUT KERANJANG
                            // Karena Backend kita saat ini memproses 1 pesanan per request, 
                            // untuk sementara kita tampilkan pesan simulasi.
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Checkout multi-item akan diarahkan ke halaman pembayaran.'), backgroundColor: Colors.blue)
                            );
                          },
                          child: const Text('Lanjut ke Pembayaran'),
                        ),
                      )
                    ],
                  ),
                )
              ],
            ),
    );
  }
}