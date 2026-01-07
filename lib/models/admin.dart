class Admin {
  final int adminId;
  final String email;
  final String password;
  final String name;

  Admin({
    required this.adminId,
    required this.email,
    required this.password,
    required this.name,
  });

  factory Admin.fromJson(Map<String, dynamic> json) {
    return Admin(
      adminId: json['admin_id'] as int,
      email: json['email'] as String,
      password: json['password'] as String,
      name: json['name'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'admin_id': adminId,
      'email': email,
      'password': password,
      'name': name,
    };
  }
}
