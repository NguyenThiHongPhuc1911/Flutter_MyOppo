import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'Danh_Sach_San_Pham.dart';

class Chitietsanpham extends StatefulWidget {
  final Map<String, dynamic> data;
  final String id; // [SỬA 1] Khai báo biến id

  // [SỬA 2] Dùng 'required this.id' để gán giá trị vào biến trên
  const Chitietsanpham({super.key, required this.data, required this.id});

  @override
  State<Chitietsanpham> createState() => _ChitietsanphamState();
}

class _ChitietsanphamState extends State<Chitietsanpham> {
  bool thuGon = true;

  int selectedIndex = 0;
  List<dynamic> variants = [];

  @override
  void initState() {
    super.initState();

    print("----- DEBUG DATA MÀU SẮC -----");

    // Đổi 'MauSac' thành 'mausac' (khớp với Firebase của bạn)
    var rawData = widget.data['MauSac'];

    if (rawData == null) {
      variants = [];
    } else if (rawData is List) {
      variants = rawData.where((item) => item != null).toList();
    } else if (rawData is Map) {
      variants = rawData.values.toList();
    }
  }

  Color hexToColor(String hexString) {
    try {
      final buffer = StringBuffer();
      if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
      buffer.write(hexString.replaceFirst('#', ''));
      return Color(int.parse(buffer.toString(), radix: 16));
    } catch (e) {
      return Colors.transparent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;

    // Biến lưu ảnh gốc
    final String defaultImage = data['hinhanh'] ?? '';

    // Logic tính toán ảnh theo màu
    String currentImage = defaultImage;

    if (variants.isNotEmpty && selectedIndex < variants.length) {
      var itemMau = variants[selectedIndex];
      if (itemMau != null && itemMau['hinhanh'] != null && itemMau['hinhanh'].toString().isNotEmpty) {
        currentImage = itemMau['hinhanh'];
      }
    }

    final String name = data['ten'] ?? 'Sản phẩm';
    final String description = data['mota'] ?? 'Chưa có mô tả';

    double priceValue = double.tryParse(data['gia'].toString()) ?? 0;
    final formatCurrency = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');
    String price = formatCurrency.format(priceValue);

    final Map<String, dynamic> specs = (data['thongso'] as Map<String, dynamic>?) ?? {};

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Chi Tiết Sản Phẩm"),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(15.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // HIỂN THỊ ẢNH
                Container(
                  width: double.infinity,
                  height: 300,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: Colors.white,
                  ),
                  child: currentImage.isNotEmpty
                      ? Image.network(
                    currentImage,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.broken_image, size: 50),
                  )
                      : const Icon(Icons.image, size: 50),
                ),
                const SizedBox(height: 20),

                // Danh mục Mobile
                Container(
                  width: 150,
                  height: 50,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    border: Border.all(width: 0.5, color: Colors.grey),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    children: const [
                      SizedBox(width: 15),
                      Icon(Icons.smartphone, size: 30, color: Colors.orange),
                      SizedBox(width: 15),
                      Text('Mobile', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // HIỂN THỊ TÊN VÀ GIÁ
                Text(
                  name,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 25),
                ),
                const SizedBox(height: 10),
                Text(
                  price,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: Colors.red),
                ),
                const SizedBox(height: 20),

                // Đánh giá
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildInfoItem(Icons.star_border, '4.7'),
                    _buildInfoItem(Icons.local_shipping, 'Free'),
                    _buildInfoItem(Icons.access_time, '20 min'),
                  ],
                ),
                const SizedBox(height: 20),

                // CHỌN MÀU SẮC
                if (variants.isNotEmpty) ...[
                  const Text('Màu sắc:',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),

                  Wrap(
                    spacing: 15,
                    runSpacing: 10,
                    children: List.generate(variants.length, (index) {
                      var item = variants[index];
                      if (item == null || item['color'] == null) return const SizedBox();

                      Color colorVal = hexToColor(item['color']);
                      bool isSelected = selectedIndex == index;

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedIndex = index;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.all(3.0),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected ? Colors.black : Colors.transparent,
                              width: 2.0,
                            ),
                          ),
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: colorVal,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.grey.shade300, width: 1),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 20),
                ],

                // THÔNG SỐ KỸ THUẬT
                const Text(
                  'Thông số kỹ thuật: ',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const TabBar(
                  labelColor: Colors.orange,
                  unselectedLabelColor: Colors.grey,
                  indicatorColor: Colors.orange,
                  tabs: [
                    Tab(text: 'Cấu hình'),
                    Tab(text: 'Camera'),
                    Tab(text: 'Pin'),
                    Tab(text: 'Màn hình'),
                  ],
                ),
                const SizedBox(height: 10),

                SizedBox(
                  height: 120,
                  child: TabBarView(
                    children: [
                      _buildTechSpecs([
                        'CPU: ${specs['cpu'] ?? 'Đang cập nhật'}',
                        'RAM: ${specs['ram'] ?? 'Đang cập nhật'}',
                        'Bộ nhớ: ${specs['bonho'] ?? 'Đang cập nhật'}',
                      ]),
                      _buildTechSpecs([
                        'Camera sau: ${specs['camera_sau'] ?? 'Đang cập nhật'}',
                        'Camera trước: ${specs['camera_truoc'] ?? 'Đang cập nhật'}',
                      ]),
                      _buildTechSpecs([
                        'Pin: ${specs['pin'] ?? 'Đang cập nhật'}',
                        'Sạc: ${specs['sac'] ?? 'Đang cập nhật'}',
                      ]),
                      _buildTechSpecs([
                        'Màn hình: ${specs['manhinh'] ?? 'Đang cập nhật'}',
                        'Độ phân giải: ${specs['dophangiai'] ?? 'Đang cập nhật'}',
                      ]),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // MÔ TẢ
                const Text(
                  'Mô tả sản phẩm:',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Text(
                  description,
                  maxLines: thuGon ? 3 : null,
                  overflow: thuGon ? TextOverflow.ellipsis : TextOverflow.visible,
                  style: const TextStyle(fontSize: 16, color: Colors.grey, height: 1.5),
                ),

                GestureDetector(
                  onTap: () {
                    setState(() {
                      thuGon = !thuGon;
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Text(
                      thuGon ? 'Xem thêm' : 'Thu gọn',
                      style: const TextStyle(
                        color: Colors.orange,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),
                const Divider(thickness: 1),
                const Text(
                  'Đánh giá từ khách hàng:',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),

                // HIỂN THỊ DANH SÁCH ĐÁNH GIÁ TỪ FIREBASE
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('DanhGia')
                      .where('sanpham_id', isEqualTo: widget.id) // Lọc đúng ID của sản phẩm này
                      .orderBy('ngay_tao', descending: true) // Mới nhất xếp lên trên
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Text('Chưa có đánh giá nào cho sản phẩm này. Hãy là người đầu tiên!', style: TextStyle(color: Colors.grey)),
                      );
                    }

                    final danhGias = snapshot.data!.docs;

                    return ListView.builder(
                      shrinkWrap: true, // Quan trọng: Để ListView nằm gọn trong SingleChildScrollView
                      physics: const NeverScrollableScrollPhysics(), // Tắt cuộn của ListView con để dùng cuộn của trang chính
                      itemCount: danhGias.length,
                      itemBuilder: (context, index) {
                        var reviewData = danhGias[index].data() as Map<String, dynamic>;

                        // Format ngày tháng (An toàn xử lý null)
                        String ngayDanhGia = '';
                        if (reviewData['ngay_tao'] != null) {
                          DateTime date = (reviewData['ngay_tao'] as Timestamp).toDate();
                          ngayDanhGia = DateFormat('dd/MM/yyyy').format(date);
                        }

                        return Container(
                          margin: const EdgeInsets.only(bottom: 15),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  // Hiển thị tên User (Bảo mật 1 chút: "HongP***")
                                  Text(
                                    reviewData['user'] ?? 'Người dùng ẩn danh',
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  Text(ngayDanhGia, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                ],
                              ),
                              const SizedBox(height: 5),

                              // Hiển thị số Sao
                              Row(
                                children: List.generate(5, (starIndex) {
                                  return Icon(
                                    starIndex < (reviewData['sao'] ?? 5) ? Icons.star : Icons.star_border,
                                    color: Colors.orange,
                                    size: 16,
                                  );
                                }),
                              ),
                              const SizedBox(height: 8),

                              // Hiển thị nội dung chữ
                              Text(reviewData['noidung'] ?? '', style: const TextStyle(fontSize: 14)),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
                const SizedBox(height: 30), // Lùi 1 chút cho đỡ dính lề dưới


                const SizedBox(height: 30),
                const Divider(thickness: 5, color: Color(0xFFEEEEEE)),
                const SizedBox(height: 15),
                const Text(
                  'Sản phẩm tương tự:',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),

                // HIỂN THỊ SẢN PHẨM TƯƠNG TỰ (Cùng tầm giá +- 3 Triệu)
                SizedBox(
                  height: 260, // Chiều cao cố định cho danh sách lướt ngang
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance.collection('SanPham')
                    // Lọc giá: Lớn hơn (Giá hiện tại - 3tr) và Nhỏ hơn (Giá hiện tại + 3tr)
                        .where('gia', isGreaterThanOrEqualTo: priceValue - 3000000)
                        .where('gia', isLessThanOrEqualTo: priceValue + 3000000)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                      // Lọc bỏ chính sản phẩm đang xem ra khỏi danh sách gợi ý
                      var dsTuongTu = snapshot.data!.docs.where((doc) => doc.id != widget.id).toList();

                      if (dsTuongTu.isEmpty) {
                        return const Center(child: Text('Chưa có sản phẩm tương tự', style: TextStyle(color: Colors.grey)));
                      }

                      return ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: dsTuongTu.length,
                        itemBuilder: (context, index) {
                          var spData = dsTuongTu[index].data() as Map<String, dynamic>;
                          var rawPrice = spData['gia'] ?? 0;

                          return Container(
                            width: 160, // Chiều rộng mỗi thẻ sản phẩm
                            margin: const EdgeInsets.only(right: 15),
                            child: InkWell(
                              onTap: () {
                                // Tải lại trang chi tiết với sản phẩm mới
                                Navigator.pushReplacement(context, MaterialPageRoute(
                                    builder: (context) => Chitietsanpham(data: spData, id: dsTuongTu[index].id)
                                ));
                              },
                              child: Products( // Dùng lại file Products
                                image: spData['hinhanh'] ?? '',
                                name: spData['ten'] ?? '',
                                restaurant: 'Mobile Shop',
                                price: formatCurrency.format(rawPrice),
                                color: 'Mặc định',
                                id: dsTuongTu[index].id,
                                giaGoc: rawPrice,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),
                // ... (Bên dưới là code nút Xem thêm/Thu gọn mô tả cũ của bạn) ...
              ],
            ),
          ),
        ),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              // 1. LẤY THÔNG TIN USER ĐANG ĐĂNG NHẬP TỪ FIREBASE
              final currentUser = FirebaseAuth.instance.currentUser;

              // Kiểm tra xem đã đăng nhập chưa (Tránh lỗi Null)
              if (currentUser == null) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Vui lòng đăng nhập để thêm vào giỏ hàng!"), backgroundColor: Colors.red),
                  );
                }
                return; // Dừng lại, không chạy code bên dưới nữa
              }

              // Lấy email (gmail) của user.
              // Lời khuyên: Thực tế người ta hay dùng currentUser.uid để bảo mật và chống trùng lặp hơn là email.
              String userIdentifier = currentUser.email ?? 'Unknown_User';

              // 2. Xác định tên màu đang chọn
              String tenMauDaChon = 'Mặc định';

              if (variants.isNotEmpty && selectedIndex < variants.length) {
                var itemMau = variants[selectedIndex];
                // Đã update để phòng hờ trường hợp key là 'color' thay vì 'tenmau'
                if (itemMau is Map) {
                  tenMauDaChon = itemMau['tenmau'] ?? itemMau['color'] ?? "Màu ${selectedIndex + 1}";
                }
              }

              // 3. Lưu vào Firebase
              try {
                final gioHangRef = FirebaseFirestore.instance.collection('GioHang');

                // Kiểm tra trùng
                final querySnapshot = await gioHangRef
                    .where('user', isEqualTo: userIdentifier) //  Truyền biến email/uid vào
                    .where('sanpham', isEqualTo: widget.id)
                    .where('tenmau', isEqualTo: tenMauDaChon)
                    .get();

                if (querySnapshot.docs.isNotEmpty) {
                  // Đã có -> Tăng số lượng
                  await gioHangRef.doc(querySnapshot.docs.first.id).update({
                    'soluong': FieldValue.increment(1),
                  });
                } else {
                  // Chưa có -> Thêm mới
                  await gioHangRef.add({
                    'user': userIdentifier, //  Truyền biến email/uid vào
                    'sanpham': widget.id,
                    'tenmau': tenMauDaChon,
                    'tensp': widget.data['ten'],
                    'hinhanh': currentImage.isNotEmpty ? currentImage : widget.data['hinhanh'],
                    'gia': double.tryParse(widget.data['gia'].toString()) ?? 0,
                    'soluong': 1,
                    'ngay_them': FieldValue.serverTimestamp(),
                  });
                }

                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Đã thêm '$tenMauDaChon' vào giỏ!"), backgroundColor: Colors.green),
                  );
                }

              } catch (e) {
                print(e);
              }
            },
            child: const Text("Thêm Giỏ Hàng", style: TextStyle(fontSize: 18, color: Colors.white)),
          ),
        ),
      ),
    );
  }


  Widget _buildInfoItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: Colors.orange, size: 24),
        const SizedBox(width: 5),
        Text(text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ],
    );
  }

  Widget _buildTechSpecs(List<String> specsList) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: specsList.map((spec) => Padding(
        padding: const EdgeInsets.only(bottom: 5),
        child: Text('• $spec', style: const TextStyle(fontSize: 16)),
      )).toList(),
    );
  }
}