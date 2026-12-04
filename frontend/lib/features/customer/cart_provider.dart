import 'package:flutter/material.dart';

class CartProvider with ChangeNotifier {
  final Map<String, Map<String, dynamic>> _cartItems = {};

  Map<String, Map<String, dynamic>> get cartItems => _cartItems;
  int get totalItems => _cartItems.length;

  double get totalPrice {
    double total = 0;
    for (var item in _cartItems.values) {
      final double price = double.tryParse(item['price']?.toString() ?? '0') ?? 0.0;
      final int qty = int.tryParse(item['quantity']?.toString() ?? '1') ?? 1;
      total += (price * qty);
    }
    return total;
  }

  // Update: Menerima parameter 'amount' (jumlah yang dipilih)
  void addToCart(Map<String, dynamic> product, {int amount = 1}) {
    final String id = product['id'].toString();
    
    if (_cartItems.containsKey(id)) {
      int currentQty = _cartItems[id]!['quantity'] ?? 1;
      _cartItems[id]!['quantity'] = currentQty + amount;
    } else {
      _cartItems[id] = {
        ...product,
        'quantity': amount,
      };
    }
    notifyListeners();
  }

  void decreaseQuantity(String id) {
    if (_cartItems.containsKey(id)) {
      int currentQty = _cartItems[id]!['quantity'] ?? 1;
      if (currentQty > 1) {
        _cartItems[id]!['quantity'] = currentQty - 1;
      } else {
        _cartItems.remove(id); 
      }
      notifyListeners();
    }
  }

  void removeFromCart(String id) {
    _cartItems.remove(id);
    notifyListeners();
  }

  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }
}