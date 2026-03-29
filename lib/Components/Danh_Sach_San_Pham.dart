import 'package:buoi1/Components/Chi_Tiet_San_Pham.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

import 'Kho_Voucher_Screen.dart';
import 'Tim_Kiem_Screen.dart';

class ProductScreen extends StatelessWidget {
  const ProductScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "OPPO Store", // Tên App của bạn
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 2. THANH TÌM KIẾM
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: InkWell(
                borderRadius: BorderRadius.circular(30),
                onTap: () {
                  // Mở trang Tìm kiếm khi bấm vào
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const TimKiemScreen()));
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.search, color: Colors.grey.shade600),
                      const SizedBox(width: 10),
                      Text('Tìm kiếm sản phẩm, mức giá...', style: TextStyle(color: Colors.grey.shade600, fontSize: 15)),
                    ],
                  ),
                ),
              ),
            ),

            // 3. CAROUSEL KHUYẾN MÃI
            SizedBox(
              height: 160,
              child: PageView(
                controller: PageController(viewportFraction: 0.9), // Giúp nhìn thấy lấp ló banner bên cạnh
                children: [
                  _buildBannerPlaceholder('GIẢM ĐẾN 50%', 'Dòng Find N3 Flip', Colors.orange.shade300),
                  _buildBannerPlaceholder('FREESHIP TOÀN QUỐC', 'Cho đơn từ 10 Triệu', Colors.blue.shade300),
                  _buildBannerPlaceholder('THU CŨ ĐỔI MỚI', 'Trợ giá lên đời 3 Triệu', Colors.red.shade300),
                ],
              ),
            ),
            const SizedBox(height: 15),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Mã Giảm Giá Hot 🔥", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red)),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const KhoVoucherScreen()));
                    },
                    child: const Text("Xem tất cả >", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                  )
                ],
              ),
            ),
            SizedBox(
              height: 120, // Cố định chiều cao cho khu vực voucher
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('Voucher').snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text('Hiện không có khuyến mãi nào.'),
                    );
                  }

                  // Lọc bỏ những voucher đã hết lượt
                  var danhSachHienThi = snapshot.data!.docs.where((doc) {
                    var vData = doc.data() as Map<String, dynamic>;
                    int soLuong = vData['soluong'] ?? 0;
                    return soLuong > 0;
                  }).toList();

                  if (danhSachHienThi.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text('Các voucher đã được phát hết!'),
                    );
                  }

                  return ListView.builder(
                    scrollDirection: Axis.horizontal, // Lướt ngang
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    itemCount: danhSachHienThi.length,
                    itemBuilder: (context, index) {
                      var vData = danhSachHienThi[index].data() as Map<String, dynamic>;
                      String docId = danhSachHienThi[index].id;

                      String loai = vData['loai'] ?? '';
                      double giamGia = (vData['giamgia'] ?? 0).toDouble();

                      // Kiểm tra xem User đã lưu/dùng chưa
                      List<dynamic> dsDaLuu = vData['nguoi_da_luu'] ?? [];
                      List<dynamic> dsDaDung = vData['nguoi_da_dung'] ?? [];
                      bool daLuu = dsDaLuu.contains(FirebaseAuth.instance.currentUser?.email ?? 'Khách');
                      bool daDung = dsDaDung.contains(FirebaseAuth.instance.currentUser?.email ?? 'Khách');

                      return Container(
                        width: 260, // Chiều rộng mỗi thẻ voucher
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        decoration: BoxDecoration(
                          color: loai == 'vanchuyen' ? Colors.blue.shade50 : Colors.red.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: loai == 'vanchuyen' ? Colors.blue.shade200 : Colors.red.shade200),
                        ),
                        child: Row(
                          children: [
                            // Phần Icon bên trái
                            Container(
                              width: 60,
                              decoration: BoxDecoration(
                                color: loai == 'vanchuyen' ? Colors.blue : Colors.red,
                                borderRadius: const BorderRadius.only(topLeft: Radius.circular(11), bottomLeft: Radius.circular(11)),
                              ),
                              child: Center(
                                child: Icon(
                                  loai == 'vanchuyen' ? Icons.local_shipping : Icons.discount,
                                  color: Colors.white,
                                  size: 30,
                                ),
                              ),
                            ),
                            // Phần thông tin và Nút bên phải
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      vData['tenvoucher'] ?? 'Voucher',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                      maxLines: 1, overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      'Giảm ${formatter.format(giamGia)}',
                                      style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 13),
                                    ),
                                    const Spacer(),
                                    SizedBox(
                                      height: 30,
                                      width: double.infinity,
                                      child: ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: daDung ? Colors.grey : (daLuu ? Colors.orange.shade200 : Colors.orange),
                                          padding: EdgeInsets.zero,
                                        ),
                                        onPressed: (daLuu || daDung) ? null : () async {
                                          // Xử lý lưu voucher vào Firebase
                                          await FirebaseFirestore.instance.collection('Voucher').doc(docId).update({
                                            'nguoi_da_luu': FieldValue.arrayUnion([FirebaseAuth.instance.currentUser?.email ?? 'Khách'])
                                          });
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              const SnackBar(content: Text('Đã lưu mã thành công!'), backgroundColor: Colors.green, duration: Duration(seconds: 1)),
                                            );
                                          }
                                        },
                                        child: Text(
                                          daDung ? 'Đã dùng' : (daLuu ? 'Đã lưu' : 'LƯU MÃ'),
                                          style: TextStyle(color: daDung ? Colors.white : (daLuu ? Colors.white : Colors.white), fontSize: 12),
                                        ),
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            const Divider(thickness: 5, color: Color(0xFFEEEEEE), height: 30),

            // ==========================================
            // PHẦN 2: DANH SÁCH SẢN PHẨM (GRID VIEW)
            // ==========================================
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text("Gợi ý cho bạn", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('SanPham').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.all(50),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                if (snapshot.hasError) {
                  return Center(child: Text("Lỗi: ${snapshot.error}"));
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text("Chưa có dữ liệu nào"));
                }

                final documents = snapshot.data!.docs;

                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: GridView.builder(
                    shrinkWrap: true, // [QUAN TRỌNG] Giúp GridView nằm gọn trong SingleChildScrollView
                    physics: const NeverScrollableScrollPhysics(), // [QUAN TRỌNG] Tắt cuộn của GridView để dùng cuộn của SingleChildScrollView
                    itemCount: documents.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 0.75,
                    ),
                    itemBuilder: (context, index) {
                      final data = documents[index].data() as Map<String, dynamic>;

                      var rawPrice = data['gia'] ?? 0;
                      String formattedPrice = formatter.format(rawPrice);

                      String colorDefault = 'Mặc định';
                      if (data['MauSac'] != null && data['MauSac'] is List) {
                        List<dynamic> listMau = data['MauSac'];
                        if (listMau.isNotEmpty) {
                          var firstColor = listMau[0];
                          if (firstColor is Map) {
                            colorDefault = firstColor['tenmau'] ?? 'Màu 1';
                          } else if (firstColor is String) {
                            colorDefault = firstColor;
                          }
                        }
                      } else if (data['tenmau'] != null) {
                        colorDefault = data['tenmau'];
                      }

                      return InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => Chitietsanpham(
                                data: data,
                                id: documents[index].id,
                              ),
                            ),
                          );
                        },
                        child: Products(
                          image: data['hinhanh'] ?? '',
                          name: data['ten'] ?? 'Chưa đặt tên',
                          restaurant: 'Mobile Shop',
                          price: formattedPrice,
                          color: colorDefault,
                          id: documents[index].id,
                          giaGoc: rawPrice,
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
  // Hàm tạo Banner (Sau này bạn có thể thay bằng Image.network)
  Widget _buildBannerPlaceholder(String title, String subtitle, Color color) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 5),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(15)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          Text(subtitle, style: const TextStyle(color: Colors.white, fontSize: 16)),
        ],
      ),
    );
  }
}

class Products extends StatelessWidget {
  final String id;
  final String image;
  final String name;
  final String restaurant;
  final String price;
  final String color;
  final dynamic giaGoc;

  const Products({
    super.key,
    required this.id,
    required this.image,
    required this.name,
    required this.restaurant,
    required this.price,
    required this.color,
    required this.giaGoc,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Center(
                child: image.isNotEmpty
                    ? Image.network(
                  image,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(Icons.broken_image,
                        size: 50, color: Colors.grey);
                  },
                )
                    : const Icon(Icons.image_not_supported, size: 50),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 4),
            Text(
              restaurant,
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  price,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Colors.red,
                  ),
                ),
                // Nút thêm vào giỏ
                themSPGioHang(
                  sanpham: id, // ID này là Document ID
                  tenmau: color,
                  tensp: name,
                  gia: giaGoc,
                  hinhanh: image
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class themSPGioHang extends StatefulWidget {
  const themSPGioHang({
    super.key,
    required this.sanpham,
    required this.tenmau,
    required this.tensp,
    required this.gia,
    required this.hinhanh,
  });

  final String sanpham, tenmau, tensp, hinhanh;
  final dynamic gia;

  @override
  State<themSPGioHang> createState() => _themSPGioHangState();
}

class _themSPGioHangState extends State<themSPGioHang> {

  Future<void> themSP() async {
    try {
      final gioHangRef = FirebaseFirestore.instance.collection('GioHang');

      // Tìm sản phẩm trùng (User + ID + Màu)
      final querySnapshot = await gioHangRef
          .where('user', isEqualTo: FirebaseAuth.instance.currentUser?.email ?? 'Khách')
          .where('sanpham', isEqualTo: widget.sanpham)
          .where('tenmau', isEqualTo: widget.tenmau)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        // Có rồi -> Cập nhật số lượng
        var docId = querySnapshot.docs.first.id;
        await gioHangRef.doc(docId).update({
          'soluong': FieldValue.increment(1),
        });
        print("Đã cập nhật số lượng (+1)");
      } else {
        // Chưa có -> Thêm mới
        await gioHangRef.add({
          'user': FirebaseAuth.instance.currentUser?.email ?? 'Khách',
          'sanpham': widget.sanpham,
          'tenmau': widget.tenmau,
          'tensp': widget.tensp,
          'hinhanh': widget.hinhanh,
          'gia': widget.gia,
          'soluong': 1,
          'ngay_them': FieldValue.serverTimestamp(),
        });
        print("Đã thêm mới vào giỏ");
      }
    } catch (e) {
      print("Lỗi lưu firebase: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        minimumSize: Size.zero,
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      onPressed: () async {
        await themSP();

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Đã thêm thành công ${widget.tensp} vào giỏ'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 1),
            ),
          );
        }
      },
      child: Container(
        width: 30,
        height: 30,
        padding: const EdgeInsets.all(6),
        decoration: const BoxDecoration(
          color: Colors.orange,
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.add, color: Colors.white, size: 16),
      ),
    );
  }
}