import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/ai_service.dart';
import 'widgets/proyeksi_penjualan_card.dart';
import 'widgets/saran_ai_card.dart';
import 'widgets/input_data_ai_card.dart';
import 'widgets/biaya_variabel_section.dart';
import 'widgets/biaya_tetap_section.dart';
import 'widgets/hasil_hpp_card.dart';

class HppCalculatorScreen extends StatefulWidget {
  const HppCalculatorScreen({super.key});

  @override
  State<HppCalculatorScreen> createState() => _HppCalculatorScreenState();
}

class _HppCalculatorScreenState extends State<HppCalculatorScreen> {
  final TextEditingController _namaProdukController = TextEditingController();
  final TextEditingController _kategoriController = TextEditingController();
  final TextEditingController _targetPenjualanController =
      TextEditingController();

  bool _isPerPcs = true;
  bool _showHasil = false;
  double _calcVariabel = 0.0;
  double _calcTetap = 0.0;
  double _calcTarget = 1.0;
  double _calcAlokasi = 0.0;
  double _calcTotal = 0.0;

  bool _isAnalyzingData = false;
  Key _tabelKey = UniqueKey();

  List<Map<String, dynamic>> biayaVariabel = List.generate(
    3,
    (index) => {
      'bahan': '',
      'jmlPakai': 0.0,
      'satuanPakai': '',
      'totalHarga': 0.0,
      'jmlBeli': 0.0,
      'satuanBeli': '',
      'biayaPerProduk': 0.0,
    },
  );

  List<Map<String, dynamic>> biayaTetap = List.generate(
    3,
    (index) => {'nama': '', 'total': 0.0},
  );

  void _updateBarisVariabel(int index) {
    setState(() {
      double jmlPakai = biayaVariabel[index]['jmlPakai'] ?? 0.0;
      double totalHarga = biayaVariabel[index]['totalHarga'] ?? 0.0;
      double jmlBeli = biayaVariabel[index]['jmlBeli'] ?? 0.0;
      if (jmlBeli > 0) {
        biayaVariabel[index]['biayaPerProduk'] =
            (totalHarga / jmlBeli) * jmlPakai;
      }
    });
  }

  Future<void> _analisisProdukDenganAI() async {
    if (_namaProdukController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Isi Nama Produk terlebih dahulu!",
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isAnalyzingData = true);
    final hasilSaranAI = await AIService.analisisResep(
      _namaProdukController.text,
      _kategoriController.text,
    );

    setState(() {
      if (hasilSaranAI.isNotEmpty) biayaVariabel = hasilSaranAI;
      _isAnalyzingData = false;
      _tabelKey = UniqueKey();
    });
  }

  void _prosesHitungHPP() {
    double totalVariabel = 0;
    for (var item in biayaVariabel) {
      totalVariabel += item['biayaPerProduk'];
    }
    double totalTetap = 0;
    for (var item in biayaTetap) {
      totalTetap += item['total'];
    }

    String targetClean = _targetPenjualanController.text.replaceAll('.', '');
    double target = double.tryParse(targetClean) ?? 1.0;
    double alokasiTetap = totalTetap / (target > 0 ? target : 1.0);
    double hppFinal = totalVariabel + alokasiTetap;

    setState(() {
      _calcVariabel = totalVariabel;
      _calcTetap = totalTetap;
      _calcTarget = target;
      _calcAlokasi = alokasiTetap;
      _calcTotal = hppFinal;
      _showHasil = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text(
          "Dapur Bisnis",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InputDataAiCard(
                namaController: _namaProdukController,
                kategoriController: _kategoriController,
                isAnalyzing: _isAnalyzingData,
                onAnalyze: _analisisProdukDenganAI,
              ),

              const SizedBox(height: 24),
              const Divider(thickness: 1, color: Colors.black12),
              const SizedBox(height: 16),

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
              const SizedBox(height: 12),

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
              const SizedBox(height: 8),

              // PANGGIL WIDGET TABEL BIAYA VARIABEL
              BiayaVariabelSection(
                biayaVariabel: biayaVariabel,
                tabelKey: _tabelKey,
                onUpdate: _updateBarisVariabel,
                onHapus: (index) =>
                    setState(() => biayaVariabel.removeAt(index)),
                onTambah: () => setState(
                  () => biayaVariabel.add({
                    'bahan': '',
                    'jmlPakai': 0.0,
                    'satuanPakai': '',
                    'totalHarga': 0.0,
                    'jmlBeli': 0.0,
                    'satuanBeli': '',
                    'biayaPerProduk': 0.0,
                  }),
                ),
              ),

              const SizedBox(height: 16),
              const Divider(thickness: 1),
              const SizedBox(height: 12),

              const Text(
                "Alokasi Biaya Tetap per Produk",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const Text(
                "Alokasikan sebagian dari total biaya bulanan Anda ke setiap produk yang terjual.",
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
              const SizedBox(height: 8),

              _buildTargetPenjualanBox(),
              const SizedBox(height: 8),

              // PANGGIL WIDGET TABEL BIAYA TETAP
              BiayaTetapSection(
                biayaTetap: biayaTetap,
                onUpdateNama: (index, val) => biayaTetap[index]['nama'] = val,
                onUpdateTotal: (index, val) =>
                    biayaTetap[index]['total'] = double.tryParse(val) ?? 0,
                onHapus: (index) => setState(() => biayaTetap.removeAt(index)),
                onTambah: () =>
                    setState(() => biayaTetap.add({'nama': '', 'total': 0.0})),
              ),

              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B8754),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 0,
                  ),
                  icon: const Icon(
                    Icons.calculate_outlined,
                    color: Colors.white,
                    size: 20,
                  ),
                  label: const Text(
                    "Hitung HPP",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onPressed: _prosesHitungHPP,
                ),
              ),

              if (_showHasil) ...[
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Hasil Perhitungan",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E1E1E),
                        ),
                      ),
                      const SizedBox(height: 12),
                      HasilHppCard(
                        calcVariabel: _calcVariabel,
                        calcTetap: _calcTetap,
                        calcTarget: _calcTarget,
                        calcAlokasi: _calcAlokasi,
                        calcTotal: _calcTotal,
                      ),
                      const SizedBox(height: 24),
                      SaranAiCard(
                        namaProduk: _namaProdukController.text,
                        calcTotal: _calcTotal,
                      ),
                      const SizedBox(height: 24),
                      ProyeksiPenjualanCard(
                        calcVariabel: _calcVariabel,
                        calcTetap: _calcTetap,
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 60),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTargetPenjualanBox() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFE0F2F1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFB2DFDB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Target Penjualan Produk",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
          const SizedBox(height: 6),
          Container(
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: TextField(
              controller: _targetPenjualanController,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                CurrencyInputFormatter(),
              ],
              style: const TextStyle(fontSize: 13),
              decoration: const InputDecoration(
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            "Target penjualan HANYA untuk produk yang sedang dihitung ini.",
            style: TextStyle(color: Colors.black54, fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _buildRadioButton(String teks, bool value) {
    return Row(
      children: [
        SizedBox(
          width: 22,
          child: Radio<bool>(
            value: value,
            groupValue: _isPerPcs,
            onChanged: (v) => setState(() => _isPerPcs = v!),
            activeColor: Colors.blue,
            visualDensity: const VisualDensity(
              horizontal: VisualDensity.minimumDensity,
              vertical: VisualDensity.minimumDensity,
            ),
          ),
        ),
        const SizedBox(width: 4),
        GestureDetector(
          onTap: () => setState(() => _isPerPcs = value),
          child: Text(teks, style: const TextStyle(fontSize: 12)),
        ),
        const SizedBox(width: 12),
      ],
    );
  }

  Widget _buildExportButton() {
    return InkWell(
      onTap: () {},
      child: Icon(
        Icons.description_outlined,
        color: Colors.green.shade700,
        size: 18,
      ),
    );
  }
}
