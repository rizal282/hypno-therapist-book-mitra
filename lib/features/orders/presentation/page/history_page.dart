import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hypnotherapist_book_mitra/features/orders/data/model/history_model.dart';
import 'package:hypnotherapist_book_mitra/features/orders/data/model/order_status.dart';
import 'package:hypnotherapist_book_mitra/features/orders/presentation/bloc/order_bloc.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  String _selectedFilter = 'Semua';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Terapi')),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                _buildFilterChip('Semua'),
                const SizedBox(width: 8),
                _buildFilterChip('Selesai'),
                const SizedBox(width: 8),
                _buildFilterChip('Dibatalkan'),
              ],
            ),
          ),
          Expanded(
            child: BlocBuilder<OrderBloc, OrderState>(
              builder: (context, state) {
                if (state is OrderLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is OrderFailure) {
                  return Center(child: Text(state.message));
                }

                final docs = (state is OrderLoaded)
                    ? state.history
                    : <HistoryModel>[];

                final filteredDocs = docs.where((history) {
                  if (_selectedFilter == 'Semua') return true;
                  if (_selectedFilter == 'Dibatalkan') {
                    return history.status == OrderStatus.cancelled;
                  }
                  return history.status != OrderStatus.cancelled;
                }).toList();

                if (filteredDocs.isEmpty) {
                  return const Center(
                    child: Text('Tidak ada riwayat sesuai filter'),
                  );
                }

                return ListView.builder(
                  itemCount: filteredDocs.length,
                  itemBuilder: (context, index) {
                    final history = filteredDocs[index];

                    String scheduledTime = '-';
                    if (history.scheduledTime != null) {
                      final dt = history.scheduledTime!;
                      scheduledTime = "${dt.day}/${dt.month}/${dt.year}";
                    }

                    final isCancelled = history.status == OrderStatus.cancelled;
                    final statusText = isCancelled ? 'Dibatalkan' : 'Selesai';
                    final statusColor = isCancelled ? Colors.red : Colors.green;
                    final statusIcon = isCancelled
                        ? Icons.cancel
                        : Icons.check_circle;

                    return Card(
                      margin: const EdgeInsets.all(8),
                      child: ListTile(
                        leading: Icon(statusIcon, color: statusColor),
                        title: Text(history.username),
                        subtitle: Text('$scheduledTime - ${history.complaint}'),
                        trailing: Text(
                          statusText,
                          style: TextStyle(
                            color: statusColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    return ChoiceChip(
      label: Text(label),
      selected: _selectedFilter == label,
      onSelected: (selected) {
        if (selected) {
          setState(() {
            _selectedFilter = label;
          });
        }
      },
    );
  }
}
