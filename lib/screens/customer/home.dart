import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app_book/providers/auth_provider.dart';
import 'package:app_book/providers/book_provider.dart';
import 'package:app_book/providers/cart_provider.dart';
import 'package:app_book/screens/auth/login.dart';
import 'package:app_book/screens/customer/cart.dart';
import 'package:app_book/screens/customer/order_list.dart';
import 'package:app_book/widgets/book_card.dart';
import 'package:app_book/models/category.dart';

class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Load dữ liệu khi màn hình được tạo
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final bookProvider = Provider.of<BookProvider>(context, listen: false);
      final cartProvider = Provider.of<CartProvider>(context, listen: false);
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      bookProvider.loadBooks();
      bookProvider.loadCategories();

      // Load giỏ hàng
      if (authProvider.currentUserId != null) {
        cartProvider.loadCart(authProvider.currentUserId!);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showCategoryFilter(BuildContext context) {
    final bookProvider = Provider.of<BookProvider>(context, listen: false);

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Lọc theo danh mục',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Tất cả sách
              ListTile(
                leading: const Icon(Icons.all_inclusive),
                title: const Text('Tất cả sách'),
                trailing: bookProvider.selectedCategoryId == null
                    ? const Icon(Icons.check, color: Colors.green)
                    : null,
                onTap: () {
                  bookProvider.filterByCategory(null);
                  Navigator.pop(context);
                },
              ),
              const Divider(),

              // Danh sách danh mục
              ...bookProvider.categories.map((category) {
                final isSelected =
                    bookProvider.selectedCategoryId == category.categoryId;

                return ListTile(
                  leading: const Icon(Icons.book),
                  title: Text(category.name),
                  trailing: isSelected
                      ? const Icon(Icons.check, color: Colors.green)
                      : null,
                  onTap: () {
                    bookProvider.filterByCategory(category.categoryId);
                    Navigator.pop(context);
                  },
                );
              }).toList(),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final bookProvider = Provider.of<BookProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cửa Hàng Sách'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          // Nút giỏ hàng
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CartScreen(),
                    ),
                  );
                },
              ),
              Positioned(
                right: 8,
                top: 8,
                child: Consumer<CartProvider>(
                  builder: (context, cartProvider, child) {
                    if (cartProvider.cartCount == 0) {
                      return const SizedBox.shrink();
                    }
                    return Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        '${cartProvider.cartCount}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          // Nút đơn hàng
          IconButton(
            icon: const Icon(Icons.receipt_long),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const OrderListScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Đăng xuất'),
                  content: const Text('Bạn có chắc muốn đăng xuất?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Hủy'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Đăng xuất'),
                    ),
                  ],
                ),
              );

              if (confirm == true && context.mounted) {
                await authProvider.logout();
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Thanh tìm kiếm và lọc
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Tìm sách, tác giả...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                bookProvider.searchBooks('');
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.grey[100],
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    onChanged: (value) {
                      setState(() {});
                      if (value.isEmpty) {
                        bookProvider.searchBooks('');
                      }
                    },
                    onSubmitted: (value) {
                      bookProvider.searchBooks(value);
                    },
                  ),
                ),
                const SizedBox(width: 8),

                // Nút lọc danh mục
                Container(
                  decoration: BoxDecoration(
                    color: bookProvider.selectedCategoryId != null
                        ? Theme.of(context).primaryColor
                        : Colors.grey[200],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: IconButton(
                    icon: Icon(
                      Icons.filter_list,
                      color: bookProvider.selectedCategoryId != null
                          ? Colors.white
                          : Colors.black87,
                    ),
                    onPressed: () => _showCategoryFilter(context),
                  ),
                ),
              ],
            ),
          ),

          // Hiển thị danh mục đang chọn
          if (bookProvider.selectedCategoryId != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: Colors.orange[50],
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Đang lọc: ${bookProvider.categories.firstWhere(
                            (c) =>
                                c.categoryId == bookProvider.selectedCategoryId,
                            orElse: () => Category(categoryId: 0, name: ''),
                          ).name}',
                      style: TextStyle(
                        color: Colors.orange[900],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => bookProvider.filterByCategory(null),
                    child: const Text('Xóa lọc'),
                  ),
                ],
              ),
            ),

          // Danh sách sách
          Expanded(
            child: bookProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : bookProvider.filteredBooks.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.search_off,
                              size: 80,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Không tìm thấy sách nào',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () => bookProvider.loadBooks(),
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: bookProvider.filteredBooks.length,
                          itemBuilder: (context, index) {
                            final book = bookProvider.filteredBooks[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: BookCard(
                                book: book,
                                onAddToCart: () async {
                                  final cartProvider =
                                      Provider.of<CartProvider>(context,
                                          listen: false);
                                  final authProvider =
                                      Provider.of<AuthProvider>(context,
                                          listen: false);

                                  try {
                                    await cartProvider.addToCart(
                                      customerId: authProvider.currentUserId!,
                                      bookId: book.bookId,
                                    );
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                              'Đã thêm "${book.name}" vào giỏ hàng'),
                                          duration: const Duration(seconds: 1),
                                          backgroundColor: Colors.green,
                                        ),
                                      );
                                    }
                                  } catch (e) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text('Lỗi: $e'),
                                          backgroundColor: Colors.red,
                                        ),
                                      );
                                    }
                                  }
                                },
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
