import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/utils/currency_formatter.dart';

class BiayaTetapSection extends StatelessWidget {
  final List<Map<String, dynamic>> biayaTetap;
  final Function(int, String) onUpdateNama;
  final Function(int, String) onUpdateTotal;
  final Function(int) onHapus;
  final VoidCallback onTambah;

  const BiayaTetapSection({
    super.key,
    required this.biayaTetap,
    required this.onUpdateNama,
    required this.onUpdateTotal,
    required this.onHapus,
    required this.onTambah,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 2.0, left: 4),
          child: Row(
            children: [
              Expanded(
                flex: 5,
                child: const Text(
                  "Nama Biaya",
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                flex: 5,
                child: const Text(
                  "Total Biaya (per bulan)",
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 32),
            ],
          ),
        ),
        ListView.builder(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: biayaTetap.length,
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 2.0),
              child: Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: _buildSmallInput(
                      "biaya",
                      (v) => onUpdateNama(index, v),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    flex: 5,
                    child: _buildSmallInput(
                      "Rp",
                      (v) => onUpdateTotal(index, v),
                      isNomor: true,
                    ),
                  ),
                  const SizedBox(width: 4),
                  InkWell(
                    onTap: () => onHapus(index),
                    child: Container(
                      width: 28,
                      height: 36,
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.close,
                        color: Colors.red,
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 2),
        TextButton.icon(
          onPressed: onTambah,
          icon: const Icon(
            Icons.add_circle_outline,
            color: Colors.green,
            size: 18,
          ),
          label: const Text(
            "Tambah Biaya",
            style: TextStyle(
              color: Colors.green,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSmallInput(
    String hint,
    Function(String) onChanged, {
    bool isNomor = false,
  }) {
    return Container(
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
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 10),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 12,
          ),
          border: InputBorder.none,
          isDense: true,
        ),
      ),
    );
  }
}
