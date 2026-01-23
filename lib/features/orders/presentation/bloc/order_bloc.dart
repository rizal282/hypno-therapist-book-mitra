

// --- Events ---
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hypnotherapist_book_mitra/features/orders/data/model/history_model.dart';
import 'package:hypnotherapist_book_mitra/features/orders/data/model/order_model.dart';
import 'package:hypnotherapist_book_mitra/features/orders/data/model/order_status.dart';

abstract class OrderEvent extends Equatable {
  @override
  List<Object> get props => [];
}

class LoadOrders extends OrderEvent {}

class UpdateOrders extends OrderEvent {
  final List<QueryDocumentSnapshot> bookings;
  UpdateOrders(this.bookings);
  @override
  List<Object> get props => [bookings];
}

class AcceptOrder extends OrderEvent {
  final String orderId;
  AcceptOrder(this.orderId);
  @override
  List<Object> get props => [orderId];
}

class CompleteOrder extends OrderEvent {
  final String orderId;
  CompleteOrder(this.orderId);
  @override
  List<Object> get props => [orderId];
}

class RejectOrder extends OrderEvent {
  final String orderId;
  final String reason;
  RejectOrder(this.orderId, this.reason);
  @override
  List<Object> get props => [orderId, reason];
}

// --- States ---
abstract class OrderState extends Equatable {
  @override
  List<Object> get props => [];
}

class OrderInitial extends OrderState {}
class OrderLoading extends OrderState {}
class OrderLoaded extends OrderState {
  final List<OrderModel> requests;
  final List<OrderModel> ongoing;
  final List<HistoryModel> history;

  OrderLoaded({required this.requests, required this.ongoing, required this.history});

  @override
  List<Object> get props => [requests, ongoing, history];
}
class OrderFailure extends OrderState {
  final String message;
  OrderFailure(this.message);
  @override
  List<Object> get props => [message];
}

// --- BLoC ---
class OrderBloc extends Bloc<OrderEvent, OrderState> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  StreamSubscription? _subscription;

  OrderBloc() : super(OrderInitial()) {
    on<LoadOrders>((event, emit) {
      emit(OrderLoading());
      
      final user = _auth.currentUser;
      if (user == null) {
        emit(OrderFailure('Sesi berakhir, silakan login kembali'));
        return;
      }

      _subscription?.cancel();
      _subscription = _firestore.collection('bookings')
          .where('therapistId', isEqualTo: user.uid)
          .snapshots().listen(
        (snapshot) {
          add(UpdateOrders(snapshot.docs));
        },
        onError: (error) {
          // Bisa emit OrderFailure jika perlu
        },
      );
    });

    on<UpdateOrders>((event, emit) {
      final requests = event.bookings
          .where((doc) => doc['status'] == OrderStatus.pending.value)
          .map((doc) => OrderModel.fromFirestore(doc))
          .toList();
      final ongoing = event.bookings
          .where((doc) => doc['status'] == OrderStatus.accepted.value)
          .map((doc) => OrderModel.fromFirestore(doc))
          .toList();
      final history = event.bookings
          .where((doc) => doc['status'] == OrderStatus.completed.value ||
              doc['status'] == OrderStatus.cancelled.value)
          .map((doc) => HistoryModel.fromFirestore(doc))
          .toList();
      emit(OrderLoaded(requests: requests, ongoing: ongoing, history: history));
    });

    on<AcceptOrder>((event, emit) async {
      try {
        await _firestore.collection('bookings').doc(event.orderId).update({
          'status': OrderStatus.accepted.value,
        });
      } catch (e) {
        // Handle error (misal tampilkan snackbar via listener di UI)
      }
    });

    on<CompleteOrder>((event, emit) async {
      try {
        await _firestore.collection('bookings').doc(event.orderId).update({
          'status': OrderStatus.completed.value,
        });
      } catch (e) {
        // Handle error
      }
    });

    on<RejectOrder>((event, emit) async {
      try {
        await _firestore.collection('bookings').doc(event.orderId).update({
          'status': OrderStatus.cancelled.value,
          'rejectionReason': event.reason,
        });
      } catch (e) {
        // Handle error
      }
    });
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}