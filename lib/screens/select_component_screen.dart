// File: lib/select_component_screen.dart
import 'package:flutter/material.dart';
import 'pc_data.dart'; // Import dữ liệu

class SelectComponentScreen extends StatelessWidget {
  final String category; 

  const SelectComponentScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    // Lọc sản phẩm theo loại
    final List<Product> products = allProducts.where((p) => p.category == category).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text("Chọn $category", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: products.isEmpty 
          ? const Center(child: Text("Đang cập nhật thêm sản phẩm..."))
          : ListView.builder(
              padding: const EdgeInsets.all(15),
              itemCount: products.length,
              itemBuilder: (context, index) {
                final product = products[index];
                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.only(bottom: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  child: InkWell(
                    onTap: () {
                      // 🔥 QUAN TRỌNG: Trả sản phẩm đã chọn về màn hình trước
                      Navigator.pop(context, product);
                    },
                    borderRadius: BorderRadius.circular(15),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          // Ảnh sản phẩm
                          Container(
                            width: 80, height: 80,
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Image.network(
                              product.image,
                              fit: BoxFit.contain,
                              errorBuilder: (ctx, err, stack) => const Icon(Icons.image, color: Colors.grey),
                            ),
                          ),
                          const SizedBox(width: 15),
                          // Thông tin
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                const SizedBox(height: 5),
                                Text(product.specs, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                                const SizedBox(height: 8),
                                Text(formatCurrency(product.price), style: const TextStyle(color: Color(0xFF2962FF), fontWeight: FontWeight.bold, fontSize: 15)),
                              ],
                            ),
                          ),
                          const Icon(Icons.add_circle, color: Color(0xFF2962FF), size: 30),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}