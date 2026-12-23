import 'package:flutter/material.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  static const Color purple = Color(0xFF8061C9);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'Tentang Aplikasi',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 20),
        children: [
          const SizedBox(height: 8),
          Center(
            child: Column(
              children: [
                Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    color: colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.shopping_bag_outlined,
                    color: purple,
                    size: 30,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'CanteenGo',
                  style: TextStyle(
                    color: purple,
                    fontSize: 23,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Versi 1.0.0',
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Pesan Makanan, Tanpa Antre!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Solusi pemesanan makanan dan minuman kantin kampus yang mudah, cepat, dan praktis.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 18),
            child: Divider(color: colorScheme.outlineVariant),
          ),
          Text(
            'Tentang CanteenGo',
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'CanteenGo merupakan aplikasi pemesanan makanan dan minuman di lingkungan kantin kampus yang dirancang untuk memudahkan mahasiswa melakukan pemesanan tanpa harus mengantre secara langsung.',
            style: TextStyle(
              color: colorScheme.onSurfaceVariant,
              fontSize: 13,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Fitur Utama',
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          const _FeatureItem(
            icon: Icons.restaurant_menu_rounded,
            title: 'Pemesanan Menu',
            description: 'Memilih makanan dan minuman dari kantin.',
          ),
          const _FeatureItem(
            icon: Icons.receipt_long_outlined,
            title: 'Riwayat Pesanan',
            description: 'Melihat informasi pesanan sebelumnya.',
          ),
          const _FeatureItem(
            icon: Icons.storefront_outlined,
            title: 'Pengelolaan Kantin',
            description: 'Membantu pengelola mengatur menu, stok, dan pesanan.',
          ),
          const _FeatureItem(
            icon: Icons.verified_user_outlined,
            title: 'Administrasi Sistem',
            description: 'Mendukung pengelolaan dan administrasi aplikasi.',
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 12),
            child: Divider(color: colorScheme.outlineVariant),
          ),
          Center(
            child: Text(
              'CanteenGo © ${DateTime.now().year}',
              style: TextStyle(
                color: colorScheme.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureItem extends StatelessWidget {
  const _FeatureItem({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, color: AboutPage.purple, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
