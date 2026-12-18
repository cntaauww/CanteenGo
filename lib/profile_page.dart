import 'package:flutter/material.dart';

import 'about_page.dart';
import 'help_page.dart';
import 'mahasiswa_login_page.dart';
import 'order_history_page.dart';
import 'staff_login_page.dart';
import 'services/auth_service.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  static const Color purple = Color(0xFF8061C9);
  static const Color background = Color(0xFFFCFCFC);

  Map<String, dynamic>? user;
  bool isLoading = true;
  bool isLoggingOut = false;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    try {
      final savedUser = await AuthService.instance.getSavedUser(
        role: 'mahasiswa',
      );

      if (!mounted) return;

      setState(() {
        user = savedUser;
        isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        user = null;
        isLoading = false;
      });
    }
  }

  String getUserName() {
    final name = user?['nama'] ?? user?['name'] ?? user?['nama_lengkap'];

    if (name == null || name.toString().trim().isEmpty) {
      return 'Mahasiswa';
    }

    return name.toString();
  }

  String getUserEmail() {
    return (user?['email'] ?? 'Email tidak tersedia').toString();
  }

  Future<void> openStudentLogin() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const MahasiswaLoginPage()),
    );

    if (!mounted) return;

    if (result == true) {
      await loadProfile();
    }
  }

  Future<void> openOrderHistory() async {
    final token = await AuthService.instance.getToken(role: 'mahasiswa');

    if (!mounted) return;

    if (token == null || token.isEmpty) {
      final loginResult = await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (_) => const MahasiswaLoginPage()),
      );

      if (loginResult != true || !mounted) return;

      await loadProfile();
      if (!mounted) return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const OrderHistoryPage()),
    );
  }

  Future<void> logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text('Kamu perlu login kembali untuk membuat pesanan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: purple),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    setState(() => isLoggingOut = true);

    try {
      await AuthService.instance.logout(role: 'mahasiswa');

      if (!mounted) return;

      setState(() {
        user = null;
        isLoggingOut = false;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Kamu berhasil logout.')));
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoggingOut = false);

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal logout: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = user != null;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text(
          'Profil CanteenGo',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color(0xFFFCFCFC),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: purple))
          : ListView(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 20),
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2E8FC),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.person_outline_rounded,
                        size: 32,
                        color: purple,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isLoggedIn ? getUserName() : 'Mahasiswa',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isLoggedIn
                            ? getUserEmail()
                            : 'Login untuk mengakses akunmu',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFF66616B),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Material(
                        color: const Color(0xFFE5D2F8),
                        borderRadius: BorderRadius.circular(20),
                        child: InkWell(
                          onTap: isLoggedIn ? null : openStudentLogin,
                          borderRadius: BorderRadius.circular(20),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            child: Text(
                              isLoggedIn ? 'Akun Mahasiswa' : 'Belum Login',
                              style: const TextStyle(
                                color: purple,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                if (!isLoggedIn)
                  _menuItem(
                    icon: Icons.login_rounded,
                    title: 'Login Mahasiswa',
                    subtitle: 'Khusus akun mahasiswa untuk memesan makanan.',
                    onTap: openStudentLogin,
                  )
                else
                  _menuItem(
                    icon: Icons.verified_user_rounded,
                    title: 'Akun Mahasiswa',
                    subtitle: getUserEmail(),
                    onTap: () {},
                  ),

                _menuItem(
                  icon: Icons.verified_user_outlined,
                  title: 'Login Pengelola & Admin',
                  subtitle:
                      'Khusus akun pengelola kantin dan administrator sistem.',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const StaffLoginPage()),
                    );
                  },
                ),

                _menuItem(
                  icon: Icons.receipt_long_rounded,
                  title: 'Riwayat Pesanan',
                  onTap: openOrderHistory,
                ),

                _menuItem(
                  icon: Icons.help_outline_rounded,
                  title: 'Bantuan',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const HelpPage()),
                    );
                  },
                ),

                _menuItem(
                  icon: Icons.info_outline_rounded,
                  title: 'Tentang Aplikasi',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AboutPage()),
                    );
                  },
                ),

                if (isLoggedIn) ...[
                  const SizedBox(height: 8),
                  _menuItem(
                    icon: Icons.logout_rounded,
                    title: isLoggingOut ? 'Sedang Logout...' : 'Logout',
                    subtitle: 'Keluar dari akun mahasiswa',
                    onTap: isLoggingOut ? () {} : logout,
                  ),
                ],

                const SizedBox(height: 8),

                const Center(
                  child: Text(
                    'CanteenGo • Pesan dengan praktis',
                    style: TextStyle(fontSize: 12, color: Color(0xFF9B90AE)),
                  ),
                ),
              ],
            ),
    );
  }

  static Widget _menuItem({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      color: const Color(0xFFFCFCFC),
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(13),
        side: const BorderSide(color: Color(0xFFE0E0E0)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        minLeadingWidth: 18,
        leading: Icon(icon, color: purple, size: 20),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.black87,
            fontSize: 15,
          ),
        ),
        subtitle: subtitle == null
            ? null
            : Text(
                subtitle,
                style: const TextStyle(color: Color(0xFF66616B), fontSize: 12),
              ),
        trailing: const Icon(
          Icons.chevron_right_rounded,
          color: Colors.black87,
          size: 20,
        ),
        onTap: onTap,
      ),
    );
  }
}
