// File: lib/screens/saved_builds_screen.dart
import 'package:flutter/material.dart';
import '../database/database_helper.dart'; 
import '../models/user_model.dart';       
import 'pc_data.dart';                    
import 'saved_build_detail_screen.dart'; // ✅ Import file chi tiết vừa tạo

class SavedBuildsScreen extends StatefulWidget {
  final User user; 

  const SavedBuildsScreen({super.key, required this.user});

  @override
  State<SavedBuildsScreen> createState() => _SavedBuildsScreenState();
}

class _SavedBuildsScreenState extends State<SavedBuildsScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Map<String, dynamic>> _savedBuilds = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    if (widget.user.id == null) return;
    final data = await _dbHelper.getSavedBuilds(widget.user.id!);
    setState(() {
      _savedBuilds = data;
      _isLoading = false;
    });
  }

  void _deleteItem(int id) async {
    await _dbHelper.deleteBuild(id);
    _loadData(); 
    if(mounted) {
       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Đã xóa cấu hình!")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text("Cấu hình đã lưu", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        titleTextStyle: const TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.bold),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _savedBuilds.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.save_as_outlined, size: 80, color: Colors.grey.shade300),
                      const SizedBox(height: 10),
                      const Text("Bạn chưa lưu bộ PC nào", style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(15),
                  itemCount: _savedBuilds.length,
                  itemBuilder: (context, index) {
                    final item = _savedBuilds[index];
                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.only(bottom: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      child: InkWell( // <--- BẮT SỰ KIỆN BẤM TẠI ĐÂY
                        borderRadius: BorderRadius.circular(15),
                        onTap: () {
                           // Chuyển sang màn hình chi tiết
                           Navigator.push(
                             context,
                             MaterialPageRoute(
                               builder: (context) => SavedBuildDetailScreen(buildData: item),
                             ),
                           );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(15.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      item['build_name'] ?? "Không tên",
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                                      maxLines: 1, overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                                    onPressed: () {
                                      showDialog(
                                        context: context,
                                        builder: (ctx) => AlertDialog(
                                          title: const Text("Xóa cấu hình?"),
                                          content: const Text("Hành động này không thể hoàn tác."),
                                          actions: [
                                            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Hủy")),
                                            TextButton(
                                              onPressed: () {
                                                Navigator.pop(ctx);
                                                _deleteItem(item['id']);
                                              },
                                              child: const Text("Xóa", style: TextStyle(color: Colors.red)),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  )
                                ],
                              ),
                              const Divider(),
                              Text(
                                "Chạm để xem chi tiết linh kiện...",
                                style: TextStyle(color: Colors.grey.shade500, fontSize: 13, fontStyle: FontStyle.italic),
                              ),
                              const SizedBox(height: 10),
                              Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  formatCurrency((item['total_price'] as num).toDouble()), 
                                  style: const TextStyle(color: Color(0xFF2962FF), fontWeight: FontWeight.bold, fontSize: 18),
                                ),
                              ),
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