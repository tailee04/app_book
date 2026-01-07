class Customer {
  final int customerId;
  final String email;
  final String pass;
  final String name;
  final String? phone;
  final String? address;

  Customer({
    required this.customerId,
    required this.email,
    required this.pass,
    required this.name,
    this.phone,
    this.address,
  });

  // Chuyển từ JSON sang Object
  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      customerId: json['customer_id'] as int,
      email: json['email'] as String,
      pass: json['pass'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String?,
      address: json['address'] as String?,
    );
  }

  // Chuyển từ Object sang JSON (để insert/update)
  Map<String, dynamic> toJson() {
    return {
      'customer_id': customerId,
      'email': email,
      'pass': pass,
      'name': name,
      'phone': phone,
      'address': address,
    };
  }

  // Copy object với một số field thay đổi
  Customer copyWith({
    int? customerId,
    String? email,
    String? pass,
    String? name,
    String? phone,
    String? address,
  }) {
    return Customer(
      customerId: customerId ?? this.customerId,
      email: email ?? this.email,
      pass: pass ?? this.pass,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      address: address ?? this.address,
    );
  }
}
