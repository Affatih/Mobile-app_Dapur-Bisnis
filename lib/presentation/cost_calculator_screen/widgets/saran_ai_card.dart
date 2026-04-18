import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class SaranAiCard extends StatefulWidget {
  final String namaProduk;
  final double calcTotal;

  const SaranAiCard({
    super.key,
    required this.namaProduk,
    required this.calcTotal,
  });

  @override
  State<SaranAiCard> createState() => _SaranAiCardState();
}

class _SaranAiCardState extends State<SaranAiCard> {
  bool _isLoadingAI = false;
  bool _showSaranAI = false;

  @override
  void didUpdateWidget(SaranAiCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.calcTotal != widget.calcTotal) {
      setState(() {
        _showSaranAI = false;
        _isLoadingAI = false;
      });
    }
  }

  Future<void> _mintaSaranAI() async {
    setState(() => _isLoadingAI = true);
    await Future.delayed(const Duration(seconds: 2));
    setState(() {
      _isLoadingAI = false;
      _showSaranAI = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.decimalPattern('id');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              "Saran Harga Jual",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const Spacer(), // KUNCI: Mendorong teks & ikon AI ke mentok kanan
            Icon(Icons.auto_awesome, size: 14, color: Colors.teal[700]),
            const SizedBox(width: 4),
            Text(
              "Disarankan AI",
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
      ],
    );
  }

  Widget _buildSaranHargaCards(NumberFormat fmt) {
    final namaProduk = widget.namaProduk.isNotEmpty
        ? widget.namaProduk
        : "Produk Anda";
    double hpp = widget.calcTotal;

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
    double margin = price > 0 ? (profit / price) * 100 : 0;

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
}
