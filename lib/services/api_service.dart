
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Alamat backend REDScan Railway
  static const String baseUrl =
      'https://backendred-scan-production.up.railway.app/api';

  // Memeriksa koneksi ke backend
  static Future<String> cekKoneksi() async {
    final response = await http
        .get(Uri.parse('$baseUrl/health'))
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['message']?.toString() ??
          'Koneksi backend berhasil';
    }

    throw Exception(
      'Server mengalami kesalahan: ${response.statusCode}',
    );
  }
}
