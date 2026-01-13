import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/user_model.dart';
import 'home_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  final DatabaseHelper _dbHelper = DatabaseHelper();
  bool _isLoading = false;

  void _handleLogin() async {
    // Ẩn bàn phím cho mượt
    FocusScope.of(context).unfocus();

    String email = _emailController.text.trim();
    String pass = _passController.text;

    if (email.isEmpty || pass.isEmpty) {
      _showSnack("Vui lòng nhập đủ thông tin", Colors.orange);
      return;
    }

    setState(() => _isLoading = true);
    
    // Giả lập độ trễ 1 chút để người dùng thấy hiệu ứng loading xoay
    await Future.delayed(const Duration(milliseconds: 800));

    User? user = await _dbHelper.loginUser(email, pass);

    setState(() => _isLoading = false);

    if (user != null) {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => HomeScreen(user: user)),
      );
    } else {
      _showSnack("Sai Email hoặc Mật khẩu!", Colors.red);
    }
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color, behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 🔥 HIỆU ỨNG 1: Logo trượt xuống và to dần
              TweenAnimationBuilder(
                tween: Tween<double>(begin: 0, end: 1),
                duration: const Duration(milliseconds: 800),
                curve: Curves.elasticOut, // Hiệu ứng nảy như lò xo
                builder: (context, double value, child) {
                  return Transform.scale(
                    scale: value,
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(color: Colors.blue.withOpacity(0.2), blurRadius: 20, spreadRadius: 5)
                        ]
                      ),
                      child: const Icon(Icons.computer, size: 60, color: Color(0xFF2962FF)),
                    ),
                  );
                },
              ),
              const SizedBox(height: 30),

              // 🔥 HIỆU ỨNG 2: Chữ và Form trượt từ dưới lên
              TweenAnimationBuilder(
                tween: Tween<double>(begin: 50, end: 0), // Trượt từ dưới lên 50px
                duration: const Duration(milliseconds: 800),
                curve: Curves.easeOutExpo,
                builder: (context, double value, child) {
                  return Transform.translate(
                    offset: Offset(0, value),
                    child: Opacity(
                      opacity: (1 - (value / 50)).clamp(0.0, 1.0), // Mờ dần vào
                      child: child,
                    ),
                  );
                },
                child: Column(
                  children: [
                    const Text("Xin chào,", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black87)),
                    const SizedBox(height: 5),
                    const Text("Đăng nhập để tiếp tục đam mê", style: TextStyle(color: Colors.grey, fontSize: 16)),
                    const SizedBox(height: 40),

                    // Input Email đẹp hơn
                    _buildInput(_emailController, "Email", Icons.email_outlined),
                    const SizedBox(height: 20),
                    // Input Password đẹp hơn
                    _buildInput(_passController, "Mật khẩu", Icons.lock_outline, isPass: true),
                    
                    const SizedBox(height: 30),

                    // Nút Login có hiệu ứng bóng đổ
                    Container(
                      width: double.infinity,
                      height: 55,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(color: const Color(0xFF2962FF).withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 5))
                        ]
                      ),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2962FF),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          elevation: 0, // Tắt bóng mặc định để dùng bóng custom
                        ),
                        onPressed: _isLoading ? null : _handleLogin,
                        child: _isLoading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text("ĐĂNG NHẬP", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(height: 25),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Chưa có tài khoản? ", style: TextStyle(color: Colors.grey)),
                        GestureDetector(
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const RegisterScreen())),
                          child: const Text("Đăng ký ngay", style: TextStyle(color: Color(0xFF2962FF), fontWeight: FontWeight.bold)),
                        )
                      ],
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInput(TextEditingController controller, String hint, IconData icon, {bool isPass = false}) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF5F6FA), // Màu nền xám nhẹ
        borderRadius: BorderRadius.circular(15),
      ),
      child: TextField(
        controller: controller,
        obscureText: isPass,
        style: const TextStyle(fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.grey),
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.grey),
          border: InputBorder.none, // Bỏ viền đen mặc định
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        ),
      ),
    );
  }
}