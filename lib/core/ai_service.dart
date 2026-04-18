import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart'; // Tambahkan ini

class AIService {
  // Sekarang ambil key dari file .env, bukan hardcoded lagi!
  static final String _apiKey = dotenv.env['GEMINI_API_KEY'] ?? '';

  static final String _url =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-3-flash-preview:generateContent?key=$_apiKey';

  // --- 1. FITUR LAMA: SARAN HARGA ---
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
        return "Gagal (Status ${response.statusCode}): ${response.body}";
      }
    } catch (e) {
      return "Koneksi Bermasalah: $e";
    }
  }

  // --- 2. FITUR BARU: ANALISIS RESEP UNTUK TABEL HPP ---
  static Future<List<Map<String, dynamic>>> analisisResep(
    String namaProduk,
    String kategori,
  ) async {
    try {
      // Prompt khusus ini memaksa Gemini mengeluarkan output JSON murni
      // yang strukturnya sama persis kayak kebutuhan List biayaVariabel kita.
      final prompt =
          """
      Analisis produk makanan/minuman bernama '$namaProduk' (Kategori: $kategori).
      Berikan rincian bahan baku yang masuk akal untuk memproduksinya beserta estimasi harganya di Indonesia.
      
      ATURAN WAJIB: 
      Balas HANYA dengan format JSON Array yang valid, TANPA penjelasan teks apapun, TANPA tag markdown ```json.
      
      Struktur tiap object di dalam array wajib seperti ini:
      {
        "bahan": "Nama Bahan",
        "jmlPakai": angka_double_jumlah_yang_dipakai,
        "satuanPakai": "satuan_pakai (contoh: g, ml, pcs)",
        "totalHarga": angka_double_harga_beli_satu_kemasan,
        "jmlBeli": angka_double_ukuran_satu_kemasan,
        "satuanBeli": "satuan_kemasan_beli (contoh: kg, liter, bal)",
        "biayaPerProduk": angka_double_biaya_per_produk_dihitung_dari_pemakaian
      }
      
      Contoh pengisian yang benar: Jika beli gula 1 kg (1000g) harganya 18000, lalu dipakai 50g, maka totalHarga: 18000, jmlBeli: 1, satuanBeli: "kg", jmlPakai: 50, satuanPakai: "g". Biaya per produk biarkan logika konversinya sesuai hitunganmu.
      Maksimal berikan 6 bahan utama saja.
      """;

      final response = await http.post(
        Uri.parse(_url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "contents": [
            {
              "parts": [
                {"text": prompt},
              ],
            },
          ],
          "generationConfig": {
            "temperature":
                0.2, // Temperature rendah biar format JSON-nya nggak berantakan/stabil
          },
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        String rawText = data['candidates'][0]['content']['parts'][0]['text'];

        // Membersihkan text kalau Gemini masih ngeyel ngasih markdown ```json
        rawText = rawText
            .replaceAll('```json', '')
            .replaceAll('```', '')
            .trim();

        // Ubah string JSON dari Gemini jadi List Map Flutter
        List<dynamic> jsonList = jsonDecode(rawText);
        return jsonList.map((item) => Map<String, dynamic>.from(item)).toList();
      } else {
        print("API Error: ${response.body}");
        return [];
      }
    } catch (e) {
      print("Koneksi Error/Parsing JSON Gagal: $e");
      return [];
    }
  }
}
