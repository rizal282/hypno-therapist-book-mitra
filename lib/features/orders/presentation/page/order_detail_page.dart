import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hypnotherapist_book_mitra/features/orders/data/model/order_model.dart';
import 'package:hypnotherapist_book_mitra/features/orders/presentation/bloc/order_bloc.dart';
import 'package:hypnotherapist_book_mitra/features/orders/presentation/page/chat_order_page.dart';

class OrderDetailPage extends StatelessWidget {
  final OrderModel order;
  final bool isRequest;

  const OrderDetailPage({
    super.key,
    required this.order,
    required this.isRequest,
  });

  @override
  Widget build(BuildContext context) {
    String scheduledTime = '-';
    if (order.scheduledTime != null) {
      final dt = order.scheduledTime!;
      scheduledTime =
          "${dt.day}/${dt.month}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}";
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Pesanan'),
        actions: [
          // Tampilkan icon chat hanya jika order sedang berjalan (bukan request baru)
          if (!isRequest)
            IconButton(
              icon: const Icon(Icons.chat),
              tooltip: 'Chat dengan Klien',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ChatOrderPage(
                      orderId: order.id,
                      clientName: order.username,
                    ),
                  ),
                );
              },
            ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailItem('Nama Klien', order.username),
              _buildDetailItem('Keluhan', order.complaint),
              _buildDetailItem('Jadwal', scheduledTime),
              _buildDetailItem('Alamat', order.address),
              const Spacer(),
              if (isRequest)
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: Colors.red,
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
                                    decoration: const InputDecoration(hintText: 'Masukkan alasan...'),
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
                                      context.read<OrderBloc>().add(RejectOrder(order.id, reasonController.text.trim()));
                                      Navigator.pop(dialogContext);
                                      Navigator.pop(context);
                                    }
                                  },
                                  child: const Text('Tolak', style: TextStyle(color: Colors.red)),
                                ),
                              ],
                            ),
                          );
                        },
                        child: const Text('Tolak', style: TextStyle(fontSize: 16, color: Colors.white)),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: Colors.teal,
                        ),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (dialogContext) => AlertDialog(
                              title: const Text('Konfirmasi Terima'),
                              content: const Text('Apakah Anda yakin ingin menerima pesanan ini?'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(dialogContext),
                                  child: const Text('Batal'),
                                ),
                                TextButton(
                                  onPressed: () {
                                    context.read<OrderBloc>().add(AcceptOrder(order.id));
                                    Navigator.pop(dialogContext);
                                    Navigator.pop(context);
                                  },
                                  child: const Text('Ya'),
                                ),
                              ],
                            ),
                          );
                        },
                        child: const Text('Terima', style: TextStyle(fontSize: 16, color: Colors.white)),
                      ),
                    ),
                  ],
                )
              else
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: Colors.orange,
                    ),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (dialogContext) => AlertDialog(
                          title: const Text('Konfirmasi Selesai'),
                          content: const Text('Apakah Anda yakin ingin menyelesaikan pesanan ini?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(dialogContext),
                              child: const Text('Batal'),
                            ),
                            TextButton(
                              onPressed: () {
                                context.read<OrderBloc>().add(CompleteOrder(order.id));
                                Navigator.pop(dialogContext);
                                Navigator.pop(context);
                              },
                              child: const Text('Ya'),
                            ),
                          ],
                        ),
                      );
                    },
                    child: const Text('Selesaikan Pesanan', style: TextStyle(fontSize: 16, color: Colors.white)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
