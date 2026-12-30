import 'package:flutter/material.dart';

import 'transaksi_Screen.dart';
import 'main_nav_screen.dart';

class QrScreen extends StatelessWidget {
  final Transaksi transaksi;

  const QrScreen({super.key, required this.transaksi});

  @override
  Widget build(BuildContext context) {
    final isQr = transaksi.metodePembayaran == 'QR';

    return Scaffold(
      backgroundColor: DataTransaksi.bgSoft,
      body: Column(
        children: [
          AppHeader(
            title: isQr ? 'Scan untuk Bayar' : 'QR Pesanan',
            subtitle:
                '${transaksi.nomorMeja} · ${DataTransaksi.formatRupiah(transaksi.totalHarga)}',
            showBack: true,
          ),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 20,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.qr_code_2,
                        size: 220,
                        color: DataTransaksi.textDark,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      DataTransaksi.formatRupiah(transaksi.totalHarga),
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: DataTransaksi.primaryPurple,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isQr ? 'Tunjukkan QR ini ke kasir' : 'Tunjukkan QR pesanan ini saat bayar di kasir ',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        color: DataTransaksi.textMuted,
                      ),
                    ),
                  ],
                ),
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
                      onTap: () {
                        DataTransaksi.tambahRiwayat(transaksi);
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (context) => MainNavScreen(
                              initialIndex: 1,
                              email: DataTransaksi.emailAktif,
                            ),
                          ),
                          (route) => false,
                        );
                      },
                      child: Center(
                        child: Text(
                          isQr ? 'Saya sudah bayar' : 'Selesai',
                          style: const TextStyle(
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}
