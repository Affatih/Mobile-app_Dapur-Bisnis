import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart'; // <--- PENTING: Harus ada ini
import '../../../../core/utils/currency_formatter.dart';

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
    // KUNCI 1: Buat format Indonesia (titik) untuk kolom abu-abu
    final currencyFormat = NumberFormat.decimalPattern('id');

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildBox(120, "Nama", (v) => data['bahan'] = v),
          const SizedBox(width: 4),
          _buildBox(70, "0", (v) {
            data['jmlPakai'] = double.tryParse(v) ?? 0.0;
            onUpdate();
          }, isNomor: true),
          const SizedBox(width: 4),
          // KUNCI 2: Ganti hint jadi 'g'
          _buildBox(60, "g", (v) => data['satuanPakai'] = v),
          const SizedBox(width: 4),
          _buildBox(90, "Rp", (v) {
            data['totalHarga'] = double.tryParse(v) ?? 0.0;
            onUpdate();
          }, isNomor: true),
          const SizedBox(width: 4),
          _buildBox(70, "0", (v) {
            data['jmlBeli'] = double.tryParse(v) ?? 0.0;
            onUpdate();
          }, isNomor: true),
          const SizedBox(width: 4),
          // KUNCI 3: Ganti hint jadi 'kg'
          _buildBox(60, "kg", (v) => data['satuanBeli'] = v),
          const SizedBox(width: 4),

          // KUNCI 4: Gunakan currencyFormat.format() biar muncul titik
          Container(
            width: 110,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFF1F3F4),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Center(
              child: Text(
                "Rp ${currencyFormat.format(data['biayaPerProduk'])}",
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          InkWell(
            onTap: onHapus,
            child: Container(
              width: 28,
              height: 36,
              alignment: Alignment.center,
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
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: TextField(
        onChanged: (val) {
          String clean = val.replaceAll('.', '');
          onChanged(clean);
        },
        keyboardType: isNomor ? TextInputType.number : TextInputType.text,
        inputFormatters: isNomor
            ? [FilteringTextInputFormatter.digitsOnly, CurrencyInputFormatter()]
            : [],
        style: const TextStyle(fontSize: 11),
        textAlignVertical: TextAlignVertical.center,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(fontSize: 10, color: Colors.grey),
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 10,
          ),
          border: InputBorder.none,
        ),
      ),
    );
  }
}
