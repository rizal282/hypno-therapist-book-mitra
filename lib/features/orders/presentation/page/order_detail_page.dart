import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hypnotherapist_book_mitra/features/orders/data/model/order_model.dart';
import 'package:hypnotherapist_book_mitra/features/orders/presentation/bloc/order_bloc.dart';
import 'package:hypnotherapist_book_mitra/features/orders/presentation/page/chat_order_page.dart';
import 'package:url_launcher/url_launcher.dart';

class OrderDetailPage extends StatelessWidget {
  final OrderModel order;
  final bool isRequest;

  const OrderDetailPage({
    super.key,
    required this.order,
    required this.isRequest,
  });

  void _launchWhatsApp(BuildContext context, String phone) async {
    // Format nomor: hilangkan karakter non-digit, ganti 0 di depan dengan 62
    String p = phone.replaceAll(RegExp(r'\D'), '');
    if (p.startsWith('0')) {
      p = '62${p.substring(1)}';
    }

    final url = Uri.parse('https://wa.me/$p');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Gagal membuka WhatsApp')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    String scheduledTime = '-';
    if (order.scheduledTime != null) {
      final dt = order.scheduledTime!;
      scheduledTime =
          "${dt.day}/${dt.month}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}";
    }

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Detail Pesanan'),
        centerTitle: true,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          // Tampilkan icon chat hanya jika order sedang berjalan (bukan request baru)
          if (!isRequest)
            IconButton(
              icon: const Icon(Icons.chat),
              tooltip: 'Chat dengan Klien',
              onPressed: () async {
                final user = FirebaseAuth.instance.currentUser;
                if (user != null) {
                  // Cek preferensi chat terapis
                  final doc = await FirebaseFirestore.instance
                      .collection('therapists')
                      .doc(user.uid)
                      .get();
                  final pref = doc.data()?['chatPreference'] ?? 'in_app';

                  if (pref == 'whatsapp') {
                    // Tampilkan loading dialog
                    if (context.mounted) {
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (dialogContext) => const Center(
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }

                    // Ambil nomor telepon klien dari booking
                    final bookingDoc = await FirebaseFirestore.instance
                        .collection('bookings')
                        .doc(order.id)
                        .get();

                    print('Booking Data: ${bookingDoc.data()}');

                    final clientPhone =
                        bookingDoc.data()?['phoneNumber'] as String?;

                    // Tutup loading dialog
                    if (context.mounted) {
                      Navigator.pop(context);
                    }

                    if (clientPhone != null && clientPhone.isNotEmpty) {
                      _launchWhatsApp(context, clientPhone);
                    } else {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Nomor telepon klien tidak tersedia'),
                          ),
                        );
                      }
                    }
                  } else {
                    if (context.mounted) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ChatOrderPage(
                            orderId: order.id,
                            clientName: order.username,
                          ),
                        ),
                      );
                    }
                  }
                }
              },
            ),
        ],
      ),
      body: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  _buildInfoCard(scheduledTime),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'Catatan: gunakan data ini hanya untuk konsultasi & penjadwalan sesi. '
                      'Jangan memberikan diagnosis medis atau resep obat melalui aplikasi ini.',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),
          _buildBottomButtons(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(bottom: 30, top: 10),
      decoration: const BoxDecoration(
        color: Colors.teal,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        children: [
          FutureBuilder<DocumentSnapshot>(
            future: FirebaseFirestore.instance
                .collection('bookings')
                .doc(order.id)
                .get(),
            builder: (context, snapshot) {
              String? photoUrl;
              if (snapshot.hasData && snapshot.data != null) {
                final data = snapshot.data!.data() as Map<String, dynamic>?;
                photoUrl = data?['photoUrl'];
              }
              return CircleAvatar(
                radius: 50,
                backgroundColor: Colors.white,
                child: CircleAvatar(
                  radius: 47,
                  backgroundColor: Colors.grey[200],
                  backgroundImage:
                      photoUrl != null && photoUrl.isNotEmpty
                          ? NetworkImage(photoUrl)
                          : null,
                  child: photoUrl == null || photoUrl.isEmpty
                      ? const Icon(Icons.person, size: 50, color: Colors.grey)
                      : null,
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          Text(
            order.username,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String scheduledTime) {
    return Card(
      elevation: 4,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            _buildDetailRow(
              Icons.medical_services_outlined,
              'Keluhan',
              order.complaint,
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12.0),
              child: Divider(),
            ),
            _buildDetailRow(
              Icons.calendar_today_outlined,
              'Jadwal',
              scheduledTime,
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12.0),
              child: Divider(),
            ),
            _buildDetailRow(
              Icons.location_on_outlined,
              'Alamat',
              order.address,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.teal.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Colors.teal, size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 13, color: Colors.grey),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomButtons(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: isRequest
            ? Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: Colors.red[50],
                        foregroundColor: Colors.red,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(color: Colors.red),
                        ),
                      ),
                      onPressed: () {
                        final reasonController = TextEditingController();
                        showDialog(
                          context: context,
                          builder: (dialogContext) => AlertDialog(
                            title: const Text('Tolak Pesanan'),
                            content: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Alasan penolakan:'),
                                TextField(
                                  controller: reasonController,
                                  decoration: const InputDecoration(
                                    hintText: 'Masukkan alasan...',
                                  ),
                                ),
                              ],
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(dialogContext),
                                child: const Text('Batal'),
                              ),
                              TextButton(
                                onPressed: () {
                                  if (reasonController.text.trim().isNotEmpty) {
                                    context.read<OrderBloc>().add(
                                      RejectOrder(
                                        order.id,
                                        reasonController.text.trim(),
                                      ),
                                    );
                                    Navigator.pop(dialogContext);
                                    Navigator.pop(context);
                                  }
                                },
                                child: const Text(
                                  'Tolak',
                                  style: TextStyle(color: Colors.red),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                      child: const Text(
                        'Tolak',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: Colors.teal,
                        foregroundColor: Colors.white,
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (dialogContext) => AlertDialog(
                            title: const Text('Konfirmasi Terima'),
                            content: const Text(
                              'Apakah Anda yakin ingin menerima pesanan ini?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(dialogContext),
                                child: const Text('Batal'),
                              ),
                              TextButton(
                                onPressed: () {
                                  context.read<OrderBloc>().add(
                                    AcceptOrder(order.id),
                                  );
                                  Navigator.pop(dialogContext);
                                  Navigator.pop(context);
                                },
                                child: const Text('Ya'),
                              ),
                            ],
                          ),
                        );
                      },
                      child: const Text(
                        'Terima',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              )
            : SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (dialogContext) => AlertDialog(
                        title: const Text('Konfirmasi Selesai'),
                        content: const Text(
                          'Apakah Anda yakin ingin menyelesaikan pesanan ini?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(dialogContext),
                            child: const Text('Batal'),
                          ),
                          TextButton(
                            onPressed: () {
                              context.read<OrderBloc>().add(
                                CompleteOrder(order.id),
                              );
                              Navigator.pop(dialogContext);
                              Navigator.pop(context);
                            },
                            child: const Text('Ya'),
                          ),
                        ],
                      ),
                    );
                  },
                  child: const Text(
                    'Selesaikan Pesanan',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
      ),
    );
  }
}
