import 'package:flutter/material.dart';

class HelpPage extends StatefulWidget {
  const HelpPage({super.key});

  @override
  State<HelpPage> createState() => _HelpPageState();
}

class _HelpPageState extends State<HelpPage> {
  static const Color purple = Color(0xFF8061C9);
  static const List<_HelpQuestion> questions = [
    _HelpQuestion(
      question: 'Bagaimana cara login ke CanteenGo?',
      answer: 'Pilih Login Mahasiswa, kemudian masukkan email dan password akun yang telah terdaftar.',
    ),
    _HelpQuestion(
      question: 'Bagaimana cara memesan makanan?',
      answer: 'Pilih menu makanan atau minuman, tentukan jumlah pesanan, kemudian lanjutkan ke checkout.',
    ),
    _HelpQuestion(
      question: 'Bagaimana cara melakukan pembayaran?',
      answer: 'Pembayaran dilakukan di luar aplikasi, yaitu secara langsung di kantin atau melalui transfer maupun QRIS yang disediakan pengelola kantin.',
    ),
    _HelpQuestion(
      question: 'Bagaimana cara melihat status pesanan?',
      answer: 'Buka menu Riwayat Pesanan untuk melihat informasi dan status pesanan.',
    ),
    _HelpQuestion(
      question: 'Bagaimana jika pesanan mengalami kendala?',
      answer:
          'Hubungi pengelola kantin untuk mendapatkan bantuan terkait pesanan.',
    ),
  ];

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final filteredQuestions = questions.where((item) {
      final query = _searchQuery.trim().toLowerCase();
      return query.isEmpty ||
          item.question.toLowerCase().contains(query) ||
          item.answer.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'Pusat Bantuan',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 20),
        children: [
          Text(
            'Temukan jawaban atas pertanyaan seputar penggunaan CanteenGo.',
            style: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 13),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _searchQuery = value),
            decoration: InputDecoration(
              hintText: 'Cari pertanyaan atau bantuan...',
              hintStyle: TextStyle(
                color: colorScheme.onSurfaceVariant,
                fontSize: 13,
              ),
              prefixIcon: Icon(
                Icons.search_rounded,
                color: colorScheme.onSurfaceVariant,
                size: 20,
              ),
              suffixIcon: _searchQuery.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Hapus pencarian',
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Pertanyaan Umum',
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          if (filteredQuestions.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Text(
                'Tidak ada pertanyaan yang cocok. Coba kata kunci lain.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF66616B), fontSize: 13),
              ),
            )
          else
            ...filteredQuestions.map(
              (question) => _questionCard(context, question),
            ),
        ],
      ),
    );
  }

  Widget _questionCard(BuildContext context, _HelpQuestion item) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      color: colorScheme.surface,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(13),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.help_outline_rounded, color: purple, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item.question,
                    style: TextStyle(
                      color: colorScheme.onSurface,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: colorScheme.onSurfaceVariant,
                  size: 20,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              item.answer,
              style: TextStyle(
                color: colorScheme.onSurfaceVariant,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HelpQuestion {
  const _HelpQuestion({required this.question, required this.answer});

  final String question;
  final String answer;
}
