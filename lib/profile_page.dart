import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'akun.dart';
import 'login_page.dart';
import 'paga/transaksi_Screen.dart';

class ProfilePage extends StatefulWidget {
  final String initialName;
  final String initialEmail;
  final String initialPhone;

  const ProfilePage({
    super.key,
    this.initialName = '',
    this.initialEmail = '',
    this.initialPhone = '',
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  Uint8List? _foto;

  @override
  void initState() {
    super.initState();
    _muatFoto();
    Future<void> _muatData() async {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      setState(() {
        _nameController.text = prefs.getString('nama') ?? widget.initialName;
        _emailController.text = prefs.getString('email') ?? widget.initialEmail;
        _phoneController.text =
            prefs.getString('telepon') ?? widget.initialPhone;
      });
    }

    _nameController = TextEditingController(text: widget.initialName);
    _emailController = TextEditingController(text: widget.initialEmail);
    _phoneController = TextEditingController(text: widget.initialPhone);
    _muatData();
  }

  Future<void> _muatFoto() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('foto');
    if (data == null || !mounted) return;
    setState(() => _foto = base64Decode(data));
  }

  Future<void> _ambilFoto(ImageSource sumber) async {
    final file = await ImagePicker().pickImage(
      source: sumber,
      maxWidth: 512,
      imageQuality: 80,
    );
    if (file == null) return;

    final bytes = await file.readAsBytes();
    await Akun.simpanFoto(base64Encode(bytes));
    if (!mounted) return;
    setState(() => _foto = bytes);
  }

  void _pilihSumber() {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Galeri'),
              onTap: () {
                Navigator.pop(sheetContext);
                _ambilFoto(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Kamera'),
              onTap: () {
                Navigator.pop(sheetContext);
                _ambilFoto(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  String get _initialLetter {
    final text = _nameController.text.trim();
    if (text.isEmpty) return 'A';
    return text[0].toUpperCase();
  }

  Future<void> _handleSave() async {
    await Akun.updateProfil(
      nama: _nameController.text,
      email: _emailController.text,
      telepon: _phoneController.text,
    );
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Data profil berhasil disimpan!'),
        backgroundColor: const Color(0xFF4F46E5),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _editData(
    String judul,
    TextEditingController controller, [
    TextInputType keyboard = TextInputType.text,
  ]) async {
    var isi = controller.text;

    final hasil = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Edit $judul'),
        content: TextFormField(
          initialValue: isi,
          autofocus: true,
          keyboardType: keyboard,
          onChanged: (v) => isi = v,
          decoration: InputDecoration(
            labelText: judul,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, isi.trim()),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (!mounted || hasil == null || hasil.isEmpty) return;
    controller.text = hasil;
    await _handleSave(); // langsung tersimpan
  }

  Future<void> _handleLogout() async {
    await Akun.logout();
    DataTransaksi.daftarRiwayat.clear();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FC),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: Column(
              children: [
                _buildHeader(),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 24,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GestureDetector(
                            onTap: _pilihSumber,
                            child: Stack(
                              children: [
                                CircleAvatar(
                                  radius: 42,
                                  backgroundColor: const Color(0xFFDDDBF8),
                                  backgroundImage: _foto != null
                                      ? MemoryImage(_foto!)
                                      : null,
                                  child: _foto == null
                                      ? Text(
                                          _initialLetter,
                                          style: const TextStyle(
                                            fontSize: 34,
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFF4F46E5),
                                          ),
                                        )
                                      : null,
                                ),
                                const Positioned(
                                  right: 0,
                                  bottom: 0,
                                  child: CircleAvatar(
                                    radius: 14,
                                    backgroundColor: Color(0xFF4F46E5),
                                    child: Icon(
                                      Icons.camera_alt,
                                      size: 16,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),

                          _buildLabel('Nama'),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _nameController,
                            readOnly: true,
                            onTap: () => _editData('Nama', _nameController),
                            decoration: _inputDecoration(
                              hint: 'Nama Pengguna',
                              icon: Icons.person_outline,
                            ).copyWith(suffixIcon: const Icon(Icons.edit)),
                          ),
                          const SizedBox(height: 18),

                          _buildLabel('Email'),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _emailController,
                            readOnly: true,
                            onTap: () => _editData(
                              'Email',
                              _emailController,
                              TextInputType.emailAddress,
                            ),
                            decoration: _inputDecoration(
                              hint: 'Email Pengguna',
                              icon: Icons.email,
                            ).copyWith(suffixIcon: const Icon(Icons.edit)),
                          ),
                          const SizedBox(height: 18),

                          _buildLabel('No. HP'),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _phoneController,
                            readOnly: true,
                            onTap: () => _editData(
                              'No. HP',
                              _phoneController,
                              TextInputType.phone,
                            ),
                            decoration: _inputDecoration(
                              hint: 'No. HP',
                              icon: Icons.phone,
                            ).copyWith(suffixIcon: const Icon(Icons.edit)),
                          ),
                          const SizedBox(height: 30),

                          SizedBox(
                            width: double.infinity,
                            height: 54,
                            child: OutlinedButton(
                              onPressed: _handleLogout,
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(
                                  color: Color(0xFF5B4BDB),
                                  width: 1.8,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                backgroundColor: Colors.white,
                              ),
                              child: const Text(
                                'Sign Out',
                                style: TextStyle(
                                  color: Color(0xFF4A3FC1),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF2563EB), Color(0xFF7C3AED)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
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
            top: -50,
            right: -40,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.12),
              ),
            ),
          ),
          Positioned(
            bottom: 12,
            right: 40,
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.22),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 30),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Profil Saya',
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Kelola data akun',
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: Color(0xFF1E293B),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
      prefixIcon: Icon(icon, color: const Color(0xFF5B4BDB), size: 22),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1), width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFF5B4BDB), width: 1.8),
      ),
    );
  }
}
