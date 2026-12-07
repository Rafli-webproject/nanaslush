import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'checkout_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final ApiService _apiService = ApiService();
  bool _isLoading = true;
  List<dynamic> _cartItems = [];

  @override
  void initState() {
    super.initState();
    _fetchCart();
  }

  Future<void> _fetchCart() async {
    setState(() => _isLoading = true);
    try {
      final res = await _apiService.getCart();
      setState(() {
        _cartItems = res.data['data'];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal memuat keranjang'), backgroundColor: Colors.red));
    }
  }

  Future<void> _removeItem(int id) async {
    try {
      await _apiService.removeFromCart(id);
      _fetchCart(); // Refresh
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal menghapus item'), backgroundColor: Colors.red));
    }
  }

  String _formatPrice(dynamic price) {
    final double parsedPrice = double.tryParse(price?.toString() ?? '0') ?? 0.0;
    return 'Rp ${parsedPrice.toStringAsFixed(0)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Keranjang Belanja')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _cartItems.isEmpty
              ? const Center(child: Text('Keranjang Anda masih kosong.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _cartItems.length,
                  itemBuilder: (context, index) {
                    final item = _cartItems[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: item['imageUrl'] != null
                              ? Image.network(item['imageUrl'], width: 50, height: 50, fit: BoxFit.cover)
                              : const Icon(Icons.local_drink, size: 50),
                        ),
                        title: Text(item['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${_formatPrice(item['price'])} x ${item['quantity']}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _removeItem(item['id']),
                            ),
                            IconButton(
                              icon: const Icon(Icons.shopping_cart_checkout, color: Colors.blue),
                              onPressed: () {
                                // Karena form Checkout kita menghandle 1 produk,
                                // kita lempar produk ini ke CheckoutScreen
                                final productMap = {
                                  'id': item['productId'],
                                  'name': item['name'],
                                  'price': item['price'],
                                  'imageUrl': item['imageUrl'],
                                };
                                Navigator.push(context, MaterialPageRoute(builder: (_) => CheckoutScreen(product: productMap)));
                              },
                            )
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}