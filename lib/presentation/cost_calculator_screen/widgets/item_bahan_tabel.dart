import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../../../core/utils/currency_formatter.dart';

class ItemBahanTabel extends StatefulWidget {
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
  State<ItemBahanTabel> createState() => _ItemBahanTabelState();
}

class _ItemBahanTabelState extends State<ItemBahanTabel> {
  // Bikin controller buat masing-masing inputan biar nggak amnesia
  late TextEditingController _bahanCtrl;
  late TextEditingController _jmlPakaiCtrl;
  late TextEditingController _satuanPakaiCtrl;
  late TextEditingController _totalHargaCtrl;
  late TextEditingController _jmlBeliCtrl;
  late TextEditingController _satuanBeliCtrl;

  @override
  void initState() {
    super.initState();
    final fmt = NumberFormat.decimalPattern('id');

    // Tarik data awal (dari AI atau kosong) masukin ke controller
    _bahanCtrl = TextEditingController(
      text: widget.data['bahan']?.toString() ?? '',
    );
    _jmlPakaiCtrl = TextEditingController(
      text: widget.data['jmlPakai'] > 0
          ? widget.data['jmlPakai'].toInt().toString()
          : '',
    );
    _satuanPakaiCtrl = TextEditingController(
      text: widget.data['satuanPakai']?.toString() ?? '',
    );
    _totalHargaCtrl = TextEditingController(
      text: widget.data['totalHarga'] > 0
          ? fmt.format(widget.data['totalHarga'])
          : '',
    );
    _jmlBeliCtrl = TextEditingController(
      text: widget.data['jmlBeli'] > 0
          ? widget.data['jmlBeli'].toInt().toString()
          : '',
    );
    _satuanBeliCtrl = TextEditingController(
      text: widget.data['satuanBeli']?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _bahanCtrl.dispose();
    _jmlPakaiCtrl.dispose();
    _satuanPakaiCtrl.dispose();
    _totalHargaCtrl.dispose();
    _jmlBeliCtrl.dispose();
    _satuanBeliCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.decimalPattern('id');

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Lempar controller ke masing-masing box
          _buildBox(
            120,
            "Nama",
            (v) => widget.data['bahan'] = v,
            controller: _bahanCtrl,
          ),
          const SizedBox(width: 4),
          _buildBox(
            70,
            "0",
            (v) {
              widget.data['jmlPakai'] = double.tryParse(v) ?? 0.0;
              widget.onUpdate();
            },
            isNomor: true,
            controller: _jmlPakaiCtrl,
          ),
          const SizedBox(width: 4),
          _buildBox(
            60,
            "g",
            (v) => widget.data['satuanPakai'] = v,
            controller: _satuanPakaiCtrl,
          ),
          const SizedBox(width: 4),
          _buildBox(
            90,
            "Rp",
            (v) {
              widget.data['totalHarga'] = double.tryParse(v) ?? 0.0;
              widget.onUpdate();
            },
            isNomor: true,
            controller: _totalHargaCtrl,
          ),
          const SizedBox(width: 4),
          _buildBox(
            70,
            "0",
            (v) {
              widget.data['jmlBeli'] = double.tryParse(v) ?? 0.0;
              widget.onUpdate();
            },
            isNomor: true,
            controller: _jmlBeliCtrl,
          ),
          const SizedBox(width: 4),
          _buildBox(
            60,
            "kg",
            (v) => widget.data['satuanBeli'] = v,
            controller: _satuanBeliCtrl,
          ),
          const SizedBox(width: 4),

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
                "Rp ${currencyFormat.format(widget.data['biayaPerProduk'])}",
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          InkWell(
            onTap: widget.onHapus,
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
    TextEditingController? controller, // Controller dilempar ke sini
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
        controller: controller, // Pasang controllernya di TextField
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
