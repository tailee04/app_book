import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:app_book/models/book.dart';
import 'package:app_book/screens/customer/book_detail.dart';

class BookCard extends StatelessWidget {
  final Book book;
  final VoidCallback? onAddToCart;

  const BookCard({
    super.key,
    required this.book,
    this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BookDetailScreen(bookId: book.bookId),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Ảnh bìa sách
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CachedNetworkImage(
                  imageUrl: book.coverImage,
                  width: 80,
                  height: 120,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    width: 80,
                    height: 120,
                    color: Colors.grey[200],
                    child: const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    width: 80,
                    height: 120,
                    color: Colors.grey[200],
                    child: const Icon(Icons.book, size: 40),
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Thông tin sách
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Tên sách
                    Text(
                      book.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),

                    // Tác giả
                    Text(
                      book.author,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),

                    // Giá tiền
                    Text(
                      book.formattedPrice,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Trạng thái kho
                    Row(
                      children: [
                        Icon(
                          book.isInStock 
                              ? Icons.check_circle 
                              : Icons.cancel,
                          size: 16,
                          color: book.isInStock 
                              ? Colors.green 
                              : Colors.red,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          book.isInStock 
                              ? 'Còn ${book.quantity} cuốn' 
                              : 'Hết hàng',
                          style: TextStyle(
                            fontSize: 12,
                            color: book.isInStock 
                                ? Colors.green 
                                : Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Nút thêm giỏ hàng
              if (onAddToCart != null && book.isInStock)
                IconButton(
                  icon: Icon(
                    Icons.add_shopping_cart,
                    color: Theme.of(context).primaryColor,
                  ),
                  onPressed: onAddToCart,
                ),
            ],
          ),
        ),
      ),
    );
  }
}