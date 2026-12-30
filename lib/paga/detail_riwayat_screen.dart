import 'package:flutter/material.dart';
import 'transaksi_Screen.dart';

class DetailRiwayatScreen extends StatelessWidget {
  final Transaksi transaksi;
  final String heroTag;

  const DetailRiwayatScreen({
    super.key,
    required this.transaksi,
    required this.heroTag,
  });

  @override
  Widget build(BuildContext context) {
    final isLunas = transaksi.status == 'Lunas';

    return Scaffold(
      backgroundColor: DataTransaksi.bgSoft,
      body: Column(
        children: [
          AppHeader(
            title: transaksi.nomorMeja,
            subtitle: 'Detail pesanan & pembayaran',
            showBack: true,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Hero(
                      tag: heroTag,
                      child: Material(
                        color: Colors.transparent,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEDE9FE),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.table_restaurant_rounded,
                                    color: DataTransaksi.primaryPurple,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  transaksi.nomorMeja,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                    color: DataTransaksi.textDark,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: isLunas
                                    ? Colors.green.shade50
                                    : const Color(0xFFEDE9FE),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                transaksi.status,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: isLunas
                                      ? Colors.green.shade700
                                      : DataTransaksi.primaryPurple,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Divider(height: 1, color: Color(0xFFE2E8F0)),
                    ),
                    const Text(
                      'Rincian Menu',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: DataTransaksi.textDark,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...transaksi.items.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                '${item.nama} ×${item.jumlah}',
                                style: const TextStyle(
                                  fontSize: 15,
                                  color: DataTransaksi.textMuted,
                                ),
                              ),
                            ),
                            Text(
                              DataTransaksi.formatRupiah(item.subtotal),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: DataTransaksi.textDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      child: Divider(height: 1, color: Color(0xFFE2E8F0)),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Metode Pembayaran',
                          style: TextStyle(
                            fontSize: 14,
                            color: DataTransaksi.textMuted,
                          ),
                        ),
                        Row(
                          children: [
                            Icon(
                              transaksi.metodePembayaran == 'QR'
                                  ? Icons.qr_code_2_rounded
                                  : Icons.payments_outlined,
                              size: 18,
                              color: const Color(0xFF4F46E5),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              transaksi.metodePembayaran,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF4F46E5),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Bayar',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: DataTransaksi.textDark,
                          ),
                        ),
                        Text(
                          DataTransaksi.formatRupiah(transaksi.totalHarga),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: DataTransaksi.primaryPurple,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            child: SizedBox(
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
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Kembali',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}