import 'package:cloud_firestore/cloud_firestore.dart';
import 'order_status.dart';

class OrderModel {
  final String id;
  final String username;
  final String complaint;
  final String address;
  final DateTime? scheduledTime;
  final OrderStatus status;

  OrderModel({
    required this.id,
    required this.username,
    required this.complaint,
    required this.address,
    this.scheduledTime,
    required this.status,
  });

  factory OrderModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return OrderModel(
      id: doc.id,
      username: data['userName'] ?? 'Tanpa Nama',
      complaint: data['complaint'] ?? '-',
      address: data['address'] ?? '-',
      scheduledTime: (data['scheduledTime'] as Timestamp?)?.toDate(),
      status: OrderStatus.fromInt(data['status'] ?? 0),
    );
  }
}