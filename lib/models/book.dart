class Book {
  final int bookId;
  final String name;
  final String description;
  final double price;
  final String author;
  final String coverImage;
  final int categoryId;
  final String publisher;
  final int quantity;

  Book({
    required this.bookId,
    required this.name,
    required this.description,
    required this.price,
    required this.author,
    required this.coverImage,
    required this.categoryId,
    required this.publisher,
    required this.quantity,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      bookId: json['book_id'] as int,
      name: json['name'] as String,
      description: json['description'] as String,
      price: (json['price'] as num).toDouble(),
      author: json['author'] as String,
      coverImage: json['cover_image'] as String,
      categoryId: json['category_id'] as int,
      publisher: json['publisher'] as String? ?? 'Kim Đồng',
      quantity: json['quantity'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'book_id': bookId,
      'name': name,
      'description': description,
      'price': price,
      'author': author,
      'cover_image': coverImage,
      'category_id': categoryId,
      'publisher': publisher,
      'quantity': quantity,
    };
  }

  // Kiểm tra còn hàng
  bool get isInStock => quantity > 0;

  // Format giá tiền
  String get formattedPrice {
    return '${price.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    )}đ';
  }
}