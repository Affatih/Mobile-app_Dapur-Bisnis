import 'package:flutter/material.dart';
import 'item_bahan_tabel.dart';

class BiayaVariabelSection extends StatelessWidget {
  final List<Map<String, dynamic>> biayaVariabel;
  final Key tabelKey;
  final Function(int) onUpdate;
  final Function(int) onHapus;
  final VoidCallback onTambah;

  const BiayaVariabelSection({
    super.key,
    required this.biayaVariabel,
    required this.tabelKey,
    required this.onUpdate,
    required this.onHapus,
    required this.onTambah,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 2.0),
                child: Row(
                  children: [
                    _labelTabel("Bahan", 120),
                    const SizedBox(width: 4),
                    _labelHeaderGroup("Pemakaian per Produk", [
                      _labelTabel("Jml Pakai", 70),
                      const SizedBox(width: 4),
                      _labelTabel("Satuan", 60),
                    ]),
                    const SizedBox(width: 4),
                    _labelTabel("Total Harga", 90),
                    const SizedBox(width: 4),
                    _labelHeaderGroup("Info Pembelian Bahan", [
                      _labelTabel("Jml Beli", 70),
                      const SizedBox(width: 4),
                      _labelTabel("Satuan", 60),
                    ]),
                    const SizedBox(width: 4),
                    _labelTabel("Biaya per Produk", 110),
                    const SizedBox(width: 30),
                  ],
                ),
              ),
              SizedBox(
                key: tabelKey,
                width: 730,
                child: ListView.builder(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: biayaVariabel.length,
                  itemBuilder: (context, index) => ItemBahanTabel(
                    data: biayaVariabel[index],
                    onUpdate: () => onUpdate(index),
                    onHapus: () => onHapus(index),
                  ),
                ),
              ),
            ],
          ),
        ),
        TextButton.icon(
          onPressed: onTambah,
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
      ],
    );
  }

  Widget _labelTabel(String teks, double width) => SizedBox(
    width: width,
    child: Text(
      teks,
      style: const TextStyle(fontSize: 10, color: Colors.black87),
      textAlign: TextAlign.center,
    ),
  );

  Widget _labelHeaderGroup(String teks, List<Widget> children) => Column(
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
