import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PC Builder VN',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8F9FD), // Màu nền trắng xám hiện đại
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2962FF),
          primary: const Color(0xFF2962FF),
          secondary: const Color(0xFF00B0FF),
        ),
        textTheme: GoogleFonts.poppinsTextTheme(),
        // 🔥 CẤU HÌNH CHUYỂN TRANG MƯỢT MÀ 🔥
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: ZoomPageTransitionsBuilder(), // Hiệu ứng phóng to/thu nhỏ
            TargetPlatform.iOS: CupertinoPageTransitionsBuilder(), // Hiệu ứng trượt ngang
          },
        ),
      ),
      home: const LoginScreen(),
    );
  }
}