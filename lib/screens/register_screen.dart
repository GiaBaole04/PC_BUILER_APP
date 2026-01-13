import 'dart:math'; // Để sinh mã ngẫu nhiên
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; // Font chữ đẹp
import 'package:mailer/mailer.dart'; // Thư viện gửi mail
import 'package:mailer/smtp_server.dart'; // Cấu hình Server Gmail

import '../database/database_helper.dart';
import '../models/user_model.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  // Các biến quản lý ô nhập liệu
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  final _confirmPassController = TextEditingController();
  final _nameController = TextEditingController();
  
  // Biến quản lý ô nhập OTP
  final _otpController = TextEditingController();

  final DatabaseHelper _dbHelper = DatabaseHelper();
  
  bool _isLoading = false; 
  bool _isOtpSent = false; 
  String? _generatedOTP;   

  // ============================================================
  // 🔥 CẤU HÌNH GỬI MAIL (CHỈ CẦN LÀM 1 LẦN) 🔥
  // ============================================================
  
  // 1. Điền địa chỉ Gmail của bạn vào đây (Ví dụ: namnguyen@gmail.com)
  // Đừng để nguyên thế này nhé, phải sửa thành email thật của bạn!
  final String _adminEmail = 'lehuynhgiabao2004@gmail.com'; 
  
  // 2. Mật khẩu ứng dụng bạn vừa gửi cho tôi (Đã điền sẵn)
  final String _appPassword = 'iowe xevu kezj dgfx'; 
  
  // ============================================================

  // Hàm sinh mã OTP ngẫu nhiên (6 số)
  String _generateOTP() {
    var rng = Random();
    return (rng.nextInt(900000) + 100000).toString();
  }

  // Hàm gửi OTP (Cấu hình chuẩn cho Điện thoại thật)
  Future<String?> _sendOTPEmail(String userEmail, String otpCode) async {
    // Cấu hình Server Gmail với cổng 587
    final smtpServer = SmtpServer('smtp.gmail.com',
        username: _adminEmail,
        password: _appPassword,
        port: 587,              // Cổng 587 chạy ổn định trên 4G/Wifi
        ssl: false,             // Đi kèm với port 587
        allowInsecure: true     // Cho phép kết nối linh hoạt
    );

    final message = Message()
      ..from = Address(_adminEmail, 'PC Builder Security')
      ..recipients.add(userEmail) // Gửi đến email người dùng nhập
      ..subject = 'Mã OTP đăng ký: $otpCode'
      ..text = 'Xin chào,\nMã xác thực của bạn là: $otpCode.\nVui lòng không chia sẻ mã này.';

    try {
      print("Đang gửi mail từ $_adminEmail đến $userEmail..."); 
      await send(message, smtpServer);
      return null; // Thành công
    } catch (e) {
      print("Lỗi gửi mail: $e");
      return e.toString(); // Trả về nội dung lỗi
    }
  }

  // Xử lý Bước 1: Gửi OTP
  void _handleStep1_SendOTP() async {
    String email = _emailController.text.trim();
    String pass = _passController.text;
    String confirmPass = _confirmPassController.text;
    String name = _nameController.text.trim();

    if (email.isEmpty || pass.isEmpty || confirmPass.isEmpty || name.isEmpty) {
      _showMessage("Vui lòng điền đầy đủ thông tin!", Colors.orange);
      return;
    }

    // Kiểm tra xem bạn đã thay email admin chưa
    if (_adminEmail.contains("thay_email")) {
       _showErrorDialog("Bạn chưa điền Email Admin trong code!\nHãy mở file code ra sửa dòng 40.");
       return;
    }

    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(email)) {
      _showMessage("Email khách hàng không hợp lệ!", Colors.red);
      return;
    }

    if (pass != confirmPass) {
      _showMessage("Mật khẩu nhập lại không khớp!", Colors.red);
      return;
    }

    setState(() => _isLoading = true);

    // Sinh mã & Gửi mail
    String otp = _generateOTP();
    String? errorMsg = await _sendOTPEmail(email, otp);

    setState(() => _isLoading = false);

    if (errorMsg == null) {
      // Thành công
      setState(() {
        _generatedOTP = otp; 
        _isOtpSent = true;   
      });
      _showMessage("Đã gửi mã OTP! Kiểm tra mail ngay.", Colors.green);
    } else {
      // Thất bại
      _showErrorDialog(errorMsg);
    }
  }

  // Xử lý Bước 2: Xác thực & Lưu
  void _handleStep2_VerifyAndRegister() async {
    String inputOTP = _otpController.text.trim();

    if (inputOTP.isEmpty) {
      _showMessage("Vui lòng nhập mã OTP!", Colors.orange);
      return;
    }

    if (inputOTP != _generatedOTP) {
      _showMessage("Mã OTP sai! Vui lòng thử lại.", Colors.red);
      return;
    }

    // Mã đúng -> Lưu vào DB
    User newUser = User(
      email: _emailController.text.trim(),
      password: _passController.text,
      fullname: _nameController.text.trim()
    );

    int result = await _dbHelper.registerUser(newUser);

    if (result != -1) {
      if (!mounted) return;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: const Text("Thành công! 🎉"),
          content: const Text("Tài khoản đã tạo xong. Hãy đăng nhập."),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(context); // Về màn hình Login
              },
              child: const Text("Đăng nhập"),
            )
          ],
        ),
      );
    } else {
      _showMessage("Email này đã được đăng ký rồi!", Colors.red);
      setState(() => _isOtpSent = false);
    }
  }

  void _showMessage(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color, duration: const Duration(seconds: 4)),
    );
  }

  void _showErrorDialog(String error) {
    String loiTiengViet = error;
    if (error.contains("Username and Password not accepted")) {
      loiTiengViet = "Sai Email Admin hoặc Mật khẩu ứng dụng!";
    } else if (error.contains("Network is unreachable")) {
      loiTiengViet = "Không có mạng Internet! Hãy bật 4G/Wifi.";
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Lỗi gửi mail", style: TextStyle(color: Colors.red)),
        content: Text("$loiTiengViet\n\nChi tiết: $error"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Đã hiểu"))
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isOtpSent ? "Nhập mã OTP" : "Đăng ký mới",
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (_isOtpSent) {
              setState(() => _isOtpSent = false);
            } else {
              Navigator.pop(context);
            }
          },
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: _isOtpSent ? _buildOTPForm() : _buildRegisterForm(),
          ),
          if (_isLoading)
            Container(
              color: Colors.black54,
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }

  Widget _buildRegisterForm() {
    return Column(
      children: [
        const Icon(Icons.person_add, size: 80, color: Color(0xFF2962FF)),
        const SizedBox(height: 20),
        Text("Tạo tài khoản", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 20),
        
        TextField(controller: _nameController, decoration: const InputDecoration(labelText: "Họ tên", border: OutlineInputBorder(), prefixIcon: Icon(Icons.person))),
        const SizedBox(height: 15),
        TextField(controller: _emailController, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: "Email (sẽ nhận OTP)", border: OutlineInputBorder(), prefixIcon: Icon(Icons.email))),
        const SizedBox(height: 15),
        TextField(controller: _passController, obscureText: true, decoration: const InputDecoration(labelText: "Mật khẩu", border: OutlineInputBorder(), prefixIcon: Icon(Icons.lock))),
        const SizedBox(height: 15),
        TextField(controller: _confirmPassController, obscureText: true, decoration: const InputDecoration(labelText: "Nhập lại mật khẩu", border: OutlineInputBorder(), prefixIcon: Icon(Icons.lock_outline))),
        const SizedBox(height: 30),

        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2962FF)),
            onPressed: _handleStep1_SendOTP,
            child: const Text("Gửi mã xác thực", style: TextStyle(color: Colors.white, fontSize: 16)),
          ),
        ),
      ],
    );
  }

  Widget _buildOTPForm() {
    return Column(
      children: [
        const Icon(Icons.mark_email_read, size: 80, color: Colors.green),
        const SizedBox(height: 20),
        Text("Đã gửi mã đến:", style: GoogleFonts.poppins()),
        Text(_emailController.text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue)),
        const SizedBox(height: 10),
        const Text("Vui lòng kiểm tra Email (cả mục Spam)", style: TextStyle(color: Colors.grey)),
        const SizedBox(height: 30),

        TextField(
          controller: _otpController,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 24, letterSpacing: 5, fontWeight: FontWeight.bold),
          maxLength: 6,
          decoration: const InputDecoration(
            hintText: "000000",
            border: OutlineInputBorder(),
            counterText: "",
          ),
        ),
        const SizedBox(height: 30),

        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            onPressed: _handleStep2_VerifyAndRegister,
            child: const Text("Hoàn tất Đăng ký", style: TextStyle(color: Colors.white, fontSize: 16)),
          ),
        ),
        TextButton(
          onPressed: () => setState(() => _isOtpSent = false),
          child: const Text("Sai Email? Nhập lại"),
        )
      ],
    );
  }
}