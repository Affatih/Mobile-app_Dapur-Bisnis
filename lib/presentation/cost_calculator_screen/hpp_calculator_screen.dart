import 'package:flutter/material.dart';
import '../../../core/ai_service.dart';
import 'widgets/item_bahan_tabel.dart';

class HppCalculatorScreen extends StatefulWidget {
  const HppCalculatorScreen({super.key});

  @override
  State<HppCalculatorScreen> createState() => _HppCalculatorScreenState();
}

class _HppCalculatorScreenState extends State<HppCalculatorScreen> {
  final TextEditingController _namaProdukController = TextEditingController();

  // State untuk Mode Perhitungan (Persis Wireframe)
  bool _isPerPcs = true;

  // Data list bahan lengkap sesuai 7 kolom di wireframe
  List<Map<String, dynamic>> biayaVariabel = [
    {
      'bahan': 'Ayam Potong',
      'jmlPakai': 150.0,
      'satuanPakai': 'g',
      'totalHarga': 35000.0,
      'jmlBeli': 1.0,
      'satuanBeli': 'kg',
      'biayaPerProduk': 5250.0,
    },
    {
      'bahan': 'Beras',
      'jmlPakai': 50.0,
      'satuanPakai': 'g',
      'totalHarga': 14000.0,
      'jmlBeli': 1.0,
      'satuanBeli': 'kg',
      'biayaPerProduk': 700.0,
    },
    {
      'bahan': 'Cabai Hijau Besar',
      'jmlPakai': 20.0,
      'satuanPakai': 'g',
      'totalHarga': 25000.0,
      'jmlBeli': 1.0,
      'satuanBeli': 'kg',
      'biayaPerProduk': 500.0,
    },
  ];

  // Logika hitung otomatis per baris (PENTING!)
  void _updateBaris(int index) {
    setState(() {
      double jmlPakai = biayaVariabel[index]['jmlPakai'] ?? 0.0;
      double totalHarga = biayaVariabel[index]['totalHarga'] ?? 0.0;
      double jmlBeli = biayaVariabel[index]['jmlBeli'] ?? 0.0;

      // Rumus: (Total Harga / Jml Beli) * Jml Pakai
      if (jmlBeli > 0) {
        biayaVariabel[index]['biayaPerProduk'] =
            (totalHarga / jmlBeli) * jmlPakai;
      } else {
        biayaVariabel[index]['biayaPerProduk'] = 0.0;
      }
    });
  }

  void tambahBaris() {
    setState(() {
      biayaVariabel.add({
        'bahan': '',
        'jmlPakai': 0.0,
        'satuanPakai': 'g',
        'totalHarga': 0.0,
        'jmlBeli': 0.0,
        'satuanBeli': 'kg',
        'biayaPerProduk': 0.0,
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text(
          "Kalkulator HPP",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Nama Produk",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildInputUtama(_namaProdukController, "Contoh: Cuangky Abah"),
            const SizedBox(height: 16),

            // --- MODE PERHITUNGAN HPP (RADIO BUTTON) ---
            const Text(
              "Mode Perhitungan HPP",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Row(
              children: [
                _buildRadioButton("Per Pcs (Satuan)", true),
                _buildRadioButton("Per Resep (Batch)", false),
              ],
            ),
            const SizedBox(height: 16),

            // --- HEADER BIAYA VARIABEL & EXPORT ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Biaya Variabel (Variable Cost)",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                _buildExportButton(),
              ],
            ),
            const Text(
              "Rincikan semua bahan untuk membuat satu produk jadi.",
              style: TextStyle(color: Colors.grey, fontSize: 11),
            ),
            const SizedBox(height: 10),

            // --- TABEL INPUT DENGAN SCROLL HORIZONTAL (KUNCI PERSIS) ---
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Tabel Sejajar Sempurna
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2.0, left: 4),
                    child: Row(
                      children: [
                        _labelTabel("Bahan", 120),
                        _labelHeaderGroup("Pemakaian per Produk", [
                          _labelTabel("Jml Pakai", 70),
                          _labelTabel("Satuan", 60),
                        ]),
                        _labelTabel("Total Harga", 90),
                        _labelHeaderGroup("Info Pembelian Bahan", [
                          _labelTabel("Jml Beli", 70),
                          _labelTabel("Satuan", 60),
                        ]),
                        _labelTabel("Biaya per Produk", 110),
                        const SizedBox(width: 30), // Ruang buat X
                      ],
                    ),
                  ),

                  // List Item Bahan (Looping Widget Terpisah)
                  SizedBox(
                    width: 680, // Total lebar tabel
                    child: ListView.builder(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: biayaVariabel.length,
                      itemBuilder: (context, index) {
                        return ItemBahanTabel(
                          data: biayaVariabel[index],
                          // Kirim fungsi hitung otomatis ke widget anak
                          onUpdate: () => _updateBaris(index),
                          onHapus: () =>
                              setState(() => biayaVariabel.removeAt(index)),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),
            // Tombol Tambah Bahan (Ikon + Hijau)
            TextButton.icon(
              onPressed: tambahBaris,
              icon: const Icon(
                Icons.add_circle_outline,
                color: Colors.green,
                size: 18,
              ),
              label: const Text(
                "Tambah Bahan",
                style: TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),

            const SizedBox(height: 40),
            // --- TOMBOL HITUNG HPP & SARAN AI ---
            _buildButtonHitung(),
          ],
        ),
      ),
    );
  }

  // --- WIDGET HELPER ---
  Widget _buildInputUtama(TextEditingController controller, String hint) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.grey, fontSize: 13),
        fillColor: Colors.white,
        filled: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
      ),
    );
  }

  Widget _buildRadioButton(String teks, bool value) {
    return Row(
      children: [
        SizedBox(
          width: 22, // Kita batasi lebar area radio-nya
          child: Radio<bool>(
            value: value,
            groupValue: _isPerPcs,
            onChanged: (v) => setState(() => _isPerPcs = v!),
            activeColor: Colors.blue,
            // Jurus kunci: menciutkan ukuran radio biar setara font
            visualDensity: const VisualDensity(
              horizontal: VisualDensity.minimumDensity,
              vertical: VisualDensity.minimumDensity,
            ),
          ),
        ),
        const SizedBox(width: 4), // Jarak antara radio dan teks (deket banget)
        GestureDetector(
          onTap: () => setState(() => _isPerPcs = value),
          child: Text(
            teks,
            style: const TextStyle(
              fontSize: 12,
            ), // Ukurannya sama kayak radio sekarang
          ),
        ),
        const SizedBox(width: 12), // Jarak antar pilihan (Per Pcs vs Per Resep)
      ],
    );
  }

  Widget _buildExportButton() {
    return InkWell(
      onTap: () {
        // Nanti diisi logika export excel
      },
      child: Icon(
        Icons.description_outlined,
        color: Colors.green.shade700,
        size: 18,
      ),
    );
  }

  Widget _labelTabel(String teks, double width) {
    return SizedBox(
      width: width,
      child: Text(
        teks,
        style: const TextStyle(fontSize: 10, color: Colors.black87),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _labelHeaderGroup(String teks, List<Widget> children) {
    return Column(
      children: [
        Text(
          teks,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 4),
        Row(children: children),
      ],
    );
  }

  Widget _buildButtonHitung() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF28A745),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          elevation: 0,
        ),
        onPressed: () async {
          // Logika panggil Gemini
          double totalHpp = 0;
          String rincian = "";
          for (var item in biayaVariabel) {
            totalHpp += item['biayaPerProduk'];
            rincian +=
                "${item['bahan']}: Rp ${item['biayaPerProduk'].toStringAsFixed(0)}, ";
          }

          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) =>
                const Center(child: CircularProgressIndicator()),
          );
          String saranAI = await AIService.dapatkanSaranHarga(
            totalHpp,
            rincian,
          );
          Navigator.pop(context);

          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            builder: (context) => Container(
              padding: const EdgeInsets.all(20),
              height: MediaQuery.of(context).size.height * 0.7,
              child: SingleChildScrollView(
                child: Text(
                  saranAI,
                  style: const TextStyle(fontSize: 16, height: 1.5),
                ),
              ),
            ),
          );
        },
        child: const Text(
          "Hitung HPP & Saran Harga ✨",
          style: TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
