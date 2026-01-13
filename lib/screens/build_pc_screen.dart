import 'package:flutter/material.dart';
import 'pc_data.dart';
import 'select_component_screen.dart';
import '../database/database_helper.dart';
import '../models/user_model.dart';

class BuildPCScreen extends StatefulWidget {
  final User user; // Nhận thông tin user

  const BuildPCScreen({super.key, required this.user});

  @override
  State<BuildPCScreen> createState() => _BuildPCScreenState();
}

class _BuildPCScreenState extends State<BuildPCScreen> {
  // Map lưu trữ linh kiện đã chọn
  final Map<String, Product?> selectedComponents = {
    'CPU': null,
    'MAIN': null,
    'RAM': null,
    'VGA': null,
    'SSD': null,
    'PSU': null,
    'CASE': null,
  };

  // Tính tổng tiền tự động
  double get totalPrice => selectedComponents.values
      .where((p) => p != null)
      .fold(0.0, (sum, item) => sum + item!.price);

  // Hàm mở màn hình chọn linh kiện
  void _selectItem(String category) async {
    final Product? result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => SelectComponentScreen(category: category)),
    );

    if (result != null) {
      setState(() {
        selectedComponents[category] = result;
      });
    }
  }

  // --- HÀM LƯU CẤU HÌNH VÀ THOÁT RA HOME ---
  void _saveConfiguration() {
    if (totalPrice == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Bạn chưa chọn linh kiện nào!")),
      );
      return;
    }

    // Hiển thị hộp thoại nhập tên
    showDialog(
      context: context,
      builder: (context) {
        String buildName = "";
        return AlertDialog(
          title: const Text("Đặt tên cho bộ PC"),
          content: TextField(
            autofocus: true,
            onChanged: (value) => buildName = value,
            decoration: const InputDecoration(
              hintText: "Ví dụ: PC Gaming 2024",
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context), // Đóng hộp thoại (Hủy)
              child: const Text("Hủy"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2962FF)),
              onPressed: () async {
                // Xử lý tên mặc định nếu để trống
                String finalName = buildName.trim().isEmpty ? "PC Không Tên" : buildName;

                // 1. Tạo chuỗi danh sách linh kiện
                String components = selectedComponents.entries
                    .where((e) => e.value != null)
                    .map((e) => "${e.key}: ${e.value!.name}")
                    .join(", ");

                // 2. Lưu vào Database
                await DatabaseHelper().saveBuild(
                  widget.user.id!, 
                  finalName, 
                  totalPrice, 
                  components
                );

                if (!mounted) return;

                // 3. Đóng Hộp thoại nhập tên trước
                Navigator.pop(context); 

                // 4. Hiện thông báo thành công
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("✅ Đã lưu thành công!"),
                    backgroundColor: Colors.green,
                    duration: Duration(seconds: 1),
                  ),
                );

                // 🔥 5. QUAN TRỌNG: Thoát màn hình Build để về Home 🔥
                Navigator.pop(context); 
              },
              child: const Text("Lưu ngay", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Xây dựng cấu hình", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black, // Màu nút back và title
        actions: [
            // Nút reset
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () {
                setState(() {
                  selectedComponents.updateAll((key, value) => null);
                });
              },
            )
        ],
      ),
      // Nút hiển thị tổng tiền và lưu
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _saveConfiguration,
        backgroundColor: const Color(0xFF2962FF),
        icon: const Icon(Icons.save, color: Colors.white),
        label: Text("Lưu: ${formatCurrency(totalPrice)}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [
            // Danh sách các slot linh kiện
            _buildComponentSlot("CPU", Icons.memory, "Bộ vi xử lý"),
            _buildComponentSlot("MAIN", Icons.developer_board, "Bo mạch chủ"),
            _buildComponentSlot("RAM", Icons.memory_outlined, "Bộ nhớ RAM"),
            _buildComponentSlot("VGA", Icons.gamepad, "Card màn hình"),
            _buildComponentSlot("SSD", Icons.storage, "Ổ cứng SSD"),
            _buildComponentSlot("PSU", Icons.power, "Nguồn máy tính"),
            _buildComponentSlot("CASE", Icons.desktop_windows, "Vỏ máy tính"),
            const SizedBox(height: 80), // Cách ra một chút để không bị nút Lưu che mất
          ],
        ),
      ),
    );
  }

  Widget _buildComponentSlot(String key, IconData icon, String title) {
    final item = selectedComponents[key];
    final hasItem = item != null;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: hasItem ? Border.all(color: Colors.blue.withOpacity(0.5), width: 1) : null,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 5)],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
        onTap: () => _selectItem(key),
        leading: Container(
           width: 50, height: 50,
           decoration: BoxDecoration(
             color: hasItem ? Colors.white : Colors.blue.withOpacity(0.1),
             borderRadius: BorderRadius.circular(10)
           ),
           child: hasItem 
            ? Padding(padding: const EdgeInsets.all(5), child: Image.network(item.image, fit: BoxFit.contain)) 
            : Icon(icon, color: const Color(0xFF2962FF)),
        ),
        title: Text(hasItem ? item.name : title, style: TextStyle(fontWeight: hasItem ? FontWeight.bold : FontWeight.normal)),
        subtitle: hasItem 
          ? Text(formatCurrency(item.price), style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w500))
          : const Text("Chạm để chọn...", style: TextStyle(color: Colors.grey, fontSize: 12)),
        trailing: hasItem 
          ? IconButton(
              icon: const Icon(Icons.close, color: Colors.grey, size: 20),
              onPressed: () {
                setState(() {
                  selectedComponents[key] = null;
                });
              },
            )
          : const Icon(Icons.chevron_right, color: Colors.grey),
      ),
    );
  }
}