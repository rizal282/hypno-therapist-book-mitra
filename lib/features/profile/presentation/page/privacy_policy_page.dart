import 'package:flutter/material.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kebijakan Privasi')),
      body: ListView(
        padding: const EdgeInsets.all(24.0),
        children: const [
          Text(
            'Kebijakan Privasi HypnoBook Mitra',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 4),
          Text(
            'Berlaku sejak 8 Agustus 2026',
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
          SizedBox(height: 24),

          _Section(
            title: 'Aplikasi Ini Bukan Layanan Medis',
            body:
                'Aplikasi Mitra hanya digunakan untuk menerima, mengelola, dan berkomunikasi '
                'terkait booking sesi konsultasi hipnoterapi dengan klien. Aplikasi ini tidak '
                'dimaksudkan untuk memberikan, mencatat, atau mendistribusikan diagnosis medis, '
                'resep obat, atau bentuk penyembuhan/pengobatan medis apa pun. Sebagai mitra '
                'terapis, Anda bertanggung jawab menjalankan layanan sesuai kompetensi dan kode '
                'etik profesi Anda di luar aplikasi ini.',
          ),
          _Section(
            title: 'Data yang Kami Kumpulkan',
            body:
                '• Data akun: nama, email, dan foto profil dari Google Sign-In.\n'
                '• Data profil terapis: nomor HP, alamat, spesialisasi, pengalaman, jadwal & jam praktik, deskripsi.\n'
                '• Data pesanan (booking) klien yang ditugaskan ke Anda: nama, nomor HP, alamat, dan keluhan/topik konsultasi klien.\n'
                '• Isi percakapan (chat) dengan klien terkait booking yang sedang berjalan.',
          ),
          _Section(
            title: 'Bagaimana Data Digunakan',
            body:
                'Data profil Anda ditampilkan ke klien agar mereka dapat memilih terapis. Data '
                'booking klien hanya digunakan untuk memproses dan berkomunikasi terkait sesi '
                'yang ditugaskan kepada Anda. Data keluhan klien tidak boleh digunakan atau '
                'disebarluaskan di luar konteks penjadwalan/konsultasi sesi tersebut.',
          ),
          _Section(
            title: 'Penyimpanan & Pembagian Data',
            body:
                'Semua data disimpan di Firebase (Google Cloud), yang bertindak sebagai '
                'penyedia layanan infrastruktur kami. Kami tidak menjual atau membagikan data '
                'pribadi Anda maupun data klien ke pihak ketiga lain untuk tujuan pemasaran.',
          ),
          _Section(
            title: 'Hak Anda',
            body:
                'Anda dapat melihat dan mengubah data profil Anda kapan saja melalui menu '
                '"Lengkapi Profil". Anda juga dapat menghapus akun beserta data profil Anda '
                'secara permanen melalui menu "Hapus Akun" di halaman ini. Setelah akun dihapus, '
                'riwayat pesanan yang pernah ditangani dapat tetap disimpan untuk kebutuhan '
                'administrasi, namun tidak lagi terhubung dengan akun aktif Anda.',
          ),
          _Section(
            title: 'Kontak',
            body:
                'Jika ada pertanyaan mengenai kebijakan privasi ini, silakan hubungi kami di '
                'rizalarya1@gmail.com.',
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final String body;

  const _Section({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(body, style: const TextStyle(fontSize: 14, height: 1.4)),
        ],
      ),
    );
  }
}
