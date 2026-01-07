import 'package:app_book/models/book.dart';

class CartItem {
  final int cartId;
  final int customerId;
  final int bookId;
  int quantity;
  Book? book; // Thông tin sách (join từ bảng book)

  CartItem({
    required this.cartId,
    required this.customerId,
    required this.bookId,
    required this.quantity,
    this.book,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      cartId: json['cart_id'] as int,
      customerId: json['customer_id'] as int,
      bookId: json['book_id'] as int,
      quantity: json['quantity'] as int? ?? 1,
      book: json['book'] != null ? Book.fromJson(json['book']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cart_id': cartId,
      'customer_id': customerId,
      'book_id': bookId,
      'quantity': quantity,
    };
  }

  // Tính tổng tiền của item này
  double get totalPrice {
    if (book == null) return 0;
    return book!.price * quantity;
  }

  // Format tổng tiền
  String get formattedTotalPrice {
    return '${totalPrice.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        )}đ';
  }
}
