import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../data/menu_store.dart';

import '../data/order_store.dart';
import 'order_masuk_page.dart';

class PengelolaDashboardPage extends StatefulWidget {
  final String canteenId;

  const PengelolaDashboardPage({super.key, required this.canteenId});

  @override
  State<PengelolaDashboardPage> createState() => _PengelolaDashboardPageState();
}

class _PengelolaDashboardPageState extends State<PengelolaDashboardPage> {
  static const Color purple = Color(0xFF9B7DD4);

  static const Color darkPurple = Color(0xFF4A3B63);

  static const Color background = Color(0xFFFFF8FC);

  final MenuStore menuStore = MenuStore.instance;

  int selectedIndex = 0;

  int serverOrderCount = 0;

  // Filter untuk halaman pesanan.

  String selectedOrderFilter = 'Semua';

  String get canteenName {
    switch (widget.canteenId) {
      case 'minuman':
        return 'Kantin Minuman';

      case 'bakso':
        return 'Kantin Mi & Bakso';

      default:
        return 'Kantin Nasi';
    }
  }

  IconData get canteenIcon {
    switch (widget.canteenId) {
      case 'minuman':
        return Icons.local_cafe_rounded;

      case 'bakso':
        return Icons.ramen_dining_rounded;

      default:
        return Icons.rice_bowl_rounded;
    }
  }

  int get canteenNumber {
    switch (widget.canteenId) {
      case 'nasi':
        return 1;

      case 'bakso':
        return 2;

      case 'minuman':
        return 3;

      default:
        return 1;
    }
  }

  List<Map<String, dynamic>> get menus => menuStore
      .getMenus(widget.canteenId)
      .map((menu) => Map<String, dynamic>.from(menu))
      .toList();

  List<Map<String, dynamic>> get orders {
    return OrderStore.orders.where((order) {
      final number = int.tryParse(order['canteenNumber']?.toString() ?? '');

      return number == canteenNumber;
    }).toList();
  }

  @override
  void initState() {
    super.initState();

    menuStore.addListener(_onMenusChanged);
    menuStore.loadMenus(widget.canteenId);
  }

  void _onMenusChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    menuStore.removeListener(_onMenusChanged);

    super.dispose();
  }

  int get totalStock => menus.fold<int>(
    0,

    (total, menu) => total + ((menu['stock'] as int?) ?? 0),
  );

  int get availableMenus =>
      menus.where((menu) => menu['available'] == true).length;

  int _menuIndex(Map<String, dynamic> menu) {
    final currentMenus = menuStore.getMenus(widget.canteenId);

    return currentMenus.indexWhere((item) => item['name'] == menu['name']);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,

      appBar: AppBar(
        backgroundColor: Colors.white,

        elevation: 0,

        automaticallyImplyLeading: false,

        title: Row(
          children: [
            Icon(canteenIcon, color: purple, size: 30),

            const SizedBox(width: 10),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  const Text(
                    'CanteenGo',

                    style: TextStyle(
                      color: darkPurple,

                      fontWeight: FontWeight.bold,

                      fontSize: 20,
                    ),
                  ),

                  Text(
                    canteenName,

                    style: const TextStyle(color: Colors.black54, fontSize: 12),
                  ),
                ],
              ),
            ),

            IconButton(
              tooltip: 'Keluar',

              icon: const Icon(Icons.logout_rounded, color: darkPurple),

              onPressed: _confirmLogout,
            ),
          ],
        ),
      ),

      body: SafeArea(
        child: IndexedStack(
          index: selectedIndex,

          children: [
            _buildDashboard(),
            _buildMenuPage(),
            OrderMasukPage(
              canteenNumber: canteenNumber,
              embedded: true,
              onOrdersLoaded: (count) {
                if (mounted) {
                  setState(() => serverOrderCount = count);
                }
              },
            ),
          ],
        ),
      ),

      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,

        indicatorColor: const Color(0xFFE9DDF8),

        selectedIndex: selectedIndex,

        onDestinationSelected: (index) {
          setState(() => selectedIndex = index);
        },

        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),

            selectedIcon: Icon(Icons.dashboard_rounded, color: purple),

            label: 'Beranda',
          ),

          NavigationDestination(
            icon: Icon(Icons.restaurant_menu_rounded),

            selectedIcon: Icon(Icons.restaurant_menu_rounded, color: purple),

            label: 'Menu',
          ),

          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),

            selectedIcon: Icon(Icons.receipt_long_rounded, color: purple),

            label: 'Pesanan',
          ),
        ],
      ),
    );
  }

  Future<void> _confirmLogout() async {
    final confirm = await showDialog<bool>(
      context: context,

      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar dari akun?'),

        content: const Text('Kamu akan kembali ke halaman sebelumnya.'),

        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),

            child: const Text('Batal'),
          ),

          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),

            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      Navigator.pop(context);
    }
  }

  Widget _buildDashboard() {
    final currentMenus = menus;

    return ListView(
      padding: const EdgeInsets.all(20),

      children: [
        Container(
          padding: const EdgeInsets.all(22),

          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFAD8E8), Color(0xFFE9DDF8)],
            ),

            borderRadius: BorderRadius.circular(24),
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              const Text(
                'Halo, Pengelola! 💗',

                style: TextStyle(
                  fontSize: 23,

                  fontWeight: FontWeight.bold,

                  color: darkPurple,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Selamat datang di $canteenName. '
                'Kelola menu dan pesanan kantinmu '
                'dengan lebih mudah.',

                style: const TextStyle(color: darkPurple, height: 1.5),
              ),
            ],
          ),
        ),

        const SizedBox(height: 25),

        const Text(
          'Ringkasan Kantin',

          style: TextStyle(
            fontSize: 20,

            fontWeight: FontWeight.bold,

            color: darkPurple,
          ),
        ),

        const SizedBox(height: 15),

        Row(
          children: [
            Expanded(
              child: _summaryCard(
                'Total Menu',

                '${currentMenus.length}',

                Icons.restaurant_menu_rounded,

                const Color(0xFFE9DDF8),
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: _summaryCard(
                'Menu Aktif',

                '$availableMenus',

                Icons.check_circle_outline_rounded,

                const Color(0xFFFFE5EF),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: _summaryCard(
                'Total Stok',

                '$totalStock',

                Icons.inventory_2_outlined,

                const Color(0xFFFFE8D6),
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: _summaryCard(
                'Pesanan',

                '$serverOrderCount',

                Icons.receipt_long_rounded,

                const Color(0xFFE2F4E8),
              ),
            ),
          ],
        ),

        const SizedBox(height: 25),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,

          children: [
            const Text(
              'Menu Tersedia',

              style: TextStyle(
                fontSize: 19,

                fontWeight: FontWeight.bold,

                color: darkPurple,
              ),
            ),

            TextButton(
              onPressed: () => setState(() => selectedIndex = 1),

              child: const Text('Lihat Semua', style: TextStyle(color: purple)),
            ),
          ],
        ),

        if (currentMenus.isEmpty)
          const Text('Belum ada menu.')
        else
          ...currentMenus.take(3).map(_menuSummaryCard),
      ],
    );
  }

  Widget _summaryCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(20),

        border: Border.all(color: const Color(0xFFF0E5F5)),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Container(
            padding: const EdgeInsets.all(10),

            decoration: BoxDecoration(
              color: color,

              borderRadius: BorderRadius.circular(14),
            ),

            child: Icon(icon, color: darkPurple, size: 25),
          ),

          const SizedBox(height: 14),

          Text(
            value,

            style: const TextStyle(
              fontSize: 25,

              fontWeight: FontWeight.bold,

              color: darkPurple,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            title,

            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuPage() {
    final currentMenus = menus;

    return ListView(
      padding: const EdgeInsets.all(20),

      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Kelola Menu',

                style: TextStyle(
                  fontSize: 23,

                  fontWeight: FontWeight.bold,

                  color: darkPurple,
                ),
              ),
            ),

            ElevatedButton.icon(
              onPressed: _showAddMenuDialog,

              icon: const Icon(Icons.add_rounded),

              label: const Text('Tambah'),

              style: ElevatedButton.styleFrom(
                backgroundColor: purple,

                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        const Text(
          'Atur nama, harga, stok, dan ketersediaan menu.',

          style: TextStyle(color: Colors.black54),
        ),

        const SizedBox(height: 20),

        if (currentMenus.isEmpty)
          const Center(child: Text('Belum ada menu.'))
        else
          ...currentMenus.map(_menuManagementCard),
      ],
    );
  }

  Widget _menuSummaryCard(Map<String, dynamic> menu) {
    final stock = (menu['stock'] as int?) ?? 0;

    final price = (menu['price'] as num?)?.toInt() ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),

      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(18),

        border: Border.all(color: const Color(0xFFF0E5F5)),
      ),

      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: Color(0xFFE9DDF8),

            child: Icon(Icons.restaurant_rounded, color: darkPurple),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  menu['name'] as String? ?? 'Menu',

                  style: const TextStyle(
                    fontWeight: FontWeight.bold,

                    color: darkPurple,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  _formatRupiah(price),

                  style: const TextStyle(
                    color: Color(0xFFE85D9E),

                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          Text(
            'Stok $stock',

            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget _menuPhoto(
    String path, {
    required double width,
    required double height,
  }) {
    final iconSize = (width < height ? width : height) * 0.5;
    final fallback = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFE9DDF8),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(canteenIcon, color: darkPurple, size: iconSize),
    );

    Widget image = fallback;
    if (path.startsWith('http://') || path.startsWith('https://')) {
      image = Image.network(
        path,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => fallback,
      );
    } else if (path.isNotEmpty) {
      image = Image.asset(
        path,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => fallback,
      );
    }

    return ClipRRect(borderRadius: BorderRadius.circular(16), child: image);
  }

  Future<(XFile, Uint8List)?> _pickMenuPhoto() async {
    try {
      final photo = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1600,
      );
      if (photo == null) return null;

      final bytes = await photo.readAsBytes();
      if (bytes.length > 5 * 1024 * 1024) {
        _showMessage('Ukuran foto maksimal 5 MB.');
        return null;
      }

      return (photo, bytes);
    } on PlatformException catch (error) {
      _showMessage('Gagal membuka galeri: ${error.message ?? error.code}');
    } on Exception catch (error) {
      _showMessage(
        'Gagal memuat foto: '
        '${error.toString().replaceFirst('Exception: ', '')}',
      );
    }

    return null;
  }

  Widget _menuManagementCard(Map<String, dynamic> menu) {
    final available = menu['available'] == true;

    final stock = (menu['stock'] as int?) ?? 0;

    final price = (menu['price'] as num?)?.toInt() ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),

      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(20),

        border: Border.all(color: const Color(0xFFF0E5F5)),
      ),

      child: Column(
        children: [
          Row(
            children: [
              _menuPhoto(
                menu['image']?.toString() ?? '',
                width: 55,
                height: 55,
              ),

              const SizedBox(width: 13),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      menu['name'] as String? ?? 'Menu',

                      style: const TextStyle(
                        fontWeight: FontWeight.bold,

                        color: darkPurple,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(_formatRupiah(price)),

                    const SizedBox(height: 4),

                    if ((menu['description']?.toString() ?? '').isNotEmpty) ...[
                      Text(
                        menu['description'].toString(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.black54),
                      ),
                      const SizedBox(height: 4),
                    ],

                    Text('Stok: $stock'),
                  ],
                ),
              ),

              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') {
                    _showEditMenuDialog(menu);
                  } else if (value == 'delete') {
                    _confirmDeleteMenu(menu);
                  }
                },

                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'edit', child: Text('Edit menu')),

                  PopupMenuItem(value: 'delete', child: Text('Hapus menu')),
                ],
              ),
            ],
          ),

          const Divider(height: 24),

          Row(
            children: [
              Expanded(
                child: Text(
                  available ? 'Menu tersedia' : 'Menu tidak tersedia',

                  style: TextStyle(
                    color: available ? Colors.green : Colors.red,

                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              Switch(
                value: available,

                activeTrackColor: purple,

                onChanged: (value) async {
                  final index = _menuIndex(menu);

                  if (index != -1) {
                    try {
                      await menuStore.setAvailability(
                        widget.canteenId,
                        index,
                        value && stock > 0,
                      );
                    } catch (error) {
                      _showMessage(
                        'Gagal memperbarui ketersediaan: '
                        '${error.toString().replaceFirst('Exception: ', '')}',
                      );
                    }
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _showAddMenuDialog() async {
    final nameController = TextEditingController();
    final priceController = TextEditingController();
    final stockController = TextEditingController();
    final descriptionController = TextEditingController();
    XFile? selectedPhoto;
    Uint8List? selectedPhotoBytes;
    var isSaving = false;

    await showDialog<void>(
      context: context,

      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('Tambah Menu'),

          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,

              children: [
                if (selectedPhoto == null)
                  Container(
                    width: double.infinity,
                    height: 120,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE9DDF8),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.add_a_photo_outlined,
                      color: darkPurple,
                      size: 38,
                    ),
                  )
                else
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.memory(
                      selectedPhotoBytes!,
                      width: 240,
                      height: 120,
                      fit: BoxFit.cover,
                    ),
                  ),
                TextButton.icon(
                  onPressed: isSaving
                      ? null
                      : () async {
                          final selection = await _pickMenuPhoto();
                          if (selection == null || !dialogContext.mounted) {
                            return;
                          }

                          setDialogState(() {
                            selectedPhoto = selection.$1;
                            selectedPhotoBytes = selection.$2;
                          });
                        },
                  icon: const Icon(Icons.photo_library_outlined),
                  label: Text(
                    selectedPhoto == null ? 'Upload foto menu' : 'Ganti foto',
                  ),
                ),
                TextField(
                  controller: nameController,

                  decoration: const InputDecoration(labelText: 'Nama menu'),
                ),

                TextField(
                  controller: descriptionController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi menu',
                  ),
                ),

                TextField(
                  controller: priceController,

                  keyboardType: TextInputType.number,

                  decoration: const InputDecoration(
                    labelText: 'Harga (contoh: 13000)',
                  ),
                ),

                TextField(
                  controller: stockController,

                  keyboardType: TextInputType.number,

                  decoration: const InputDecoration(labelText: 'Jumlah stok'),
                ),
              ],
            ),
          ),

          actions: [
            TextButton(
              onPressed: isSaving ? null : () => Navigator.pop(dialogContext),

              child: const Text('Batal'),
            ),

            ElevatedButton(
              onPressed: () async {
                if (isSaving) return;

                final name = nameController.text.trim();

                final price = int.tryParse(priceController.text.trim());

                final stock = int.tryParse(stockController.text.trim());

                if (selectedPhoto == null ||
                    name.isEmpty ||
                    price == null ||
                    price <= 0 ||
                    stock == null ||
                    stock < 0) {
                  _showMessage('Periksa kembali data menu.');

                  return;
                }

                final duplicate = menus.any(
                  (item) =>
                      (item['name'] as String).toLowerCase() ==
                      name.toLowerCase(),
                );

                if (duplicate) {
                  _showMessage('Nama menu sudah ada di kantin ini.');

                  return;
                }

                isSaving = true;
                setDialogState(() {});

                try {
                  await menuStore.addMenu(widget.canteenId, {
                    'name': name,
                    'price': price,
                    'stock': stock,
                    'description': descriptionController.text.trim(),
                    'available': stock > 0,
                    'icon': '🍽️',
                    'image': '',
                  }, photo: selectedPhoto);

                  if (!mounted || !dialogContext.mounted) return;

                  Navigator.pop(dialogContext);
                  _showMessage('Menu berhasil ditambahkan.');
                } catch (error) {
                  _showMessage(
                    'Gagal menambahkan menu: '
                    '${error.toString().replaceFirst('Exception: ', '')}',
                  );

                  if (dialogContext.mounted) {
                    setDialogState(() => isSaving = false);
                  }
                }
              },

              child: isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Simpan'),
            ),
          ],
        ),
      ),
    );

    nameController.dispose();
    priceController.dispose();
    stockController.dispose();
    descriptionController.dispose();
  }

  Future<void> _showEditMenuDialog(Map<String, dynamic> menu) async {
    final nameController = TextEditingController(
      text: menu['name'] as String? ?? '',
    );

    final priceController = TextEditingController(
      text: '${menu['price'] ?? 0}',
    );

    final stockController = TextEditingController(
      text: '${menu['stock'] ?? 0}',
    );
    final descriptionController = TextEditingController(
      text: menu['description']?.toString() ?? '',
    );
    XFile? selectedPhoto;
    Uint8List? selectedPhotoBytes;
    var isSaving = false;

    await showDialog<void>(
      context: context,

      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('Edit Menu'),

          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (selectedPhotoBytes != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.memory(
                      selectedPhotoBytes!,
                      width: double.infinity,
                      height: 120,
                      fit: BoxFit.cover,
                    ),
                  )
                else
                  _menuPhoto(
                    menu['image']?.toString() ?? '',
                    width: 240,
                    height: 120,
                  ),
                TextButton.icon(
                  onPressed: isSaving
                      ? null
                      : () async {
                          final selection = await _pickMenuPhoto();
                          if (selection == null || !dialogContext.mounted) {
                            return;
                          }

                          setDialogState(() {
                            selectedPhoto = selection.$1;
                            selectedPhotoBytes = selection.$2;
                          });
                        },
                  icon: const Icon(Icons.photo_library_outlined),
                  label: Text(
                    selectedPhoto == null
                        ? 'Ganti foto menu'
                        : 'Pilih foto lain',
                  ),
                ),
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Nama menu'),
                ),
                TextField(
                  controller: descriptionController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi menu',
                  ),
                ),
                TextField(
                  controller: priceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Harga'),
                ),
                TextField(
                  controller: stockController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Jumlah stok'),
                ),
              ],
            ),
          ),

          actions: [
            TextButton(
              onPressed: isSaving ? null : () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: isSaving
                  ? null
                  : () async {
                      final name = nameController.text.trim();
                      final price = int.tryParse(priceController.text.trim());
                      final stock = int.tryParse(stockController.text.trim());

                      if (name.isEmpty ||
                          price == null ||
                          price <= 0 ||
                          stock == null ||
                          stock < 0) {
                        _showMessage('Data menu belum valid.');
                        return;
                      }

                      final duplicate = menus.any(
                        (item) =>
                            (item['name'] as String).toLowerCase() ==
                                name.toLowerCase() &&
                            item['name'] != menu['name'],
                      );

                      if (duplicate) {
                        _showMessage('Nama menu sudah digunakan.');
                        return;
                      }

                      final index = _menuIndex(menu);
                      if (index == -1) {
                        Navigator.pop(dialogContext);
                        _showMessage(
                          'Menu tidak ditemukan. Muat ulang halaman.',
                        );
                        return;
                      }

                      isSaving = true;
                      setDialogState(() {});

                      try {
                        await menuStore.updateMenu(widget.canteenId, index, {
                          ...menu,
                          'name': name,
                          'price': price,
                          'stock': stock,
                          'description': descriptionController.text.trim(),
                          'available': stock > 0 && menu['available'] == true,
                        }, photo: selectedPhoto);

                        if (!mounted || !dialogContext.mounted) return;

                        Navigator.pop(dialogContext);
                        _showMessage('Menu berhasil diperbarui.');
                      } catch (error) {
                        _showMessage(
                          'Gagal memperbarui menu: '
                          '${error.toString().replaceFirst('Exception: ', '')}',
                        );

                        if (dialogContext.mounted) {
                          setDialogState(() => isSaving = false);
                        }
                      }
                    },
              child: isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Simpan Perubahan'),
            ),
          ],
        ),
      ),
    );

    nameController.dispose();
    priceController.dispose();
    stockController.dispose();
    descriptionController.dispose();
  }

  Future<void> _confirmDeleteMenu(Map<String, dynamic> menu) async {
    final confirm = await showDialog<bool>(
      context: context,

      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Menu?'),

        content: Text('Yakin ingin menghapus ${menu['name']}?'),

        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),

            child: const Text('Batal'),
          ),

          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),

            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,

              foregroundColor: Colors.white,
            ),

            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final index = _menuIndex(menu);

      if (index != -1) {
        try {
          await menuStore.deleteMenu(widget.canteenId, index);
          _showMessage('Menu berhasil dihapus.');
        } catch (error) {
          _showMessage(
            'Gagal menghapus menu: '
            '${error.toString().replaceFirst('Exception: ', '')}',
          );
        }
      } else {
        _showMessage('Menu tidak ditemukan.');
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String _formatRupiah(int price) {
    return 'Rp${price.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => '.')}';
  }
}
