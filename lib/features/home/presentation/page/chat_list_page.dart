import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hypnotherapist_book_mitra/features/orders/data/model/order_model.dart';
import 'package:hypnotherapist_book_mitra/features/orders/presentation/bloc/order_bloc.dart';
import 'package:hypnotherapist_book_mitra/features/orders/presentation/page/chat_order_page.dart';

class ChatListPage extends StatelessWidget {
  const ChatListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat Berjalan'),
      ),
      body: BlocBuilder<OrderBloc, OrderState>(
        builder: (context, state) {
          if (state is OrderLoaded) {
            final ongoingOrders = state.ongoing;
            if (ongoingOrders.isEmpty) {
              return const Center(child: Text('Tidak ada pesanan berjalan'));
            }
            return ListView.builder(
              itemCount: ongoingOrders.length,
              itemBuilder: (context, index) {
                return _ChatTile(order: ongoingOrders[index]);
              },
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}

class _ChatTile extends StatelessWidget {
  final OrderModel order;

  const _ChatTile({required this.order});

  @override
  Widget build(BuildContext context) {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('bookings')
          .doc(order.id)
          .collection('messages')
          .orderBy('timestamp', descending: true)
          .limit(1)
          .snapshots(),
      builder: (context, snapshot) {
        String lastMessage = 'Belum ada pesan';
        
        if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
          final data = snapshot.data!.docs.first.data() as Map<String, dynamic>;
          lastMessage = data['text'] ?? '';
        }

        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('bookings')
              .doc(order.id)
              .collection('messages')
              .where('isRead', isEqualTo: false)
              .where('senderId', isNotEqualTo: currentUserId)
              .snapshots(),
          builder: (context, unreadSnapshot) {
            int unreadCount = 0;
            if (unreadSnapshot.hasData) {
              unreadCount = unreadSnapshot.data!.docs.length;
            }

            return ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.teal,
                child: Text(order.username.isNotEmpty ? order.username[0].toUpperCase() : '?'),
              ),
              title: Text(order.username, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(
                lastMessage, 
                maxLines: 1, 
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: unreadCount > 0 ? Colors.black87 : Colors.grey,
                  fontWeight: unreadCount > 0 ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              trailing: unreadCount > 0
                  ? Badge(
                      label: Text('$unreadCount'),
                      backgroundColor: Colors.red,
                    )
                  : null,
              onTap: () {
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
            );
          },
        );
      },
    );
  }
}