import 'package:flutter/material.dart';

class ItemPesanan {
  final String nama;
  final int jumlah;
  final int harga;

  const ItemPesanan({
    required this.nama,
    required this.jumlah,
    required this.harga,
  });

  int get subtotal => jumlah * harga;
}

class Transaksi {
  final String nomorMeja;
  final List<ItemPesanan> items;
  final int totalHarga;
  final String metodePembayaran; // 'QR' atau 'Cash'
  final String status; // 'Lunas' atau 'Bayar di kasir'

  Transaksi({
    required this.nomorMeja,
    required this.items,
    required this.totalHarga,
    required this.metodePembayaran,
    required this.status,
  });

  String get ringkasanItems {
    return items.map((e) => '${e.nama} ×${e.jumlah}').join(', ');
  }
}

class DataTransaksi {
  static const Color primaryBlue = Color(0xFF2563EB);
  static const Color primaryPurple = Color(0xFF7C3AED);
  static const Color bgSoft = Color(0xFFF4F6FC);
  static const Color textDark = Color(0xFF1E293B);
  static const Color textMuted = Color(0xFF475569);
  static const LinearGradient gradasi = LinearGradient(
    colors: [primaryBlue, primaryPurple],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Menyimpan riwayat terpisah untuk setiap email
  static final Map<String, List<Transaksi>> _riwayatPerAkun = {};

  // Email akun yang sedang login saat ini
  static String emailAktif = '';

  // Riwayat yang tampil otomatis mengikuti emailAktif (tanpa data dummy)
  static List<Transaksi> get daftarRiwayat {
    return _riwayatPerAkun.putIfAbsent(emailAktif.toLowerCase(), () => []);
  }

  static void tambahRiwayat(Transaksi trx) {
    daftarRiwayat.insert(0, trx);
  }

  static String formatRupiah(int angka) {
    final str = angka.toString();
    final reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    return 'Rp ${str.replaceAllMapped(reg, (Match m) => '${m[1]}.')}';
  }
}

class AppHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool showBack;

  const AppHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.showBack = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: DataTransaksi.gradasi,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x334F46E5),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -40,
            top: -50,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            right: 40,
            bottom: 12,
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.22),
                shape: BoxShape.circle,
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (showBack) ...[
                    const BackButton(color: Colors.white),
                    const SizedBox(height: 4),
                  ],
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
