import 'package:flutter/material.dart';

class CartProvider with ChangeNotifier {
  final Map<String, Map<String, dynamic>> _cartItems = {};

  Map<String, Map<String, dynamic>> get cartItems => _cartItems;
  int get totalItems => _cartItems.length;

  // Hitung Total Harga Keranjang
  double get totalPrice {
    double total = 0;
    for (var item in _cartItems.values) {
      final double price = double.tryParse(item['price']?.toString() ?? '0') ?? 0.0;
      final int qty = int.tryParse(item['quantity']?.toString() ?? '1') ?? 1;
      total += (price * qty);
    }
    return total;
  }

  // Tambah Produk ke Keranjang
  void addToCart(Map<String, dynamic> product) {
    final String id = product['id'].toString();
    
    if (_cartItems.containsKey(id)) {
      // Jika sudah ada, tambah quantity-nya
      int currentQty = _cartItems[id]!['quantity'] ?? 1;
      _cartItems[id]!['quantity'] = currentQty + 1;
    } else {
      // Jika belum ada, masukkan sebagai item baru dengan qty 1
      _cartItems[id] = {
        ...product,
        'quantity': 1,
      };
    }
    notifyListeners();
  }

  // Kurangi Quantity
  void decreaseQuantity(String id) {
    if (_cartItems.containsKey(id)) {
      int currentQty = _cartItems[id]!['quantity'] ?? 1;
      if (currentQty > 1) {
        _cartItems[id]!['quantity'] = currentQty - 1;
      } else {
        _cartItems.remove(id); // Hapus jika qty jadi 0
      }
      notifyListeners();
    }
  }

  // Hapus Item dari Keranjang
  void removeFromCart(String id) {
    _cartItems.remove(id);
    notifyListeners();
  }

  // Kosongkan Keranjang (Setelah Checkout)
  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }
}