

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hypnotherapist_book_mitra/features/orders/data/model/order_model.dart';
import 'package:hypnotherapist_book_mitra/features/orders/presentation/bloc/order_bloc.dart';
import 'package:hypnotherapist_book_mitra/features/orders/presentation/page/order_detail_page.dart';

class RequestPage extends StatelessWidget {
  const RequestPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Manajemen Pesanan'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Permintaan'),
              Tab(text: 'Berjalan'),
            ],
          ),
        ),
        body: BlocBuilder<OrderBloc, OrderState>(
          builder: (context, state) {
            if (state is OrderLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is OrderFailure) {
              return Center(child: Text(state.message));
            }

            final requests = (state is OrderLoaded) ? state.requests : <OrderModel>[];
            final ongoing = (state is OrderLoaded) ? state.ongoing : <OrderModel>[];

            return TabBarView(
              children: [
                _buildOrderList(context, requests, isRequest: true),
                _buildOrderList(context, ongoing, isRequest: false),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildOrderList(BuildContext context, List<OrderModel> docs, {required bool isRequest}) {
    if (docs.isEmpty) {
      return Center(child: Text(isRequest ? 'Tidak ada permintaan baru' : 'Tidak ada pesanan berjalan'));
    }

    return ListView.builder(
      itemCount: docs.length,
      itemBuilder: (context, index) {
        final order = docs[index];

        String scheduledTime = '-';
        if (order.scheduledTime != null) {
          final dt = order.scheduledTime!;
          scheduledTime =
              "${dt.day}/${dt.month}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}";
        }

        return Card(
          margin: const EdgeInsets.all(8),
          child: ListTile(
            leading: Icon(isRequest ? Icons.person_pin_circle : Icons.run_circle,
                color: isRequest ? Colors.teal : Colors.orange),
            title: Text(order.username, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Keluhan: ${order.complaint}'),
                Text('Jadwal: $scheduledTime'),
                Text('Alamat: ${order.address}', maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            ),
            isThreeLine: true,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => OrderDetailPage(order: order, isRequest: isRequest),
                ),
              );
            },
          ),
        );
      },
    );
  }
}