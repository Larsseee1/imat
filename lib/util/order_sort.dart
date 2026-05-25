import 'package:api_test/model/imat/order.dart';

/// Newest orders first.
List<Order> ordersNewestFirst(List<Order> orders) {
  final sorted = List<Order>.from(orders);
  sorted.sort((a, b) => b.date.compareTo(a.date));
  return sorted;
}
