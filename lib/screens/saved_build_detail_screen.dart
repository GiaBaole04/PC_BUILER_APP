// File: lib/screens/saved_build_detail_screen.dart
import 'package:flutter/material.dart';
import 'pc_data.dart'; // Để dùng hàm formatCurrency

class SavedBuildDetailScreen extends StatelessWidget {
  final Map<String, dynamic> buildData;

  const SavedBuildDetailScreen({super.key, required this.buildData});

  @override
  Widget build(BuildContext context) {
    // Xử lý chuỗi linh kiện để chuyển thành danh sách
    String rawComponents = buildData['components'].toString();
    
    // Tách chuỗi dựa trên dấu phẩy (,)
    List<String> componentList = rawComponents.split(", "); 

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text(buildData['build_name'] ?? "Chi tiết cấu hình", style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Column(
        children: [
          // 1. Phần tổng tiền nổi bật
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: Colors.black12)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Tổng giá trị bộ PC:", style: TextStyle(color: Colors.grey, fontSize: 14)),
                const SizedBox(height: 5),
                Text(
                  // Ép kiểu an toàn để tránh lỗi
                  formatCurrency((buildData['total_price'] as num).toDouble()),
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2962FF),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 10),
          
          // 2. Danh sách linh kiện chi tiết
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(15),
              itemCount: componentList.length,
              separatorBuilder: (ctx, i) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                String item = componentList[index].trim();
                // Tách phần "Loại" và "Tên" (Ví dụ: "CPU: Intel i9")
                List<String> parts = item.split(":");
                String category = parts.isNotEmpty ? parts[0].trim() : "Linh kiện";
                String name = parts.length > 1 ? parts[1].trim() : item;

                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 5)],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.check_circle, color: Color(0xFF2962FF), size: 20),
                    ),
                    title: Text(category, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey)),
                    subtitle: Text(name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87)),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}