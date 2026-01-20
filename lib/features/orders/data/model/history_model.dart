import 'package:cloud_firestore/cloud_firestore.dart';
import 'order_status.dart';

class HistoryModel {
  final String id;
  final String username;
  final String complaint;
  final DateTime? scheduledTime;
  final OrderStatus status;

  HistoryModel({
    required this.id,
    required this.username,
    required this.complaint,
    this.scheduledTime,
    required this.status,
  });

  factory HistoryModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return HistoryModel(
      id: doc.id,
      username: data['userName'] ?? 'Tanpa Nama',
      complaint: data['complaint'] ?? '-',
      scheduledTime: (data['scheduledTime'] as Timestamp?)?.toDate(),
      status: OrderStatus.fromInt(data['status'] ?? 2),
    );
  }
}