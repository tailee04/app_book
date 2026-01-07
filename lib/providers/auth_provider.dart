import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app_book/models/customer.dart';
import 'package:app_book/models/admin.dart';
import 'package:app_book/services/auth.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();

  Customer? _customer;
  Admin? _admin;
  bool _isLoading = false;
  UserType _userType = UserType.none;

  // Getters
  Customer? get customer => _customer;
  Admin? get admin => _admin;
  bool get isLoading => _isLoading;
  UserType get userType => _userType;
  bool get isLoggedIn => _userType != UserType.none;
  bool get isAdmin => _userType == UserType.admin;
  bool get isCustomer => _userType == UserType.customer;

  // Lấy ID user hiện tại
  int? get currentUserId {
    if (_userType == UserType.customer) {
      return _customer?.customerId;
    } else if (_userType == UserType.admin) {
      return _admin?.adminId;
    }
    return null;
  }

  // Lấy tên user hiện tại
  String get currentUserName {
    if (_userType == UserType.customer) {
      return _customer?.name ?? 'Khách hàng';
    } else if (_userType == UserType.admin) {
      return _admin?.name ?? 'Admin';
    }
    return 'Guest';
  }

  // Đăng nhập
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Kiểm tra loại user
      final type = await _authService.checkUserType(email);

      if (type == UserType.admin) {
        // Đăng nhập admin
        _admin = await _authService.loginAdmin(email, password);
        _userType = UserType.admin;
        await _saveUserData(email, 'admin');
      } else if (type == UserType.customer) {
        // Đăng nhập customer
        _customer = await _authService.loginCustomer(email, password);
        _userType = UserType.customer;
        await _saveUserData(email, 'customer');
      } else {
        throw Exception('Email không tồn tại trong hệ thống');
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      print('Login error: $e');
      rethrow;
    }
  }

  // Đăng ký customer mới
  Future<bool> register({
    required String email,
    required String password,
    required String name,
    String? phone,
    String? address,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      _customer = await _authService.registerCustomer(
        email: email,
        password: password,
        name: name,
        phone: phone,
        address: address,
      );

      _userType = UserType.customer;
      await _saveUserData(email, 'customer');

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      print('Register error: $e');
      rethrow;
    }
  }

  // Đăng xuất
  Future<void> logout() async {
    _customer = null;
    _admin = null;
    _userType = UserType.none;

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    notifyListeners();
  }

  // Lưu thông tin user vào local storage
  Future<void> _saveUserData(String email, String userType) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_email', email);
    await prefs.setString('user_type', userType);
  }

  // Kiểm tra user đã đăng nhập chưa (khi mở app)
  Future<void> checkLoginStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final email = prefs.getString('user_email');
      final userType = prefs.getString('user_type');

      if (email != null && userType != null) {
        // Lấy lại thông tin user từ database
        if (userType == 'admin') {
          // Không lưu password nên không thể tự động login admin
          _userType = UserType.none;
        } else if (userType == 'customer') {
          // Tương tự customer
          _userType = UserType.none;
        }
      }
      notifyListeners();
    } catch (e) {
      print('Check login status error: $e');
    }
  }
}
