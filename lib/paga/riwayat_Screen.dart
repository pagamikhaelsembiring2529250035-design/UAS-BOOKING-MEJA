import 'package:flutter/material.dart';

import 'detail_riwayat_screen.dart';
import 'transaksi_Screen.dart';

class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({super.key});

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  String _filter = 'Semua';

  List<Transaksi> get _riwayatFiltered {
    final semua = DataTransaksi.daftarRiwayat;
    if (_filter == 'Semua') return semua;
    return semua.where((trx) => trx.metodePembayaran == _filter).toList();
  }

  @override
  Widget build(BuildContext context) {
    final riwayat = _riwayatFiltered;

    return Scaffold(
      backgroundColor: DataTransaksi.bgSoft,
      body: Column(
        children: [
          const AppHeader(title: 'Riwayat', subtitle: 'Pesanan akun ini'),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
            child: Row(
              children: ['Semua', 'QR', 'Cash'].map((label) {
                final isActive = _filter == label;
                return Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: ChoiceChip(
                    label: Text(
                      label,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: isActive ? Colors.white : DataTransaksi.textDark,
                      ),
                    ),
                    selected: isActive,
                    showCheckmark: false,
                    selectedColor: DataTransaksi.primaryPurple,
                    backgroundColor: Colors.white,
                    side: BorderSide(
                      color: isActive
                          ? DataTransaksi.primaryPurple
                          : const Color(0xFFCBD5E1),
                    ),
                    shape: const StadiumBorder(),
                    onSelected: (_) => setState(() => _filter = label),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: riwayat.isEmpty
                ? const Center(
                    child: Text(
                      'Belum ada riwayat pesanan.',
                      style: TextStyle(
                        color: DataTransaksi.textMuted,
                        fontSize: 15,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                    itemCount: riwayat.length,
                    itemBuilder: (context, index) {
                      final trx = riwayat[index];
                      final isLunas = trx.status == 'Lunas';
                      final heroTag = 'riwayat_${index}_${trx.nomorMeja}';

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              PageRouteBuilder(
                                transitionDuration: const Duration(
                                  milliseconds: 450,
                                ),
                                reverseTransitionDuration: const Duration(
                                  milliseconds: 350,
                                ),
                                pageBuilder: (_, __, ___) =>
                                    DetailRiwayatScreen(
                                      transaksi: trx,
                                      heroTag: heroTag,
                                    ),
                                transitionsBuilder: (_, animation, __, child) {
                                  return FadeTransition(
                                    opacity: animation,
                                    child: child,
                                  );
                                },
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(18),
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
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Hero(
                                  tag: heroTag,
                                  child: Material(
                                    color: Colors.transparent,
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.all(8),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFEDE9FE),
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              child: const Icon(
                                                Icons.table_restaurant_rounded,
                                                color:
                                                    DataTransaksi.primaryPurple,
                                                size: 18,
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            Text(
                                              trx.nomorMeja,
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w900,
                                                color: DataTransaksi.textDark,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isLunas
                                                ? Colors.green.shade50
                                                : const Color(0xFFEDE9FE),
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                          ),
                                          child: Text(
                                            trx.status,
                                            style: TextStyle(
                                              fontSize: 12,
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
                                const SizedBox(height: 12),
                                Text(
                                  trx.ringkasanItems,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: DataTransaksi.textMuted,
                                  ),
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 12),
                                  child: Divider(
                                    height: 1,
                                    color: Color(0xFFE2E8F0),
                                  ),
                                ),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          trx.metodePembayaran == 'QR'
                                              ? Icons.qr_code_2_rounded
                                              : Icons.payments_outlined,
                                          size: 18,
                                          color: const Color(0xFF4F46E5),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          trx.metodePembayaran,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF4F46E5),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      DataTransaksi.formatRupiah(
                                        trx.totalHarga,
                                      ),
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
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
