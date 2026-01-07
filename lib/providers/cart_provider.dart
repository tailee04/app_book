import 'package:flutter/material.dart';
import 'package:app_book/models/cart.dart';
import 'package:app_book/services/cart_service.dart';

class CartProvider with ChangeNotifier {
  final CartService _cartService = CartService();

  List<CartItem> _cartItems = [];
  bool _isLoading = false;
  int _cartCount = 0;

  // Getters
  List<CartItem> get cartItems => _cartItems;
  bool get isLoading => _isLoading;
  int get cartCount => _cartCount;
  bool get isEmpty => _cartItems.isEmpty;

  // Tính tổng tiền
  double get totalPrice {
    return _cartItems.fold(0, (sum, item) => sum + item.totalPrice);
  }

  // Format tổng tiền
  String get formattedTotalPrice {
    return '${totalPrice.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        )}đ';
  }

  // Load giỏ hàng
  Future<void> loadCart(int customerId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _cartItems = await _cartService.getCart(customerId);
      _cartCount = _cartItems.length;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      print('Error loading cart: $e');
      rethrow;
    }
  }

  // Thêm vào giỏ hàng
  Future<void> addToCart({
    required int customerId,
    required int bookId,
    int quantity = 1,
  }) async {
    try {
      await _cartService.addToCart(
        customerId: customerId,
        bookId: bookId,
        quantity: quantity,
      );
      await loadCart(customerId);
    } catch (e) {
      print('Error adding to cart: $e');
      rethrow;
    }
  }

  // Cập nhật số lượng
  Future<void> updateQuantity({
    required int customerId,
    required int cartId,
    required int quantity,
  }) async {
    try {
      await _cartService.updateQuantity(
        cartId: cartId,
        quantity: quantity,
      );
      await loadCart(customerId);
    } catch (e) {
      print('Error updating quantity: $e');
      rethrow;
    }
  }

  // Xóa item
  Future<void> removeItem({
    required int customerId,
    required int cartId,
  }) async {
    try {
      await _cartService.deleteCartItem(cartId);
      await loadCart(customerId);
    } catch (e) {
      print('Error removing item: $e');
      rethrow;
    }
  }

  // Xóa toàn bộ giỏ hàng
  Future<void> clearCart(int customerId) async {
    try {
      await _cartService.clearCart(customerId);
      _cartItems = [];
      _cartCount = 0;
      notifyListeners();
    } catch (e) {
      print('Error clearing cart: $e');
      rethrow;
    }
  }

  // Tăng số lượng
  Future<void> increaseQuantity({
    required int customerId,
    required CartItem item,
  }) async {
    await updateQuantity(
      customerId: customerId,
      cartId: item.cartId,
      quantity: item.quantity + 1,
    );
  }

  // Giảm số lượng
  Future<void> decreaseQuantity({
    required int customerId,
    required CartItem item,
  }) async {
    if (item.quantity > 1) {
      await updateQuantity(
        customerId: customerId,
        cartId: item.cartId,
        quantity: item.quantity - 1,
      );
    }
  }
}
