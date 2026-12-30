import 'package:flutter/material.dart';

import 'profile_page.dart';

class Meja {
  final int nomor;
  final int kursi;
  final bool terisi;
  const Meja(this.nomor, this.kursi, {this.terisi = false});
}

class Menu {
  final String nama;
  final String kategori;
  final int harga;
  const Menu(this.nama, this.kategori, this.harga);
}

// Data contoh. Nanti bisa diganti dari database.
const daftarMeja = [
  Meja(1, 2),
  Meja(2, 2, terisi: true),
  Meja(3, 4),
  Meja(4, 4),
  Meja(5, 6, terisi: true),
  Meja(6, 6),
];

const daftarMenu = [
  Menu('Nasi Goreng Spesial', 'Makanan', 25000),
  Menu('Ayam Bakar', 'Makanan', 30000),
  Menu('Mie Goreng', 'Makanan', 22000),
  Menu('Es Teh Manis', 'Minuman', 6000),
  Menu('Es Jeruk', 'Minuman', 10000),
  Menu('Kentang Goreng', 'Camilan', 18000),
];

String rupiah(int angka) {
  final teks = angka.toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (_) => '.',
      );
  return 'Rp $teks';
}

class HomePage extends StatefulWidget {
  final String nama;
  final String email;
  final String telepon;

  const HomePage({
    super.key,
    this.nama = 'Nama Pengguna',
    this.email = 'nama@email.com',
    this.telepon = '08xxxxxxxxxx',
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int? mejaDipilih;
  String kategori = 'Semua';
  final Map<Menu, int> pesanan = {};

  int get total =>
      pesanan.entries.fold(0, (jml, e) => jml + e.key.harga * e.value);

  void ubahJumlah(Menu menu, int selisih) {
    setState(() {
      final jumlah = (pesanan[menu] ?? 0) + selisih;
      if (jumlah <= 0) {
        pesanan.remove(menu);
      } else {
        pesanan[menu] = jumlah;
      }
    });
  }

  void lanjut() {
    // Nanti diganti Navigator.push ke halaman konfirmasi.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Meja $mejaDipilih, total ${rupiah(total)}')),
    );
  }

  Widget judul(String teks) => Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 10),
        child: Text(teks, style: Theme.of(context).textTheme.titleMedium),
      );

  @override
  Widget build(BuildContext context) {
    final menuTampil = daftarMenu
        .where((m) => kategori == 'Semua' || m.kategori == kategori)
        .toList();
    final bisaLanjut = mejaDipilih != null && pesanan.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fresh Food Resto'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: 'Profil',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProfilePage(
                  initialName: widget.nama,
                  initialEmail: widget.email,
                  initialPhone: widget.telepon,
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          judul('Pilih meja'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final meja in daftarMeja)
                ChoiceChip(
                  label: Text(
                    'Meja ${meja.nomor}, ${meja.kursi} kursi'
                    '${meja.terisi ? ' (terisi)' : ''}',
                  ),
                  selected: mejaDipilih == meja.nomor,
                  // Meja terisi tidak bisa ditekan.
                  onSelected: meja.terisi
                      ? null
                      : (_) => setState(() => mejaDipilih = meja.nomor),
                ),
            ],
          ),
          const SizedBox(height: 12),
          judul('Daftar menu'),
          Wrap(
            spacing: 8,
            children: [
              for (final k in ['Semua', 'Makanan', 'Minuman', 'Camilan'])
                ChoiceChip(
                  label: Text(k),
                  selected: kategori == k,
                  onSelected: (_) => setState(() => kategori = k),
                ),
            ],
          ),
          const SizedBox(height: 8),
          for (final menu in menuTampil)
            Card(
              child: ListTile(
                title: Text(menu.nama),
                subtitle: Text(rupiah(menu.harga)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed: pesanan.containsKey(menu)
                          ? () => ubahJumlah(menu, -1)
                          : null,
                    ),
                    Text('${pesanan[menu] ?? 0}'),
                    IconButton(
                      icon: const Icon(Icons.add_circle),
                      onPressed: () => ubahJumlah(menu, 1),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: bisaLanjut ? lanjut : null,
            child: Text(
              bisaLanjut
                  ? 'Pesan, ${rupiah(total)}'
                  : 'Pilih meja dan menu dulu',
            ),
          ),
        ),
      ),
    );
  }
}