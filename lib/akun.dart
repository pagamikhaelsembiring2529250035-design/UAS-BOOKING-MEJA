import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'paga/transaksi_Screen.dart';

class Akun {
  static const _keyDaftarAkun = 'daftar_akun';
  static const _keyAktifEmail = 'email';
  static Future<bool> daftar({
    required String nama,
    required String email,
    required String telepon,
    required String password,
  }) async {
    final p = await SharedPreferences.getInstance();
    final emailClean = email.trim().toLowerCase();

    final list = _ambilList(p);
    final sudahAda = list.any(
      (u) => (u['email'] as String).toLowerCase() == emailClean,
    );
    if (sudahAda) return false;

    list.add({
      'nama': nama.trim(),
      'email': emailClean,
      'telepon': telepon.trim(),
      'password': password,
      'foto': null,
    });

    await p.setString(_keyDaftarAkun, jsonEncode(list));
    return true;
  }
  static Future<bool> login(String email, String password) async {
    final p = await SharedPreferences.getInstance();
    final emailClean = email.trim().toLowerCase();
    final list = _ambilList(p);

    for (final u in list) {
      if ((u['email'] as String).toLowerCase() == emailClean &&
          u['password'] == password) {
        await p.setBool('sudahLogin', true);
        await p.setString('nama', u['nama'] ?? '');
        await p.setString(_keyAktifEmail, u['email'] ?? '');
        await p.setString('telepon', u['telepon'] ?? '');
        if (u['foto'] != null) {
          await p.setString('foto', u['foto']);
        } else {
          await p.remove('foto');
        }
        DataTransaksi.emailAktif = emailClean;
        return true;
      }
    }
    return false;
  }
  static Future<void> updateProfil({
    required String nama,
    required String email,
    required String telepon,
  }) async {
    final p = await SharedPreferences.getInstance();
    final emailAktif = (p.getString(_keyAktifEmail) ?? '').toLowerCase();
    final emailBaru = email.trim().toLowerCase();
    final list = _ambilList(p);

    for (final u in list) {
      if ((u['email'] as String).toLowerCase() == emailAktif) {
        u['nama'] = nama.trim();
        u['email'] = emailBaru;
        u['telepon'] = telepon.trim();
        break;
      }
    }

    await p.setString(_keyDaftarAkun, jsonEncode(list));
    await p.setString('nama', nama.trim());
    await p.setString(_keyAktifEmail, emailBaru);
    await p.setString('telepon', telepon.trim());
    DataTransaksi.emailAktif = emailBaru;
  }
  static Future<void> simpanFoto(String base64Foto) async {
    final p = await SharedPreferences.getInstance();
    final emailAktif = (p.getString(_keyAktifEmail) ?? '').toLowerCase();
    final list = _ambilList(p);

    for (final u in list) {
      if ((u['email'] as String).toLowerCase() == emailAktif) {
        u['foto'] = base64Foto;
        break;
      }
    }

    await p.setString(_keyDaftarAkun, jsonEncode(list));
    await p.setString('foto', base64Foto);
  }
  static Future<void> logout() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('sudahLogin', false);
    await p.remove('nama');
    await p.remove(_keyAktifEmail);
    await p.remove('telepon');
    await p.remove('foto');
    DataTransaksi.emailAktif = '';
  }

  static List _ambilList(SharedPreferences p) {
    final raw = p.getString(_keyDaftarAkun);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }
}
