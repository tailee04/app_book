import 'package:app_book/config/supabase.dart';
import 'package:app_book/models/cart.dart';

class CartService {
  // Lấy giỏ hàng của customer
  Future<List<CartItem>> getCart(int customerId) async {
    try {
      final response = await supabase
          .from('cart')
          .select('*, book(*)')
          .eq('customer_id', customerId);

      return (response as List).map((json) => CartItem.fromJson(json)).toList();
    } catch (e) {
      print('Error get cart: $e');
      rethrow;
    }
  }

  // Thêm sách vào giỏ hàng
  Future<void> addToCart({
    required int customerId,
    required int bookId,
    int quantity = 1,
  }) async {
    try {
      // Kiểm tra xem sách đã có trong giỏ chưa
      final existing = await supabase
          .from('cart')
          .select()
          .eq('customer_id', customerId)
          .eq('book_id', bookId)
          .maybeSingle();

      if (existing != null) {
        // Nếu đã có, tăng số lượng
        final currentQuantity = existing['quantity'] as int;
        await supabase
            .from('cart')
            .update({'quantity': currentQuantity + quantity}).eq(
                'cart_id', existing['cart_id']);
      } else {
        // Nếu chưa có, thêm mới
        await supabase.from('cart').insert({
          'customer_id': customerId,
          'book_id': bookId,
          'quantity': quantity,
        });
      }
    } catch (e) {
      print('Error add to cart: $e');
      rethrow;
    }
  }

  // Cập nhật số lượng
  Future<void> updateQuantity({
    required int cartId,
    required int quantity,
  }) async {
    try {
      if (quantity <= 0) {
        // Nếu số lượng <= 0 thì xóa
        await deleteCartItem(cartId);
      } else {
        await supabase
            .from('cart')
            .update({'quantity': quantity}).eq('cart_id', cartId);
      }
    } catch (e) {
      print('Error update quantity: $e');
      rethrow;
    }
  }

  // Xóa item khỏi giỏ hàng
  Future<void> deleteCartItem(int cartId) async {
    try {
      await supabase.from('cart').delete().eq('cart_id', cartId);
    } catch (e) {
      print('Error delete cart item: $e');
      rethrow;
    }
  }

  // Xóa toàn bộ giỏ hàng
  Future<void> clearCart(int customerId) async {
    try {
      await supabase.from('cart').delete().eq('customer_id', customerId);
    } catch (e) {
      print('Error clear cart: $e');
      rethrow;
    }
  }

  // Đếm số item trong giỏ
  Future<int> getCartCount(int customerId) async {
    try {
      final response =
          await supabase.from('cart').select().eq('customer_id', customerId);

      return (response as List).length;
    } catch (e) {
      print('Error get cart count: $e');
      return 0;
    }
  }
}
