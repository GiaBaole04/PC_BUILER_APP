import 'dart:convert';
import 'package:http/http.dart' as http;

class NewsService {
  // 👇 THỬ ĐỔI SANG LINK CỦA VNEXPRESS (Ổn định hơn GenK)
  final String url = "https://api.rss2json.com/v1/api.json?rss_url=https://vnexpress.net/rss/so-hoa.rss";

  Future<List<dynamic>> fetchNews() async {
    try {
      print("---- BẮT ĐẦU GỌI API ----");
      print("Link: $url");
      
      final response = await http.get(Uri.parse(url));

      print("Trạng thái Server: ${response.statusCode}"); // Phải là 200 mới đúng

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        
        // Kiểm tra xem dữ liệu có đúng format không
        if (data['status'] == 'ok') {
          print("✅ Lấy thành công: ${data['items'].length} bài viết");
          return data['items'];
        } else {
          print("❌ Lỗi từ dịch vụ RSS: ${data['message']}");
          return [];
        }
      } else {
        print("❌ Lỗi kết nối: ${response.body}");
        return [];
      }
    } catch (e) {
      print("❌ LỖI NGHIÊM TRỌNG: $e");
      return [];
    }
  }
}