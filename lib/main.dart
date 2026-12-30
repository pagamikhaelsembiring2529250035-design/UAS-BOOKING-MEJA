import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'login_page.dart';
import 'paga/main_nav_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final p = await SharedPreferences.getInstance();
  final sudahLogin = p.getBool('sudahLogin') ?? false;

  runApp(
    MyApp(
      halamanAwal: sudahLogin
          ? MainNavScreen(
              nama: p.getString('nama') ?? '',
              email: p.getString('email') ?? '',
              telepon: p.getString('telepon') ?? '',
            )
          : const LoginPage(),
    ),
  );
}

class MyApp extends StatelessWidget {
  final Widget halamanAwal;
  const MyApp({super.key, required this.halamanAwal});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Fresh Food Resto',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF5B4BDB)),
      ),
      home: halamanAwal,
    );
  }
}
