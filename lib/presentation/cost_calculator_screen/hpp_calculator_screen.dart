import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../../core/ai_service.dart';
import '../../../core/utils/currency_formatter.dart';
import 'widgets/item_bahan_tabel.dart';

class HppCalculatorScreen extends StatefulWidget {
  const HppCalculatorScreen({super.key});

  @override
  State<HppCalculatorScreen> createState() => _HppCalculatorScreenState();
}

class _HppCalculatorScreenState extends State<HppCalculatorScreen> {
  final TextEditingController _namaProdukController = TextEditingController();
  final TextEditingController _targetPenjualanController =
      TextEditingController();

  bool _isPerPcs = true;

  // --- STATE UNTUK HASIL PERHITUNGAN INLINE ---
  bool _showHasil = false;
  double _calcVariabel = 0.0;
  double _calcTetap = 0.0;
  double _calcTarget = 1.0;
  double _calcAlokasi = 0.0;
  double _calcTotal = 0.0;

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
              const Text(
                "Nama Produk",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              _buildInputUtama(_namaProdukController, "Contoh: Cuangky"),
              const SizedBox(height: 12),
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
              _buildTabelVariabel(),
              TextButton.icon(
                onPressed: () => setState(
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

              Padding(
                padding: const EdgeInsets.only(bottom: 2.0, left: 4),
                child: Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: Text(
                        "Nama Biaya",
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      flex: 5,
                      child: Text(
                        "Total Biaya (per bulan)",
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 32),
                  ],
                ),
              ),
              _buildTabelBiayaTetap(),
              const SizedBox(height: 2),
              TextButton.icon(
                onPressed: () =>
                    setState(() => biayaTetap.add({'nama': '', 'total': 0.0})),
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

              // FIX: Jarak diperkecil dari 32 jadi 16
              const SizedBox(height: 16),

              // FIX: Tombol Hitung langsung tampil full width tanpa bungkus kotak "grid"
              SizedBox(
                width: double.infinity,
                height: 45,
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
                    "Hitung HPP & Saran Harga",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onPressed: _prosesHitungHPP,
                ),
              ),

              // --- MUNCULKAN HASIL INLINE JIKA SUDAH DIHITUNG ---
              if (_showHasil) ...[
                const SizedBox(height: 20),
                _buildHasilPerhitunganInline(),
              ],

              const SizedBox(height: 60),
            ],
          ),
        ),
      ),
    );
  }

  // --- WIDGET HASIL PERHITUNGAN INLINE ---
  Widget _buildHasilPerhitunganInline() {
    final fmt = NumberFormat.decimalPattern('id');

    return Container(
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  "Hasil Perhitungan",
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E1E1E),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF4F7FA),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.receipt_long,
                      size: 16,
                      color: Colors.blueGrey[800],
                    ),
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
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Biaya Variabel per Produk",
                      style: TextStyle(fontSize: 13, color: Colors.black87),
                    ),
                    Text(
                      "Rp ${fmt.format(_calcVariabel.round())}",
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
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
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.info_outline,
                              size: 14,
                              color: Colors.blue[600],
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "(Total Rp ${fmt.format(_calcTetap.round())} / ${fmt.format(_calcTarget.round())} total unit)",
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                    Text(
                      "Rp ${fmt.format(_calcAlokasi.round())}",
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(height: 1, color: Colors.black12),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Total HPP per Produk",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: Color(0xFF0F766E),
                      ),
                    ),
                    Text(
                      "Rp ${fmt.format(_calcTotal.round())}",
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
          ),
        ],
      ),
    );
  }

  // --- LOGIKA PERHITUNGAN SAAT TOMBOL DITEKAN ---
  Future<void> _prosesHitungHPP() async {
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

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    String dataRincian =
        "Produk: ${_namaProdukController.text}, HPP: ${hppFinal.round()}";
    String saranAI = await AIService.dapatkanSaranHarga(
      hppFinal.roundToDouble(),
      dataRincian,
    );

    if (!mounted) return;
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
            style: const TextStyle(fontSize: 15, height: 1.5),
          ),
        ),
      ),
    );
  }

  // --- WIDGET HELPER LAINNYA ---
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
            "Target Penjualan Produk Ini (Unit/Bulan)",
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

  Widget _buildTabelBiayaTetap() {
    return ListView.builder(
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
                  (v) => biayaTetap[index]['nama'] = v,
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                flex: 5,
                child: _buildSmallInput(
                  "Rp",
                  (v) => biayaTetap[index]['total'] = double.tryParse(v) ?? 0,
                  isNomor: true,
                ),
              ),
              const SizedBox(width: 4),
              InkWell(
                onTap: () => setState(() => biayaTetap.removeAt(index)),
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
      },
    );
  }

  Widget _buildTabelVariabel() {
    return SingleChildScrollView(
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
            width: 730,
            child: ListView.builder(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: biayaVariabel.length,
              itemBuilder: (context, index) => ItemBahanTabel(
                data: biayaVariabel[index],
                onUpdate: () => _updateBarisVariabel(index),
                onHapus: () => setState(() => biayaVariabel.removeAt(index)),
              ),
            ),
          ),
        ],
      ),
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

  Widget _buildInputUtama(TextEditingController controller, String hint) {
    return TextField(
      controller: controller,
      style: const TextStyle(fontSize: 14),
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
