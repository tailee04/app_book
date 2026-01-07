import 'package:app_book/config/supabase.dart';
import 'package:app_book/models/book.dart';
import 'package:app_book/models/category.dart';

class BookService {
  // Lấy tất cả sách
  Future<List<Book>> getAllBooks() async {
    try {
      final response = await supabase
          .from('book')
          .select()
          .order('book_id', ascending: false);

      return (response as List)
          .map((json) => Book.fromJson(json))
          .toList();
    } catch (e) {
      print('Error get all books: $e');
      rethrow;
    }
  }

  // Lấy sách theo danh mục
  Future<List<Book>> getBooksByCategory(int categoryId) async {
    try {
      final response = await supabase
          .from('book')
          .select()
          .eq('category_id', categoryId)
          .order('book_id', ascending: false);

      return (response as List)
          .map((json) => Book.fromJson(json))
          .toList();
    } catch (e) {
      print('Error get books by category: $e');
      rethrow;
    }
  }

  // Tìm kiếm sách
  Future<List<Book>> searchBooks(String query) async {
    try {
      final response = await supabase
          .from('book')
          .select()
          .or('name.ilike.%$query%,author.ilike.%$query%')
          .order('book_id', ascending: false);

      return (response as List)
          .map((json) => Book.fromJson(json))
          .toList();
    } catch (e) {
      print('Error search books: $e');
      rethrow;
    }
  }

  // Lấy chi tiết một cuốn sách
  Future<Book?> getBookById(int bookId) async {
    try {
      final response = await supabase
          .from('book')
          .select()
          .eq('book_id', bookId)
          .maybeSingle();

      if (response == null) return null;
      return Book.fromJson(response);
    } catch (e) {
      print('Error get book by id: $e');
      rethrow;
    }
  }

  // Lấy tất cả danh mục
  Future<List<Category>> getAllCategories() async {
    try {
      final response = await supabase
          .from('categogy')
          .select()
          .order('category_id', ascending: true);

      return (response as List)
          .map((json) => Category.fromJson(json))
          .toList();
    } catch (e) {
      print('Error get all categories: $e');
      rethrow;
    }
  }

  // Lấy sách bán chạy (giả lập - sẽ dùng thống kê từ bảng contain sau)
  Future<List<Book>> getBestSellingBooks({int limit = 10}) async {
    try {
      final response = await supabase
          .from('book')
          .select()
          .limit(limit);

      return (response as List)
          .map((json) => Book.fromJson(json))
          .toList();
    } catch (e) {
      print('Error get best selling books: $e');
      rethrow;
    }
  }

  // Lấy sách mới nhất
  Future<List<Book>> getNewBooks({int limit = 10}) async {
    try {
      final response = await supabase
          .from('book')
          .select()
          .order('book_id', ascending: false)
          .limit(limit);

      return (response as List)
          .map((json) => Book.fromJson(json))
          .toList();
    } catch (e) {
      print('Error get new books: $e');
      rethrow;
    }
  }
}