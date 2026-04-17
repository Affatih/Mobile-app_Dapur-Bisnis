import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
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

  final TextEditingController _targetLabaController = TextEditingController();
  final TextEditingController _hargaPilihanController = TextEditingController();

  bool _isPerPcs = true;

  // --- STATE UNTUK HASIL PERHITUNGAN INLINE ---
  bool _showHasil = false;
  double _calcVariabel = 0.0;
  double _calcTetap = 0.0;
  double _calcTarget = 1.0;
  double _calcAlokasi = 0.0;
  double _calcTotal = 0.0;

  // --- STATE UNTUK SARAN AI ---
  bool _isLoadingAI = false;
  bool _showSaranAI = false;

  // --- STATE UNTUK PROYEKSI PENJUALAN ---
  bool _showProyeksi = false;
  double _proyJualBulan = 0.0;
  double _proyJualHari = 0.0;
  double _proyOmzet = 0.0;
  double _proyBiayaProduksi = 0.0;
  double _proyLabaBersih = 0.0;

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

  void _hitungProyeksiOtomatis() {
    String cleanLaba = _targetLabaController.text.replaceAll('.', '');
    String cleanHarga = _hargaPilihanController.text.replaceAll('.', '');

    double targetLaba = double.tryParse(cleanLaba) ?? 0.0;
    double hargaPilihan = double.tryParse(cleanHarga) ?? 0.0;

    if (hargaPilihan > _calcVariabel && targetLaba > 0) {
      double profitPerPcs = hargaPilihan - _calcVariabel;

      setState(() {
        _proyJualBulan = (_calcTetap + targetLaba) / profitPerPcs;
        _proyJualHari = _proyJualBulan / 30;
        _proyOmzet = _proyJualBulan * hargaPilihan;
        _proyBiayaProduksi = _proyJualBulan * _calcVariabel;
        _proyLabaBersih = _proyOmzet - _proyBiayaProduksi - _calcTetap;

        _showProyeksi = true;
      });
    } else {
      setState(() => _showProyeksi = false);
    }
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
              _buildInputUtama(_namaProdukController, "Contoh: Cuangky Abah"),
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
                _buildHasilDanProyeksiGrid(),
              ],

              const SizedBox(height: 60),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHasilDanProyeksiGrid() {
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
          const Text(
            "Hasil Perhitungan",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E1E1E),
            ),
          ),
          const SizedBox(height: 12),
          Container(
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
                const SizedBox(height: 12),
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
                        const SizedBox(height: 2),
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

          const SizedBox(height: 24),

          Row(
            children: [
              const Text(
                "Saran Harga Jual",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 8),
              Icon(Icons.auto_awesome, size: 14, color: Colors.teal[700]),
              const SizedBox(width: 4),
              Text(
                "Didukung oleh AI",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.teal[700],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (!_showSaranAI)
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE8F5E9),
                  foregroundColor: const Color(0xFF1B5E20),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: _isLoadingAI
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFF1B5E20),
                        ),
                      )
                    : const Icon(Icons.auto_awesome, size: 18),
                label: Text(
                  _isLoadingAI ? "Menganalisis..." : "Minta Saran Harga AI",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                onPressed: _isLoadingAI ? null : _mintaSaranAI,
              ),
            )
          else
            _buildSaranHargaCards(fmt),

          const SizedBox(height: 24),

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

          // HASIL PROYEKSI (TANPA BORDER LUAR BIAR LEBAR NYA SAMA)
          if (_showProyeksi) ...[
            const SizedBox(
              height: 12,
            ), // Jarak antara form input dengan hasil kotaknya
            _buildKotakHasilProyeksi(fmt),
          ],
        ],
      ),
    );
  }

  // --- WIDGET KARTU HASIL PROYEKSI (Fix: Hapus border, Padding dikecilkan) ---
  Widget _buildKotakHasilProyeksi(NumberFormat fmt) {
    return Column(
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
          "Rp ${fmt.format(_calcTetap.round())}",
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
    );
  }

  // Template bentuk kotak proyeksi UI (Fix: padding vertikal jadi 12)
  Widget _buildProyeksiBox(
    String label,
    String value,
    Color bgColor,
    Color textColor,
  ) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8), // Margin bottom diperkecil
      padding: const EdgeInsets.symmetric(vertical: 12), // Dipendekkan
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

  Widget _buildSaranHargaCards(NumberFormat fmt) {
    final namaProduk = _namaProdukController.text.isNotEmpty
        ? _namaProdukController.text
        : "Produk Anda";
    double hpp = _calcTotal;
    double hKompetitif = hpp * 1.45;
    double hStandar = hpp * 1.95;
    double hPremium = hpp * 2.65;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Saran untuk: $namaProduk",
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 12),
        _buildTierCard(
          "Kompetitif",
          hKompetitif,
          hpp,
          "\"Harga menarik untuk pelanggan baru di pasar ramai.\"",
          const Color(0xFFE8EAF6),
          Colors.indigo,
          fmt,
        ),
        const SizedBox(height: 12),
        _buildTierCard(
          "Standar",
          hStandar,
          hpp,
          "\"Harga wajar dengan margin sehat, sesuai pasar umum.\"",
          const Color(0xFFE8F5E9),
          Colors.green,
          fmt,
        ),
        const SizedBox(height: 12),
        _buildTierCard(
          "Premium",
          hPremium,
          hpp,
          "\"Kualitas premium, bahan pilihan, kemasan eksklusif.\"",
          const Color(0xFFF3E5F5),
          Colors.purple,
          fmt,
        ),
      ],
    );
  }

  Widget _buildTierCard(
    String tier,
    double price,
    double hpp,
    String desc,
    Color badgeBg,
    MaterialColor badgeColor,
    NumberFormat fmt,
  ) {
    double profit = price - hpp;
    double margin = (profit / price) * 100;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  tier,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: badgeColor[800],
                  ),
                ),
              ),
              Text(
                "Rp ${fmt.format(price.round())}",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF1B5E20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Profit:",
                style: TextStyle(fontSize: 13, color: Colors.black87),
              ),
              Text(
                "Rp ${fmt.format(profit.round())}",
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Margin:",
                style: TextStyle(fontSize: 13, color: Colors.black87),
              ),
              Text(
                "${margin.toStringAsFixed(1)}%",
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            desc,
            style: TextStyle(
              fontSize: 12,
              fontStyle: FontStyle.italic,
              color: Colors.grey[700],
            ),
          ),
        ],
      ),
    );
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

      if (_targetLabaController.text.isNotEmpty &&
          _hargaPilihanController.text.isNotEmpty) {
        _hitungProyeksiOtomatis();
      }
    });
  }

  Future<void> _mintaSaranAI() async {
    setState(() => _isLoadingAI = true);
    await Future.delayed(const Duration(seconds: 2));
    setState(() {
      _isLoadingAI = false;
      _showSaranAI = true;
    });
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
