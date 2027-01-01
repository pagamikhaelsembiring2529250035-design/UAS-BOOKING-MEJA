import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../home_page.dart';
import '../profile_page.dart';
import 'riwayat_Screen.dart';
import 'transaksi_Screen.dart';

class MainNavScreen extends StatefulWidget {
  final int initialIndex;
  final String nama;
  final String email;
  final String telepon;

  const MainNavScreen({
    super.key,
    this.initialIndex = 0,
    this.nama = '',
    this.email = '',
    this.telepon = '',
  });

  @override
  State<MainNavScreen> createState() => _MainNavScreenState();
}

class _MainNavScreenState extends State<MainNavScreen> {
  late int _selectedIndex;
  String _nama = '';
  String _email = '';
  String _telepon = '';

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
    _nama = widget.nama;
    _email = widget.email.isNotEmpty ? widget.email : DataTransaksi.emailAktif;
    _telepon = widget.telepon;
    if (_email.isNotEmpty) {
      DataTransaksi.emailAktif = _email.toLowerCase();
    }
    if (_nama.isEmpty) {
      _muatUser();
    }
  }

  Future<void> _muatUser() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    final emailPref = p.getString('email') ?? '';
    setState(() {
      _nama = p.getString('nama') ?? 'Nama Pengguna';
      _email = emailPref.isNotEmpty ? emailPref : _email;
      _telepon = p.getString('telepon') ?? '08xxxxxxxxxx';
      if (emailPref.isNotEmpty) {
        DataTransaksi.emailAktif = emailPref.toLowerCase();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomePage(
        nama: _nama,
        email: _email,
        telepon: _telepon,
        onBukaProfil: () => setState(() => _selectedIndex = 2),
      ),
      const RiwayatScreen(),
      ProfilePage(
        initialName: _nama,
        initialEmail: _email,
        initialPhone: _telepon,
      ),
    ];

    return Scaffold(
      body: screens[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) => setState(() => _selectedIndex = index),
          backgroundColor: Colors.white,
          selectedItemColor: DataTransaksi.primaryPurple,
          unselectedItemColor: const Color(0xFF94A3B8),
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w800),
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.restaurant_menu_rounded),
              label: 'Menu',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long_rounded),
              label: 'Riwayat',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_rounded),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}
