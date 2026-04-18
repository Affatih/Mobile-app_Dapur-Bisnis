// lib/presentation/cost_calculator_screen/widgets/proyeksi_penjualan_card.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../../../core/utils/currency_formatter.dart';

class ProyeksiPenjualanCard extends StatefulWidget {
  final double calcVariabel;
  final double calcTetap;

  const ProyeksiPenjualanCard({
    super.key,
    required this.calcVariabel,
    required this.calcTetap,
  });

  @override
  State<ProyeksiPenjualanCard> createState() => _ProyeksiPenjualanCardState();
}

class _ProyeksiPenjualanCardState extends State<ProyeksiPenjualanCard> {
  final TextEditingController _targetLabaController = TextEditingController();
  final TextEditingController _hargaPilihanController = TextEditingController();

  bool _showProyeksi = false;
  double _proyJualBulan = 0.0;
  double _proyJualHari = 0.0;
  double _proyOmzet = 0.0;
  double _proyBiayaProduksi = 0.0;
  double _proyLabaBersih = 0.0;

  // Fungsi ini otomatis jalan kalau parent ngupdate nilai HPP
  @override
  void didUpdateWidget(ProyeksiPenjualanCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.calcVariabel != widget.calcVariabel ||
        oldWidget.calcTetap != widget.calcTetap) {
      if (_targetLabaController.text.isNotEmpty &&
          _hargaPilihanController.text.isNotEmpty) {
        _hitungProyeksiOtomatis();
      }
    }
  }

  void _hitungProyeksiOtomatis() {
    String cleanLaba = _targetLabaController.text.replaceAll('.', '');
    String cleanHarga = _hargaPilihanController.text.replaceAll('.', '');

    double targetLaba = double.tryParse(cleanLaba) ?? 0.0;
    double hargaPilihan = double.tryParse(cleanHarga) ?? 0.0;

    if (hargaPilihan > widget.calcVariabel && targetLaba > 0) {
      double profitPerPcs = hargaPilihan - widget.calcVariabel;

      setState(() {
        _proyJualBulan = (widget.calcTetap + targetLaba) / profitPerPcs;
        _proyJualHari = _proyJualBulan / 30;
        _proyOmzet = _proyJualBulan * hargaPilihan;
        _proyBiayaProduksi = _proyJualBulan * widget.calcVariabel;
        _proyLabaBersih = _proyOmzet - _proyBiayaProduksi - widget.calcTetap;

        _showProyeksi = true;
      });
    } else {
      setState(() => _showProyeksi = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.decimalPattern('id');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.track_changes, size: 18, color: Colors.purple[900]),
            const SizedBox(width: 8),
            const Text(
              "Target & Proyeksi Penjualan",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF8F9FA),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Target Laba Bersih / Bulan",
                style: TextStyle(fontSize: 13, color: Colors.black87),
              ),
              const SizedBox(height: 6),
              _buildInputProyeksi(
                "Contoh: 10.000.000",
                _targetLabaController,
                (v) => _hitungProyeksiOtomatis(),
              ),
              const SizedBox(height: 16),
              const Text(
                "Harga Jual Pilihan (Rp)",
                style: TextStyle(fontSize: 13, color: Colors.black87),
              ),
              const SizedBox(height: 6),
              _buildInputProyeksi(
                "Pilih dari saran AI",
                _hargaPilihanController,
                (v) => _hitungProyeksiOtomatis(),
              ),
            ],
          ),
        ),
        if (_showProyeksi) ...[
          const SizedBox(height: 12),
          Column(
            children: [
              _buildProyeksiBox(
                "Target Jual / Hari",
                "${_proyJualHari.toStringAsFixed(1)} pcs",
                const Color(0xFFE8F0FE),
                Colors.black87,
              ),
              _buildProyeksiBox(
                "Total Jual / Bulan",
                "${fmt.format(_proyJualBulan.round())} pcs",
                const Color(0xFFF1F3F4),
                Colors.black87,
              ),
              _buildProyeksiBox(
                "Potensi Omzet / Bulan",
                "Rp ${fmt.format(_proyOmzet.round())}",
                const Color(0xFFE6F4EA),
                const Color(0xFF1B5E20),
              ),
              _buildProyeksiBox(
                "Total Biaya Produksi / Bulan",
                "Rp ${fmt.format(_proyBiayaProduksi.round())}",
                const Color(0xFFFCE8E6),
                const Color(0xFFB71C1C),
              ),
              _buildProyeksiBox(
                "Total Biaya Tetap / Bulan",
                "Rp ${fmt.format(widget.calcTetap.round())}",
                const Color(0xFFFEF7E0),
                const Color(0xFFE65100),
              ),
              _buildProyeksiBox(
                "Proyeksi Laba Bersih / Bulan",
                "Rp ${fmt.format(_proyLabaBersih.round())}",
                const Color(0xFFE0F7FA),
                const Color(0xFF006064),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildInputProyeksi(
    String hint,
    TextEditingController controller,
    Function(String) onChanged,
  ) {
    return Container(
      height: 38,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          CurrencyInputFormatter(),
        ],
        style: const TextStyle(fontSize: 13),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 12),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 10,
          ),
          border: InputBorder.none,
          isDense: true,
        ),
      ),
    );
  }

  Widget _buildProyeksiBox(
    String label,
    String value,
    Color bgColor,
    Color textColor,
  ) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
              ),
              const SizedBox(width: 4),
              Icon(Icons.help_outline, size: 12, color: Colors.grey.shade500),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
