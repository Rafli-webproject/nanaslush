import 'package:intl/intl.dart';

class FormatCurrency {
  // Fungsi untuk memformat angka menjadi Rupiah
  static String formatRupiah(dynamic amount) {
    try {
      // Mengubah input menjadi double, jika null atau error dianggap 0
      final double parsedAmount = double.tryParse(amount?.toString() ?? '0') ?? 0.0;
      
      // Format menggunakan standar Indonesia (Rp 10.000)
      final format = NumberFormat.currency(
        locale: 'id_ID', 
        symbol: 'Rp ', 
        decimalDigits: 0
      );
      return format.format(parsedAmount);
    } catch (e) {
      // Fallback jika NumberFormat gagal (misal locale error)
      final double parsedAmount = double.tryParse(amount?.toString() ?? '0') ?? 0.0;
      return 'Rp ${parsedAmount.toStringAsFixed(0)}';
    }
  }
}