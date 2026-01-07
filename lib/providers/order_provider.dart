import 'package:flutter/material.dart';
import 'package:app_book/models/order.dart';
import 'package:app_book/models/cart.dart';
import 'package:app_book/services/order_service.dart';

class OrderProvider with ChangeNotifier {
  final OrderService _orderService = OrderService();

  List<Order> _orders = [];
  bool _isLoading = false;

  // Getters
  List<Order> get orders => _orders;
  bool get isLoading => _isLoading;

  // Tạo đơn hàng
  Future<Order?> createOrder({
    required int customerId,
    required double totalCost,
    required String paymentMethod,
    required List<CartItem> cartItems,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final order = await _orderService.createOrder(
        customerId: customerId,
        totalCost: totalCost,
        paymentMethod: paymentMethod,
        cartItems: cartItems,
      );

      _isLoading = false;
      notifyListeners();
      return order;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      print('Error creating order: $e');
      rethrow;
    }
  }

  // Load đơn hàng của customer
  Future<void> loadOrders(int customerId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _orders = await _orderService.getOrders(customerId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      print('Error loading orders: $e');
      rethrow;
    }
  }

  // Lấy chi tiết đơn hàng
  Future<List<OrderDetail>> getOrderDetails(int oderId) async {
    try {
      return await _orderService.getOrderDetails(oderId);
    } catch (e) {
      print('Error getting order details: $e');
      rethrow;
    }
  }

  // Hủy đơn hàng
  Future<void> cancelOrder(int customerId, int oderId) async {
    try {
      await _orderService.cancelOrder(oderId);
      await loadOrders(customerId);
    } catch (e) {
      print('Error canceling order: $e');
      rethrow;
    }
  }

  // Load tất cả đơn hàng (cho admin)
  Future<void> loadAllOrders() async {
    _isLoading = true;
    notifyListeners();

    try {
      _orders = await _orderService.getAllOrders();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      print('Error loading all orders: $e');
      rethrow;
    }
  }

  // Cập nhật trạng thái đơn hàng (cho admin)
  Future<void> updateOrderStatus(int oderId, int status) async {
    try {
      await _orderService.updateOrderStatus(oderId, status);
      await loadAllOrders();
    } catch (e) {
      print('Error updating order status: $e');
      rethrow;
    }
  }
}
