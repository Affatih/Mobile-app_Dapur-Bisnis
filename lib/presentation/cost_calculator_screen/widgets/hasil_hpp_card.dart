import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class HasilHppCard extends StatelessWidget {
  final double calcVariabel;
  final double calcTetap;
  final double calcTarget;
  final double calcAlokasi;
  final double calcTotal;

  const HasilHppCard({
    super.key,
    required this.calcVariabel,
    required this.calcTetap,
    required this.calcTarget,
    required this.calcAlokasi,
    required this.calcTotal,
  });

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.decimalPattern('id');

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F7FA),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.receipt_long, size: 16, color: Colors.blueGrey[800]),
              const SizedBox(width: 8),
              Text(
                "Rincian HPP per Produk",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: Colors.blueGrey[900],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Biaya Variabel per Produk",
                style: TextStyle(fontSize: 13, color: Colors.black87),
              ),
              Text(
                "Rp ${fmt.format(calcVariabel.round())}",
                style: const TextStyle(fontSize: 13, color: Colors.black87),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        "Alokasi Biaya Tetap",
                        style: TextStyle(fontSize: 13, color: Colors.black87),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.info_outline,
                        size: 14,
                        color: Colors.blue[600],
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    "(Total Rp ${fmt.format(calcTetap.round())} / ${fmt.format(calcTarget.round())} total unit)",
                    style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                  ),
                ],
              ),
              Text(
                "Rp ${fmt.format(calcAlokasi.round())}",
                style: const TextStyle(fontSize: 13, color: Colors.black87),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1, color: Colors.black12),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Total HPP per Produk",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Color(0xFF0F766E),
                ),
              ),
              Text(
                "Rp ${fmt.format(calcTotal.round())}",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: Color(0xFF0F766E),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
