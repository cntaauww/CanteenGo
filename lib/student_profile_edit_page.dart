import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'services/auth_service.dart';

class StudentProfileEditPage extends StatefulWidget {
  const StudentProfileEditPage({
    super.key,
    required this.user,
    required this.profilePhotoUrl,
  });

  final Map<String, dynamic> user;
  final String? profilePhotoUrl;

  @override
  State<StudentProfileEditPage> createState() => _StudentProfileEditPageState();
}

class _StudentProfileEditPageState extends State<StudentProfileEditPage> {
  static const Color purple = Color(0xFF8061C9);

  late final TextEditingController nicknameController;
  final ImagePicker imagePicker = ImagePicker();

  XFile? selectedPhoto;
  Uint8List? selectedPhotoBytes;
  bool isSaving = false;

  String get initialNickname =>
      (widget.user['nickname'] ??
              widget.user['nama'] ??
              widget.user['name'] ??
              widget.user['nama_lengkap'] ??
              '')
          .toString()
          .trim();

  @override
  void initState() {
    super.initState();
    nicknameController = TextEditingController(text: initialNickname);
  }

  @override
  void dispose() {
    nicknameController.dispose();
    super.dispose();
  }

  Future<void> choosePhoto() async {
    try {
      final photo = await imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (photo == null) return;

      final bytes = await photo.readAsBytes();
      if (!mounted) return;

      setState(() {
        selectedPhoto = photo;
        selectedPhotoBytes = bytes;
      });
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Foto tidak dapat dipilih: $error'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Future<void> saveProfile() async {
    if (isSaving) return;

    final nickname = nicknameController.text.trim();
    if (nickname.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama panggilan tidak boleh kosong.')),
      );
      return;
    }

    final changedNickname = nickname == initialNickname ? null : nickname;
    if (changedNickname == null && selectedPhoto == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Belum ada perubahan untuk disimpan.')),
      );
      return;
    }

    setState(() => isSaving = true);

    try {
      final updatedUser = await AuthService.instance.updateStudentProfile(
        nickname: changedNickname,
        avatar: selectedPhoto,
      );
      if (!mounted) return;

      Navigator.pop(context, updatedUser);
    } catch (error) {
      if (!mounted) return;

      final message = error.toString().replaceFirst('Exception: ', '');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
      );
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'Edit Profil',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: InkWell(
              onTap: isSaving ? null : choosePhoto,
              customBorder: const CircleBorder(),
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 54,
                    backgroundColor: colorScheme.secondaryContainer,
                    backgroundImage:
                        selectedPhotoBytes == null &&
                            widget.profilePhotoUrl != null
                        ? NetworkImage(widget.profilePhotoUrl!)
                        : null,
                    child: selectedPhotoBytes != null
                        ? ClipOval(
                            child: Image.memory(
                              selectedPhotoBytes!,
                              width: 108,
                              height: 108,
                              fit: BoxFit.cover,
                            ),
                          )
                        : widget.profilePhotoUrl == null
                        ? const Icon(
                            Icons.person_outline_rounded,
                            size: 48,
                            color: purple,
                          )
                        : null,
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: const BoxDecoration(
                        color: purple,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.camera_alt_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: isSaving ? null : choosePhoto,
            icon: const Icon(Icons.photo_library_outlined),
            label: const Text('Pilih foto profil'),
            style: TextButton.styleFrom(foregroundColor: purple),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: nicknameController,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            maxLength: 80,
            onSubmitted: (_) => saveProfile(),
            decoration: InputDecoration(
              labelText: 'Nama panggilan',
              hintText: 'Contoh: Cinta',
              prefixIcon: const Icon(Icons.person_outline, color: purple),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Email: ${widget.user['email'] ?? 'Email tidak tersedia'}',
            style: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 13),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: isSaving ? null : saveProfile,
              style: ElevatedButton.styleFrom(
                backgroundColor: purple,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Simpan Perubahan',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
