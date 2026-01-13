class User {
  int? id;
  final String email;
  final String password;
  final String fullname;

  User({
    this.id,
    required this.email,
    required this.password,
    required this.fullname,
  });

  // Chuyển từ Object sang Map (để lưu vào SQLite)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'password': password, // Lưu ý: Thực tế nên mã hóa pass, đây là demo học tập
      'fullname': fullname,
    };
  }

  // Chuyển từ Map sang Object (để hiển thị lên App)
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      email: map['email'],
      password: map['password'],
      fullname: map['fullname'],
    );
  }
}