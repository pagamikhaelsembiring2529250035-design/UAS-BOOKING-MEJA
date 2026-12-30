import 'package:flutter/material.dart';

import 'dart:convert';
import 'dart:typed_data';

import 'package:shared_preferences/shared_preferences.dart';

import 'profile_page.dart';
import 'paga/konfirmasi_Screen.dart';
import 'paga/transaksi_Screen.dart';

const biru = Color(0xFF2563EB);
const ungu = Color(0xFF7C3AED);
const gelap = Color(0xFF1E293B);
const gradasi = LinearGradient(colors: [biru, ungu]);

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
  final String ikon;
  const Menu(this.nama, this.kategori, this.harga, this.ikon);
}

const daftarMeja = [
  Meja(1, 2),
  Meja(2, 2),
  Meja(3, 4),
  Meja(4, 4),
  Meja(5, 6),
  Meja(6, 6),
];

const daftarMenu = [
  Menu(
    'Nasi Goreng Spesial',
    'Makanan',
    25000,
    'https://awsimages.detik.net.id/community/media/visual/2026/10/28/resep-nasi-goreng-bumbu-terasi-1793181300953.jpeg?w=600&q=90',
  ),
  Menu(
    'Ayam Bakar',
    'Makanan',
    30000,
    'https://karasantan.id/uploads/2022/01/25/2440/thumb_ayambakarbumbubali-fitri-daulay82.jpg',
  ),
  Menu(
    'Mie Goreng',
    'Makanan',
    22000,
    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT8__FaV62llkw3qDDLef4Gh9nkWKD1VMx8GuQ53n18EA&s=10',
  ),
  Menu(
    'Es Teh Manis',
    'Minuman',
    6000,
    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSuN0_xWYdacpf54btKbKtwP939R5O27m9otxzahU8wd3oJiIvwxBr4dS0&s=10',
  ),
  Menu(
    'Es Jeruk',
    'Minuman',
    10000,
    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTSDSOSbJ2uGDLrhXzOMzG3vpIr-SrCEemw4EJA5ZXVuPNvH9vGhstrYYEG&s=10',
  ),
  Menu(
    'Kentang Goreng',
    'Camilan',
    18000,
    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT8ne8U5JfsgK57KCzrf2ORkS63FKr6rfXLhvl1PrM2wCMuSMXCLSap3LM&s=10',
  ),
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
  Uint8List? foto;

  @override
  void initState() {
    super.initState();
    muatFoto();
  }

  Future<void> muatFoto() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('foto');
    if (data == null || !mounted) return;
    setState(() => foto = base64Decode(data));
  }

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
    final itemsTerpilih = pesanan.entries
        .map(
          (e) => ItemPesanan(
            nama: e.key.nama,
            jumlah: e.value,
            harga: e.key.harga,
          ),
        )
        .toList();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            KonfirmasiScreen(nomorMeja: '$mejaDipilih', items: itemsTerpilih),
      ),
    );
  }

  Future<void> bukaProfil() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProfilePage(
          initialName: widget.nama,
          initialEmail: widget.email,
          initialPhone: widget.telepon,
        ),
      ),
    );
    muatFoto(); // dijalankan setelah kembali dari Profil
  }

  Widget header() {
    return Container(
      decoration: const BoxDecoration(
        gradient: gradasi,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 16, 28),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Halo, ${widget.nama}',
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Fresh Food Resto',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: bukaProfil,
                child: CircleAvatar(
                  radius: 26,
                  backgroundColor: Colors.white,
                  backgroundImage: foto != null ? MemoryImage(foto!) : null,
                  child: foto == null
                      ? const Icon(Icons.person, color: ungu)
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget judul(String teks) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
    child: Text(
      teks,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w800,
        color: gelap,
      ),
    ),
  );

  Widget kartuMeja(Meja meja) {
    final dipilih = mejaDipilih == meja.nomor;
    final warna = dipilih
        ? Colors.white
        : meja.terisi
        ? Colors.grey
        : gelap;

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: meja.terisi
          ? null
          : () => setState(() => mejaDipilih = meja.nomor),
      child: Ink(
        decoration: BoxDecoration(
          color: meja.terisi ? const Color(0xFFE2E8F0) : Colors.white,
          gradient: dipilih ? gradasi : null,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.table_restaurant,
              color: dipilih || meja.terisi ? warna : ungu,
            ),
            const SizedBox(height: 4),
            Text(
              'Meja ${meja.nomor}',
              style: TextStyle(color: warna, fontWeight: FontWeight.w700),
            ),
            Text(
              meja.terisi ? 'Terisi' : '${meja.kursi} kursi',
              style: TextStyle(color: warna, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget kartuMenu(Menu menu) {
    final jumlah = pesanan[menu] ?? 0;

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: jumlah > 0 ? ungu : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.network(
              menu.ikon,
              width: 64,
              height: 64,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                width: 64,
                height: 64,
                color: const Color(0xFFEDE9FE),
                child: const Icon(Icons.fastfood, color: ungu),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  menu.nama,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: gelap,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  rupiah(menu.harga),
                  style: const TextStyle(
                    color: ungu,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          if (jumlah > 0) ...[
            IconButton(
              onPressed: () => ubahJumlah(menu, -1),
              icon: const Icon(Icons.remove_circle_outline, color: ungu),
            ),
            Text(
              '$jumlah',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ],
          IconButton(
            onPressed: () => ubahJumlah(menu, 1),
            icon: const Icon(Icons.add_circle, color: ungu, size: 30),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final menuTampil = daftarMenu
        .where((m) => kategori == 'Semua' || m.kategori == kategori)
        .toList();
    final bisaLanjut = mejaDipilih != null && pesanan.isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FC),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          header(),
          judul('Pilih meja'),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            children: [for (final meja in daftarMeja) kartuMeja(meja)],
          ),
          judul('Daftar menu'),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
            child: Row(
              children: [
                for (final k in ['Semua', 'Makanan', 'Minuman', 'Camilan'])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(k),
                      selected: kategori == k,
                      showCheckmark: false,
                      shape: const StadiumBorder(),
                      selectedColor: ungu,
                      labelStyle: TextStyle(
                        color: kategori == k ? Colors.white : gelap,
                      ),
                      onSelected: (_) => setState(() => kategori = k),
                    ),
                  ),
              ],
            ),
          ),
          for (final menu in menuTampil) kartuMenu(menu),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: FilledButton(
            onPressed: bisaLanjut ? lanjut : null,
            style: FilledButton.styleFrom(
              backgroundColor: ungu,
              minimumSize: const Size.fromHeight(54),
            ),
            child: Text(
              bisaLanjut
                  ? 'Pesan sekarang ${rupiah(total)}'
                  : 'Pilih meja dan menu dulu',
            ),
          ),
        ),
      ),
    );
  }
}
