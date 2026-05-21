import 'package:flutter/material.dart';

class BantuanScreen extends StatelessWidget {
  const BantuanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEAF4F4),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2AACAC),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Bantuan',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF2AACAC),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                children: [
                  Icon(Icons.help_outline, color: Colors.white, size: 48),
                  SizedBox(height: 12),
                  Text(
                    'Pusat Bantuan SIDIAM',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Temukan jawaban atas pertanyaan kamu',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // FAQ Section
            const Text(
              'Pertanyaan Umum',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A1A1A),
              ),
            ),
            const SizedBox(height: 12),

            _FaqItem(
              question: 'Apa itu SIDIAM?',
              answer:
              'SIDIAM (Sistem Informasi Deteksi Intensitas Suara dan Monitoring) adalah aplikasi pemantauan kebisingan di Stasiun Pondok Cina secara real-time menggunakan sensor INMP441.',
            ),
            _FaqItem(
              question: 'Apa itu nilai dB?',
              answer:
              'Desibel (dB) adalah satuan untuk mengukur intensitas suara. Semakin tinggi nilai dB, semakin keras suara yang terdeteksi.',
            ),
            _FaqItem(
              question: 'Apa itu TWA?',
              answer:
              'TWA (Time-Weighted Average) adalah rata-rata paparan kebisingan selama 8 jam kerja. Nilai TWA digunakan untuk menilai apakah petugas stasiun terpapar kebisingan berbahaya.',
            ),
            _FaqItem(
              question: 'Berapa batas aman kebisingan?',
              answer:
              'Batas aman kebisingan adalah 85 dB. Jika nilai dB melebihi 85 dB, status akan berubah menjadi BERBAHAYA dan notifikasi akan dikirimkan.',
            ),
            _FaqItem(
              question: 'Bagaimana cara membaca grafik monitoring?',
              answer:
              'Grafik menampilkan nilai TWA per hari. Garis merah menunjukkan batas TINGGI (>85 dB), garis kuning menunjukkan batas SEDANG (55-85 dB), dan garis teal menunjukkan kondisi TENANG (<55 dB).',
            ),
            _FaqItem(
              question: 'Mengapa data tidak muncul di dashboard?',
              answer:
              'Pastikan sensor sudah aktif dan terhubung ke internet. Jika masalah berlanjut, hubungi administrator.',
            ),
            _FaqItem(
              question: 'Bagaimana cara ganti password?',
              answer:
              'Kamu bisa mengganti password melalui menu Setelan → Ganti Password, atau melalui halaman Login → Lupa Password.',
            ),

            const SizedBox(height: 20),

            // Kontak Section
            const Text(
              'Hubungi Kami',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A1A1A),
              ),
            ),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _KontakItem(
                    icon: Icons.email_outlined,
                    label: 'Email',
                    value: 'admin@sidiam.com',
                    color: const Color(0xFF2AACAC),
                  ),
                  const Divider(height: 24, color: Color(0xFFEEEEEE)),
                  _KontakItem(
                    icon: Icons.location_on_outlined,
                    label: 'Lokasi',
                    value: 'Stasiun Pondok Cina, Depok',
                    color: const Color(0xFF2AACAC),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Info versi
            Center(
              child: Text(
                '© 2026 KRL Library • SIDIAM v1.0.0',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade500,
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

// ── FAQ Item ──────────────────────────────────────────────────────────────────
class _FaqItem extends StatefulWidget {
  final String question;
  final String answer;

  const _FaqItem({required this.question, required this.answer});

  @override
  State<_FaqItem> createState() => _FaqItemState();
}

class _FaqItemState extends State<_FaqItem> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ExpansionTile(
        tilePadding:
        const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        childrenPadding:
        const EdgeInsets.fromLTRB(16, 0, 16, 16),
        leading: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: const Color(0xFF2AACAC).withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.question_mark,
              color: Color(0xFF2AACAC), size: 16),
        ),
        title: Text(
          widget.question,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1A1A1A),
          ),
        ),
        trailing: Icon(
          _isExpanded
              ? Icons.keyboard_arrow_up
              : Icons.keyboard_arrow_down,
          color: const Color(0xFF2AACAC),
        ),
        onExpansionChanged: (val) =>
            setState(() => _isExpanded = val),
        children: [
          Text(
            widget.answer,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.grey,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Kontak Item ───────────────────────────────────────────────────────────────
class _KontakItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _KontakItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style:
                const TextStyle(fontSize: 11, color: Colors.grey)),
            Text(value,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A1A1A))),
          ],
        ),
      ],
    );
  }
}