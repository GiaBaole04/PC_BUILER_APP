// File: lib/pc_data.dart
// ĐÃ XÓA DÒNG IMPORT INTL GÂY LỖI

class Product {
  final String id;
  final String name;
  final String category; // 'CPU', 'MAIN', 'RAM', 'VGA', 'SSD', 'PSU', 'CASE'
  final double price;
  final String image; 
  final String specs; 

  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.image,
    required this.specs,
  });
}

// Hàm format tiền Việt Nam (Ví dụ: 15.000.000 đ)
// Hàm này chạy độc lập, không cần thư viện
String formatCurrency(double amount) {
  return "${amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')} đ";
}

// --- DỮ LIỆU MẪU ---
final List<Product> allProducts = [
  // CPU
  Product(id: 'c1', category: 'CPU', name: 'Intel Core i9-14900K', price: 14990000, specs: '24 Cores, 32 Threads', image: 'https://product.hstatic.net/200000722513/product/i9-14900k_c712809f65814125b0354159f816c27f_grande.png'),
  Product(id: 'c2', category: 'CPU', name: 'Intel Core i5-13600K', price: 7590000, specs: '14 Cores, 20 Threads', image: 'https://bizweb.dktcdn.net/thumb/1024x1024/100/446/494/products/cpu-intel-core-i5-13600k-box-chinh-hang.jpg'),
  Product(id: 'c3', category: 'CPU', name: 'AMD Ryzen 7 7800X3D', price: 9990000, specs: 'Gaming King, 8 Cores', image: 'https://product.hstatic.net/200000420363/product/ryzen_7_7800x3d_6d203e05a5df4858b9914480d199859f_master.jpg'),

  // MAIN
  Product(id: 'm1', category: 'MAIN', name: 'ASUS ROG Strix Z790-F', price: 8990000, specs: 'Wi-Fi 6E, DDR5', image: 'https://product.hstatic.net/200000722513/product/rog_strix_z790-f_gaming_wifi_front_view_6784d092657e4e84b9e11690559f1396_master.png'),
  Product(id: 'm2', category: 'MAIN', name: 'MSI B760M Mortar WiFi', price: 4290000, specs: 'mATX, DDR5, Silver', image: 'https://product.hstatic.net/200000722513/product/mag_b760m_mortar_wifi_4895817a3a3d4f8a853609827602e1b9_master.png'),

  // VGA
  Product(id: 'v1', category: 'VGA', name: 'NVIDIA RTX 4090 24GB', price: 45990000, specs: '24GB GDDR6X, Khủng long', image: 'https://product.hstatic.net/200000722513/product/rog-strix-rtx4090-o24g-gaming-1_248c8b25181a4b9eb9361623577d6438_master.png'),
  Product(id: 'v2', category: 'VGA', name: 'Gigabyte RTX 4060 Ti', price: 10590000, specs: '8GB GDDR6, 3 Fan', image: 'https://product.hstatic.net/200000722513/product/gv-n406tgaming-oc-8gd_01_a29e4434b6b64f9f8e434771502479e5_master.png'),

  // RAM
  Product(id: 'r1', category: 'RAM', name: 'Corsair Vengeance RGB 32GB', price: 3290000, specs: 'DDR5 6000MHz', image: 'https://product.hstatic.net/200000722513/product/cmh32gx5m2b6000z30k_1_d6006f0003054f15a3177742d4766579_master.png'),
  
  // SSD
  Product(id: 's1', category: 'SSD', name: 'Samsung 980 Pro 1TB', price: 2500000, specs: 'NVMe Gen4, 7000MB/s', image: 'https://product.hstatic.net/200000722513/product/mz-v8p1t0bw_1_0db4707293524b918635881478144723_master.jpg'),
  
  // PSU (Nguồn)
  Product(id: 'p1', category: 'PSU', name: 'Corsair RM850x Shift', price: 3500000, specs: '850W, Gold, Modular', image: 'https://product.hstatic.net/200000722513/product/cp-9020252-na_1_9b098196144e45d8a956976646872583_master.jpg'),

  // CASE
  Product(id: 'ca1', category: 'CASE', name: 'NZXT H9 Flow White', price: 4500000, specs: '2 Mặt kính, Thoáng khí', image: 'https://product.hstatic.net/200000722513/product/h9_flow_white_1_25e83489814441228205316315573456_master.png'),
];