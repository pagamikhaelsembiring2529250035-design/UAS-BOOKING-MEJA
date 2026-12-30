import 'package:flutter/material.dart';

import 'transaksi_Screen.dart';
import 'qr_Screen.dart';

class KonfirmasiScreen extends StatefulWidget {
  final String nomorMeja;
  final List<ItemPesanan> items;

  const KonfirmasiScreen({
    super.key,
    required this.nomorMeja,
    required this.items,
  });

  @override
  State<KonfirmasiScreen> createState() => _KonfirmasiScreenState();
}

class _KonfirmasiScreenState extends State<KonfirmasiScreen> {
  String _metode = 'QR';

  int get _totalHarga =>
      widget.items.fold(0, (sum, item) => sum + item.subtotal);

  void _pesanSekarang() {
    final trxBaru = Transaksi(
      nomorMeja: 'Meja ${widget.nomorMeja}',
      items: widget.items,
      totalHarga: _totalHarga,
      metodePembayaran: _metode,
      status: 'Lunas', // Cash & QR sama-sama menjadi Lunas
    );

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => QrScreen(transaksi: trxBaru)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DataTransaksi.bgSoft,
      body: Column(
        children: [
          const AppHeader(
            title: 'Konfirmasi',
            subtitle: 'Cek pesananmu',
            showBack: true,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildWhiteCard(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Meja',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: DataTransaksi.textDark,
                          ),
                        ),
                        Text(
                          'Meja ${widget.nomorMeja}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: DataTransaksi.primaryPurple,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildWhiteCard(
                    child: Column(
                      children: [
                        ...widget.items.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${item.nama} ×${item.jumlah}',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    color: DataTransaksi.textDark,
                                  ),
                                ),
                                Text(
                                  DataTransaksi.formatRupiah(item.subtotal),
                                  style: const TextStyle(
                                    fontSize: 15,
                                    color: DataTransaksi.textDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Divider(height: 20, color: Color(0xFFE2E8F0)),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: DataTransaksi.textDark,
                              ),
                            ),
                            Text(
                              DataTransaksi.formatRupiah(_totalHarga),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: DataTransaksi.primaryPurple,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Metode pembayaran',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: DataTransaksi.textDark,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _buildMetodeButton('Cash')),
                      const SizedBox(width: 12),
                      Expanded(child: _buildMetodeButton('QR')),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  height: 54,
                  decoration: BoxDecoration(
                    gradient: DataTransaksi.gradasi,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x404F46E5),
                        blurRadius: 12,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(30),
                      onTap: _pesanSekarang,
                      child: const Center(
                        child: Text(
                          'Pesan sekarang',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF4A3FC1),
                      side: const BorderSide(
                        color: Color(0xFF5B4BDB),
                        width: 1.8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    onPressed: () => Navigator.maybePop(context),
                    child: const Text(
                      'Ubah pesanan',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWhiteCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildMetodeButton(String label) {
    final isSelected = _metode == label;
    return GestureDetector(
      onTap: () => setState(() => _metode = label),
      child: Container(
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: isSelected ? DataTransaksi.gradasi : null,
          color: isSelected ? null : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? Colors.transparent : const Color(0xFF5B4BDB),
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: isSelected ? Colors.white : const Color(0xFF4A3FC1),
          ),
        ),
      ),
    );
  }
}
