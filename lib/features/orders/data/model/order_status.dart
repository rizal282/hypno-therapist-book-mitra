enum OrderStatus {
  pending(0),
  accepted(1),
  completed(2),
  cancelled(3);

  final int value;
  const OrderStatus(this.value);

  static OrderStatus fromInt(int value) {
    return OrderStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => OrderStatus.pending,
    );
  }
}