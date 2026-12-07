import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _token;
  String? _role;
  String? _userName;
  String? _address; // <-- VARIABEL BARU

  bool get isLoading => _isLoading;
  bool get isAuthenticated => _token != null;
  String? get role => _role;
  String? get userName => _userName;
  String? get address => _address; // <-- GETTER

  final ApiService _apiService = ApiService();

  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token');
    _role = prefs.getString('role');
    _userName = prefs.getString('userName');
    _address = prefs.getString('address'); // <-- LOAD ALAMAT
    notifyListeners();
  }

  Future<String?> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiService.login(email, password);
      final data = response.data['data'];
      
      _token = data['token'];
      _role = data['user']['role'];
      _userName = data['user']['name'];
      _address = data['user']['address']; // <-- SIMPAN ALAMAT DARI API (Pastikan API login mengirim address)

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', _token!);
      await prefs.setString('role', _role!);
      await prefs.setString('userName', _userName!);
      if (_address != null) await prefs.setString('address', _address!);

      _isLoading = false;
      notifyListeners(); 
      return null; 
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      if (e.toString().contains('401')) return 'Email atau password salah';
      return 'Terjadi kesalahan koneksi';
    }
  }

  Future<String?> register(String name, String email, String password, String role) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _apiService.register(name, email, password, role);
      _isLoading = false;
      notifyListeners();
      return null; 
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      if (e.toString().contains('400')) return 'Email sudah terdaftar';
      return 'Terjadi kesalahan koneksi';
    }
  }

  Future<void> updateUserData(String newName) async {
    _userName = newName;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userName', newName);
    notifyListeners();
  }

  // FUNGSI BARU UNTUK UPDATE ALAMAT
  Future<void> updateUserAddress(String newAddress) async {
    _address = newAddress;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('address', newAddress);
    notifyListeners();
  }
  
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    _token = null;
    _role = null;
    _userName = null;
    _address = null;
    notifyListeners();
  }
}