import 'package:flutter/material.dart';

class ItemBahanTabel extends StatelessWidget {
  final Map<String, dynamic> data;
  final VoidCallback onUpdate;
  final VoidCallback onHapus;

  const ItemBahanTabel({
    super.key,
    required this.data,
    required this.onUpdate,
    required this.onHapus,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Padding vertikal dikecilkan jadi 1.0 supaya antar baris rapat sempurna
      padding: const EdgeInsets.symmetric(vertical: 1.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildBox(120, "Nama", (v) => data['bahan'] = v),
          _buildBox(70, "0", (v) {
            data['jmlPakai'] = double.tryParse(v) ?? 0.0;
            onUpdate();
          }, isNomor: true),
          _buildBox(60, "g", (v) => data['satuanPakai'] = v),
          _buildBox(90, "Rp", (v) {
            data['totalHarga'] = double.tryParse(v) ?? 0.0;
            onUpdate();
          }, isNomor: true),
          _buildBox(70, "0", (v) {
            data['jmlBeli'] = double.tryParse(v) ?? 0.0;
            onUpdate();
          }, isNomor: true),
          _buildBox(60, "kg", (v) => data['satuanBeli'] = v),

          // Kolom Read-only (Warna Abu-abu)
          Container(
            width: 110,
            height: 36,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F3F4),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Center(
              child: Text(
                "Rp ${data['biayaPerProduk'].toStringAsFixed(0)}",
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          // Tombol Hapus yang dipres ukurannya
          SizedBox(
            width: 30,
            child: InkWell(
              onTap: onHapus,
              child: const Icon(Icons.close, color: Colors.red, size: 18),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBox(
    double width,
    String hint,
    Function(String) onChanged, {
    bool isNomor = false,
  }) {
    return Container(
      width: width,
      height: 36,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: TextField(
        onChanged: onChanged,
        keyboardType: isNomor ? TextInputType.number : TextInputType.text,
        style: const TextStyle(fontSize: 11), // Font diperkecil dikit biar lega
        textAlignVertical:
            TextAlignVertical.center, // Teks rata tengah vertikal
        decoration: InputDecoration(
          hintText: hint,
          isDense: true, // Biar TextField lebih ramping
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 10, // Sesuaikan ini kalau teks belum rata tengah
          ),
          border: InputBorder.none,
        ),
      ),
    );
  }
}
