import 'package:app_book/config/supabase.dart';
import 'package:app_book/models/customer.dart';
import 'package:app_book/models/admin.dart';

enum UserType { customer, admin, none }

class AuthService {
  // Đăng nhập Customer
  Future<Customer?> loginCustomer(String email, String password) async {
    try {
      final response = await supabase
          .from('customer')
          .select()
          .eq('email', email)
          .eq('pass', password)
          .maybeSingle();

      if (response == null) {
        throw Exception('Email hoặc mật khẩu không đúng');
      }

      return Customer.fromJson(response);
    } catch (e) {
      print('Error login customer: $e');
      rethrow;
    }
  }

  // Đăng nhập Admin
  Future<Admin?> loginAdmin(String email, String password) async {
    try {
      final response = await supabase
          .from('admin')
          .select()
          .eq('email', email)
          .eq('password', password)
          .maybeSingle();

      if (response == null) {
        throw Exception('Email hoặc mật khẩu admin không đúng');
      }

      return Admin.fromJson(response);
    } catch (e) {
      print('Error login admin: $e');
      rethrow;
    }
  }

  // Đăng ký Customer mới
  Future<Customer> registerCustomer({
    required String email,
    required String password,
    required String name,
    String? phone,
    String? address,
  }) async {
    try {
      // Kiểm tra email đã tồn tại chưa
      final existing = await supabase
          .from('customer')
          .select()
          .eq('email', email)
          .maybeSingle();

      if (existing != null) {
        throw Exception('Email đã được sử dụng');
      }

      // Insert customer mới
      final response = await supabase
          .from('customer')
          .insert({
            'email': email,
            'pass': password,
            'name': name,
            'phone': phone,
            'address': address,
          })
          .select()
          .single();

      return Customer.fromJson(response);
    } catch (e) {
      print('Error register customer: $e');
      rethrow;
    }
  }

  // Kiểm tra loại user (admin hay customer)
  Future<UserType> checkUserType(String email) async {
    try {
      // Kiểm tra trong bảng admin trước
      final adminResult = await supabase
          .from('admin')
          .select()
          .eq('email', email)
          .maybeSingle();

      if (adminResult != null) {
        return UserType.admin;
      }

      // Kiểm tra trong bảng customer
      final customerResult = await supabase
          .from('customer')
          .select()
          .eq('email', email)
          .maybeSingle();

      if (customerResult != null) {
        return UserType.customer;
      }

      return UserType.none;
    } catch (e) {
      print('Error check user type: $e');
      return UserType.none;
    }
  }

  // Đăng xuất (xóa dữ liệu local)
  Future<void> logout() async {
    // Sẽ implement sau khi có SharedPreferences
    print('Logout');
  }
}
