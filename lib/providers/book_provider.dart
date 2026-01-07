import 'package:flutter/material.dart';
import 'package:app_book/models/book.dart';
import 'package:app_book/models/category.dart';
import 'package:app_book/services/book_service.dart';

class BookProvider with ChangeNotifier {
  final BookService _bookService = BookService();

  List<Book> _books = [];
  List<Category> _categories = [];
  List<Book> _filteredBooks = [];
  
  int? _selectedCategoryId;
  String _searchQuery = '';
  bool _isLoading = false;

  // Getters
  List<Book> get books => _books;
  List<Book> get filteredBooks => _filteredBooks;
  List<Category> get categories => _categories;
  int? get selectedCategoryId => _selectedCategoryId;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;

  // Load tất cả sách
  Future<void> loadBooks() async {
    _isLoading = true;
    notifyListeners();

    try {
      _books = await _bookService.getAllBooks();
      _filteredBooks = _books;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      print('Error loading books: $e');
      rethrow;
    }
  }

  // Load danh mục
  Future<void> loadCategories() async {
    try {
      _categories = await _bookService.getAllCategories();
      notifyListeners();
    } catch (e) {
      print('Error loading categories: $e');
      rethrow;
    }
  }

  // Lọc theo danh mục
  Future<void> filterByCategory(int? categoryId) async {
    _selectedCategoryId = categoryId;
    _isLoading = true;
    notifyListeners();

    try {
      if (categoryId == null) {
        // Hiển thị tất cả
        _filteredBooks = _books;
      } else {
        _filteredBooks = await _bookService.getBooksByCategory(categoryId);
      }
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      print('Error filtering by category: $e');
      rethrow;
    }
  }

  // Tìm kiếm
  Future<void> searchBooks(String query) async {
    _searchQuery = query;
    
    if (query.isEmpty) {
      _filteredBooks = _books;
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      _filteredBooks = await _bookService.searchBooks(query);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      print('Error searching books: $e');
      rethrow;
    }
  }

  // Reset filter
  void resetFilter() {
    _selectedCategoryId = null;
    _searchQuery = '';
    _filteredBooks = _books;
    notifyListeners();
  }

  // Lấy chi tiết sách
  Future<Book?> getBookById(int bookId) async {
    try {
      return await _bookService.getBookById(bookId);
    } catch (e) {
      print('Error getting book by id: $e');
      rethrow;
    }
  }
}