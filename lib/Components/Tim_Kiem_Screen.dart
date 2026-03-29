import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'Danh_Sach_San_Pham.dart';
// Nhớ import file chứa trang Chi Tiết Sản Phẩm và Widget Products của bạn vào đây
// import 'ChiTietSanPham.dart';
// import 'DanhSachSanPham.dart';

class TimKiemScreen extends StatefulWidget {
  const TimKiemScreen({super.key});

  @override
  State<TimKiemScreen> createState() => _TimKiemScreenState();
}

class _TimKiemScreenState extends State<TimKiemScreen> {
  String tuKhoa = "";
  final formatter = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        title: TextField(
          autofocus: true, // Tự động mở bàn phím khi vào trang
          onChanged: (value) {
            setState(() {
              tuKhoa = value.toLowerCase().trim();
            });
          },
          decoration: InputDecoration(
            hintText: 'Tìm tên sản phẩm hoặc giá tiền...',
            border: InputBorder.none,
            suffixIcon: tuKhoa.isNotEmpty
                ? IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () => setState(() => tuKhoa = ""),
            )
                : null,
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('SanPham').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          // LOGIC TÌM KIẾM THÔNG MINH (Không bỏ sót)
          var ketQua = snapshot.data!.docs.where((doc) {
            var data = doc.data() as Map<String, dynamic>;
            String tenSp = (data['ten'] ?? '').toString().toLowerCase();
            String giaSp = (data['gia'] ?? '').toString(); // Đưa giá về chuỗi để tìm kiếm

            // Nếu ô tìm kiếm trống -> Hiện tất cả
            if (tuKhoa.isEmpty) return true;

            // Tìm xem từ khóa có nằm trong Tên hoặc Giá không
            return tenSp.contains(tuKhoa) || giaSp.contains(tuKhoa);
          }).toList();

          if (ketQua.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search_off, size: 80, color: Colors.grey.shade300),
                  const SizedBox(height: 10),
                  Text('Không tìm thấy "$tuKhoa"', style: const TextStyle(color: Colors.grey, fontSize: 16)),
                ],
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: ketQua.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, mainAxisSpacing: 16, crossAxisSpacing: 16, childAspectRatio: 0.75,
            ),
            itemBuilder: (context, index) {
              final data = ketQua[index].data() as Map<String, dynamic>;
              var rawPrice = data['gia'] ?? 0;

              return InkWell(
                onTap: () {
                  // Chuyển sang trang chi tiết
                },
                child: Products( // Dùng lại Widget Products của bạn
                  image: data['hinhanh'] ?? '',
                  name: data['ten'] ?? '',
                  restaurant: 'Mobile Shop',
                  price: formatter.format(rawPrice),
                  color: 'Mặc định',
                  id: ketQua[index].id,
                  giaGoc: rawPrice,
                ),
              );
            },
          );
        },
      ),
    );
  }
}