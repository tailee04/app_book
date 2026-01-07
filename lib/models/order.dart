class Order {
  final int oderId;
  final double cost;
  final int status; // 0: Hủy, 1: Đang xử lý, 2: Hoàn tất
  final DateTime oderDate;
  final String paymentMethod;
  final int customerId;

  Order({
    required this.oderId,
    required this.cost,
    required this.status,
    required this.oderDate,
    required this.paymentMethod,
    required this.customerId,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      oderId: json['oder_id'] as int,
      cost: (json['cost'] as num).toDouble(),
      status: json['status'] as int,
      oderDate: DateTime.parse(json['oder_date'] as String),
      paymentMethod: json['payment_method'] as String,
      customerId: json['customer_id'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'oder_id': oderId,
      'cost': cost,
      'status': status,
      'oder_date': oderDate.toIso8601String(),
      'payment_method': paymentMethod,
      'customer_id': customerId,
    };
  }

  // Lấy tên trạng thái
  String get statusText {
    switch (status) {
      case 0:
        return 'Đã hủy';
      case 1:
        return 'Đang xử lý';
      case 2:
        return 'Hoàn tất';
      default:
        return 'Không xác định';
    }
  }

  // Màu trạng thái
  int get statusColor {
    switch (status) {
      case 0:
        return 0xFFD32F2F; // Đỏ
      case 1:
        return 0xFFF57C00; // Cam
      case 2:
        return 0xFF388E3C; // Xanh lá
      default:
        return 0xFF757575; // Xám
    }
  }

  // Format giá tiền
  String get formattedCost {
    return '${cost.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        )}đ';
  }

  // Format ngày
  String get formattedDate {
    return '${oderDate.day.toString().padLeft(2, '0')}/${oderDate.month.toString().padLeft(2, '0')}/${oderDate.year}';
  }
}

// Chi tiết đơn hàng (từ bảng contain)
class OrderDetail {
  final int containId;
  final int oderId;
  final int bookId;
  final int quantity;
  Map<String, dynamic>? book; // Thông tin sách

  OrderDetail({
    required this.containId,
    required this.oderId,
    required this.bookId,
    required this.quantity,
    this.book,
  });

  factory OrderDetail.fromJson(Map<String, dynamic> json) {
    return OrderDetail(
      containId: json['contain_id'] as int,
      oderId: json['oder_id'] as int,
      bookId: json['book_id'] as int,
      quantity: json['quantity'] as int,
      book: json['book'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'contain_id': containId,
      'oder_id': oderId,
      'book_id': bookId,
      'quantity': quantity,
    };
  }
}
