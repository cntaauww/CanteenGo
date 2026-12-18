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
    final filteredQuestions = questions.where((item) {
      final query = _searchQuery.trim().toLowerCase();
      return query.isEmpty ||
          item.question.toLowerCase().contains(query) ||
          item.answer.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFFCFCFC),
      appBar: AppBar(
        title: const Text(
          'Pusat Bantuan',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color(0xFFFCFCFC),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 20),
        children: [
          const Text(
            'Temukan jawaban atas pertanyaan seputar penggunaan CanteenGo.',
            style: TextStyle(color: Color(0xFF66616B), fontSize: 13),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _searchQuery = value),
            decoration: InputDecoration(
              hintText: 'Cari pertanyaan atau bantuan...',
              hintStyle: const TextStyle(
                color: Color(0xFF77727A),
                fontSize: 13,
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: Color(0xFF66616B),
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
          const Text(
            'Pertanyaan Umum',
            style: TextStyle(
              color: Colors.black87,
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
            ...filteredQuestions.map(_questionCard),
        ],
      ),
    );
  }

  Widget _questionCard(_HelpQuestion item) {
    return Card(
      color: const Color(0xFFFCFCFC),
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(13),
        side: const BorderSide(color: Color(0xFFE0E0E0)),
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
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Color(0xFF66616B),
                  size: 20,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              item.answer,
              style: const TextStyle(
                color: Color(0xFF66616B),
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
