import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart'; // Thư viện mở web

class NewsDetailScreen extends StatelessWidget {
  final Map<String, String> newsItem;

  const NewsDetailScreen({super.key, required this.newsItem});

  // Hàm xử lý mở link
  Future<void> _launchURL(BuildContext context) async {
    final String url = newsItem['link'] ?? "";
    if (url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Link bài viết bị lỗi!")),
      );
      return;
    }

    final Uri uri = Uri.parse(url);
    try {
      // Mở trình duyệt ngoài (Chrome/Safari)
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Không thể mở liên kết: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          // 1. Ảnh bìa co giãn (SliverAppBar)
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            backgroundColor: const Color(0xFF2962FF),
            flexibleSpace: FlexibleSpaceBar(
              background: Image.network(
                newsItem['image'] ?? "",
                fit: BoxFit.cover,
                errorBuilder: (ctx, _, __) => Container(color: Colors.grey),
              ),
            ),
            leading: IconButton(
              icon: const CircleAvatar(
                backgroundColor: Colors.black26,
                child: Icon(Icons.arrow_back, color: Colors.white),
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ),

          // 2. Nội dung chi tiết
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tiêu đề lớn
                  Text(
                    newsItem['title'] ?? "",
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, height: 1.3),
                  ),
                  const SizedBox(height: 10),
                  
                  // Ngày đăng
                  Row(
                    children: [
                      const Icon(Icons.access_time, size: 16, color: Colors.grey),
                      const SizedBox(width: 5),
                      Text(
                        newsItem['date'] ?? "",
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 20),
                  
                  // Nội dung tóm tắt
                  Text(
                    newsItem['summary'] ?? "", 
                    style: const TextStyle(fontSize: 16, height: 1.6, color: Colors.black87),
                  ),
                  
                  const SizedBox(height: 40),

                  // 🔥 NÚT BẤM MỞ TRÌNH DUYỆT 🔥
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton.icon(
                      onPressed: () => _launchURL(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2962FF),
                        foregroundColor: Colors.white,
                        elevation: 5,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.public), // Icon quả địa cầu
                      label: const Text(
                        "Đọc toàn bộ bài viết trên Web", 
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(height: 50),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}