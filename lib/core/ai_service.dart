import 'dart:convert';
import 'package:http/http.dart' as http;

class AIService {
  // API Key baru lo (Project: 280192928530)
  static const String _apiKey = 'AIzaSyDDFumofGcXBASGI2VQwjvCyjP-R3AqxmE';

  // URL PERBAIKAN: Harus pakai v1beta dan diakhiri :generateContent
  // Pakai nama model yang tertulis di screenshot AI Studio lo tadi
  static const String _url =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-3-flash-preview:generateContent?key=$_apiKey';

  static Future<String> dapatkanSaranHarga(
    double totalHpp,
    String listBahan,
  ) async {
    try {
      final response = await http.post(
        Uri.parse(_url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "contents": [
            {
              "parts": [
                {
                  "text":
                      "Analisis modal Rp $totalHpp dengan bahan $listBahan. Kasih rekomendasi harga jual kompetitif, standar, dan premium dalam Bahasa Indonesia yang singkat.",
                },
              ],
            },
          ],
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['candidates'][0]['content']['parts'][0]['text'];
      } else {
        // Biar keliatan detail errornya kalau gagal lagi
        return "Gagal (Status ${response.statusCode}): ${response.body}";
      }
    } catch (e) {
      return "Koneksi Bermasalah: $e";
    }
  }
}
