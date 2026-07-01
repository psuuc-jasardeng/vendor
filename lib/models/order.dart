enum OrderStatus { newOrder, outForDelivery, completed }

class Order {
  final String id;
  final String orderNumber;
  final String customerName;
  final String customerImagePath;
  final String time;
  final int itemCount;
  final double amount;
  final OrderStatus status;

  const Order({
    required this.id,
    required this.orderNumber,
    required this.customerName,
    this.customerImagePath = '',
    required this.time,
    required this.itemCount,
    required this.amount,
    this.status = OrderStatus.newOrder,
  });

  Order copyWith({
    String? id,
    String? orderNumber,
    String? customerName,
    String? customerImagePath,
    String? time,
    int? itemCount,
    double? amount,
    OrderStatus? status,
  }) {
    return Order(
      id: id ?? this.id,
      orderNumber: orderNumber ?? this.orderNumber,
      customerName: customerName ?? this.customerName,
      customerImagePath: customerImagePath ?? this.customerImagePath,
      time: time ?? this.time,
      itemCount: itemCount ?? this.itemCount,
      amount: amount ?? this.amount,
      status: status ?? this.status,
    );
  }
}