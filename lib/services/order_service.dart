import 'package:app_book/config/supabase.dart';
import 'package:app_book/models/order.dart';
import 'package:app_book/models/cart.dart';

class OrderService {
  // Tạo đơn hàng mới
  Future<Order> createOrder({
    required int customerId,
    required double totalCost,
    required String paymentMethod,
    required List<CartItem> cartItems,
  }) async {
    try {
      // 1. Tạo order
      final orderResponse = await supabase
          .from('oder')
          .insert({
            'customer_id': customerId,
            'cost': totalCost,
            'payment_method': paymentMethod,
            'status': 1, // Đang xử lý
            'oder_date': DateTime.now().toIso8601String(),
          })
          .select()
          .single();

      final order = Order.fromJson(orderResponse);

      // 2. Thêm chi tiết đơn hàng vào bảng contain
      final containItems = cartItems
          .map((item) => {
                'oder_id': order.oderId,
                'book_id': item.bookId,
                'quantity': item.quantity,
              })
          .toList();

      await supabase.from('contain').insert(containItems);

      // 3. Cập nhật số lượng tồn kho sách
      for (var item in cartItems) {
        if (item.book != null) {
          final newQuantity = item.book!.quantity - item.quantity;
          await supabase
              .from('book')
              .update({'quantity': newQuantity}).eq('book_id', item.bookId);
        }
      }

      // 4. Xóa giỏ hàng
      await supabase.from('cart').delete().eq('customer_id', customerId);

      return order;
    } catch (e) {
      print('Error create order: $e');
      rethrow;
    }
  }

  // Lấy danh sách đơn hàng của customer
  Future<List<Order>> getOrders(int customerId) async {
    try {
      final response = await supabase
          .from('oder')
          .select()
          .eq('customer_id', customerId)
          .order('oder_date', ascending: false);

      return (response as List).map((json) => Order.fromJson(json)).toList();
    } catch (e) {
      print('Error get orders: $e');
      rethrow;
    }
  }

  // Lấy chi tiết đơn hàng
  Future<List<OrderDetail>> getOrderDetails(int oderId) async {
    try {
      final response = await supabase
          .from('contain')
          .select('*, book(*)')
          .eq('oder_id', oderId);

      return (response as List)
          .map((json) => OrderDetail.fromJson(json))
          .toList();
    } catch (e) {
      print('Error get order details: $e');
      rethrow;
    }
  }

  // Hủy đơn hàng (chỉ được hủy khi status = 1)
  Future<void> cancelOrder(int oderId) async {
    try {
      // Lấy thông tin đơn hàng
      final orderResponse =
          await supabase.from('oder').select().eq('oder_id', oderId).single();

      final order = Order.fromJson(orderResponse);

      if (order.status != 1) {
        throw Exception('Chỉ có thể hủy đơn hàng đang xử lý');
      }

      // Lấy chi tiết đơn hàng để hoàn lại số lượng
      final details = await getOrderDetails(oderId);

      // Hoàn lại số lượng tồn kho
      for (var detail in details) {
        if (detail.book != null) {
          final currentQuantity = detail.book!['quantity'] as int;
          final newQuantity = currentQuantity + detail.quantity;
          await supabase
              .from('book')
              .update({'quantity': newQuantity}).eq('book_id', detail.bookId);
        }
      }

      // Cập nhật trạng thái đơn hàng
      await supabase.from('oder').update({'status': 0}) // 0 = Đã hủy
          .eq('oder_id', oderId);
    } catch (e) {
      print('Error cancel order: $e');
      rethrow;
    }
  }

  // Lấy tất cả đơn hàng (cho admin)
  Future<List<Order>> getAllOrders() async {
    try {
      final response = await supabase
          .from('oder')
          .select()
          .order('oder_date', ascending: false);

      return (response as List).map((json) => Order.fromJson(json)).toList();
    } catch (e) {
      print('Error get all orders: $e');
      rethrow;
    }
  }

  // Cập nhật trạng thái đơn hàng (cho admin)
  Future<void> updateOrderStatus(int oderId, int status) async {
    try {
      await supabase
          .from('oder')
          .update({'status': status}).eq('oder_id', oderId);
    } catch (e) {
      print('Error update order status: $e');
      rethrow;
    }
  }
}
