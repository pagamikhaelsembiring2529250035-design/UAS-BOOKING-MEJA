import 'package:shared_preferences/shared_preferences.dart';

class Akun {
  static Future<void> simpan(
      String nama, String email, String telepon, String password) async {
    final p = await SharedPreferences.getInstance();
    await p.setString('nama', nama);
    await p.setString('email', email);
    await p.setString('telepon', telepon);
    await p.setString('password', password);
    await p.setBool('sudahLogin', true);
  }

  static Future<bool> login(String email, String password) async {
    final p = await SharedPreferences.getInstance();
    final cocok = email == p.getString('email') &&
        password == p.getString('password');
    if (cocok) await p.setBool('sudahLogin', true);
    return cocok;
  }

  static Future<void> logout() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('sudahLogin', false);
  }
}