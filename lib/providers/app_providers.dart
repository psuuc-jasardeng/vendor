import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/order.dart';
import '../models/customer_request.dart';
import 'package:vendor/models/view_profile.dart';

// ─── Orders ───────────────────────────────────────────────────────────────────

final List<Order> _sampleOrders = [
  const Order(
    id: '1',
    orderNumber: '#1234',
    customerName: 'Jacob Dela Cruz',
    time: '5:30 AM',
    itemCount: 2,
    amount: 450.00,
    status: OrderStatus.newOrder,
  ),
  const Order(
    id: '2',
    orderNumber: '#1235',
    customerName: 'John Doe',
    time: '5:40 AM',
    itemCount: 1,
    amount: 10.00,
    status: OrderStatus.newOrder,
  ),
  const Order(
    id: '3',
    orderNumber: '#1236',
    customerName: 'Fred Moreno',
    time: '6:30 AM',
    itemCount: 2,
    amount: 100.00,
    status: OrderStatus.newOrder,
  ),
  const Order(
    id: '4',
    orderNumber: '#1237',
    customerName: 'Eliza Castrol',
    time: '7:30 AM',
    itemCount: 1,
    amount: 23.00,
    status: OrderStatus.newOrder,
  ),
  const Order(
    id: '5',
    orderNumber: '#1230',
    customerName: 'Maria Santos',
    time: '4:00 AM',
    itemCount: 3,
    amount: 320.00,
    status: OrderStatus.outForDelivery,
  ),
  const Order(
    id: '6',
    orderNumber: '#1228',
    customerName: 'Pedro Reyes',
    time: '3:30 AM',
    itemCount: 2,
    amount: 240.00,
    status: OrderStatus.outForDelivery,
  ),
  const Order(
    id: '7',
    orderNumber: '#1220',
    customerName: 'Ana Torres',
    time: '2:00 AM',
    itemCount: 4,
    amount: 560.00,
    status: OrderStatus.completed,
  ),
  const Order(
    id: '8',
    orderNumber: '#1219',
    customerName: 'Luis Ramos',
    time: '1:45 AM',
    itemCount: 1,
    amount: 80.00,
    status: OrderStatus.completed,
  ),
];

class OrdersNotifier extends StateNotifier<List<Order>> {
  OrdersNotifier() : super(_sampleOrders);

  void updateStatus(String orderId, OrderStatus newStatus) {
    state = [
      for (final o in state)
        if (o.id == orderId) o.copyWith(status: newStatus) else o,
    ];
  }
}

final ordersProvider = StateNotifierProvider<OrdersNotifier, List<Order>>(
  (ref) => OrdersNotifier(),
);

enum OrderTab { newOrders, outForDelivery, completed }

final orderTabProvider = StateProvider<OrderTab>((ref) => OrderTab.newOrders);

final filteredOrdersProvider = Provider<List<Order>>((ref) {
  final orders = ref.watch(ordersProvider);
  final tab = ref.watch(orderTabProvider);
  switch (tab) {
    case OrderTab.newOrders:
      return orders.where((o) => o.status == OrderStatus.newOrder).toList();
    case OrderTab.outForDelivery:
      return orders
          .where((o) => o.status == OrderStatus.outForDelivery)
          .toList();
    case OrderTab.completed:
      return orders.where((o) => o.status == OrderStatus.completed).toList();
  }
});

// ─── Customer Requests (Map) ──────────────────────────────────────────────────

final List<CustomerRequest> _sampleRequests = [
  const CustomerRequest(
    id: '1',
    name: 'Marjay Bantista',
    distanceKm: 0.2,
    time: '11:31 AM',
    lat: 0.01,
    lng: -0.005,
  ),
  const CustomerRequest(
    id: '2',
    name: 'Jovan Deduque',
    distanceKm: 0.1,
    time: '10:38 AM',
    lat: 0.005,
    lng: 0.01,
  ),
  const CustomerRequest(
    id: '3',
    name: 'Martile Sardes',
    distanceKm: 0.2,
    time: '9:00 AM',
    lat: -0.01,
    lng: 0.008,
  ),
];

class CustomerRequestsNotifier
    extends StateNotifier<List<CustomerRequest>> {
  CustomerRequestsNotifier() : super(_sampleRequests);

  void accept(String id) {
    state = state.where((r) => r.id != id).toList();
  }

  void decline(String id) {
    state = state.where((r) => r.id != id).toList();
  }
}

final customerRequestsProvider =
    StateNotifierProvider<CustomerRequestsNotifier, List<CustomerRequest>>(
  (ref) => CustomerRequestsNotifier(),
);

final showRequestsPanelProvider = StateProvider<bool>((ref) => false);

// ─── Vendor Profile ────────────────────────────────────────────────────────────

class ProfileNotifier extends StateNotifier<VendorProfile> {
  ProfileNotifier()
      : super(const VendorProfile(
          fullName: 'Krystel Joanna',
          email: 'krysteljoan@gmail.com',
          rating: 4.8,
          ratingCount: 122,
          followers: 500,
        ));

  void updateProfile({
    String? fullName,
    String? email,
    String? imagePath,
  }) {
    state = state.copyWith(
      fullName: fullName,
      email: email,
      imagePath: imagePath,
    );
  }
}

final profileProvider =
    StateNotifierProvider<ProfileNotifier, VendorProfile>(
  (ref) => ProfileNotifier(),
);

// ─── Bottom Nav ───────────────────────────────────────────────────────────────

final bottomNavIndexProvider = StateProvider<int>((ref) => 0);