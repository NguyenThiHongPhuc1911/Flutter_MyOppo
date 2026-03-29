import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class FormDanhGia extends StatefulWidget {
  final String sanphamId;
  final String tensp;

  const FormDanhGia({super.key, required this.sanphamId, required this.tensp});

  @override
  State<FormDanhGia> createState() => _FormDanhGiaState();
}

class _FormDanhGiaState extends State<FormDanhGia> {
  int soSao = 5; // Mặc định 5 sao
  final TextEditingController _noiDungController = TextEditingController();

  Future<void> _guiDanhGia() async {
    if (_noiDungController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập nội dung đánh giá!')),
      );
      return;
    }

    try {
      // Lưu vào bảng DanhGia trên Firebase
      await FirebaseFirestore.instance.collection('DanhGia').add({
        'sanpham_id': widget.sanphamId,
        'user': FirebaseAuth.instance.currentUser?.email ?? 'Khách', // Tên user đang đăng nhập (giữ nguyên theo logic cũ)
        'sao': soSao,
        'noidung': _noiDungController.text.trim(),
        'ngay_tao': FieldValue.serverTimestamp(),
      });

      if (context.mounted) {
        Navigator.pop(context); // Đóng form
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cảm ơn bạn đã đánh giá!'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      print("Lỗi gửi đánh giá: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Padding này giúp form bị đẩy lên khi bàn phím xuất hiện
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20, right: 20, top: 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min, // Chỉ chiếm không gian vừa đủ
        children: [
          Text('Đánh giá: ${widget.tensp}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 15),

          // Hiển thị 5 ngôi sao để chọn
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              return IconButton(
                icon: Icon(
                  index < soSao ? Icons.star : Icons.star_border,
                  color: Colors.orange,
                  size: 35,
                ),
                onPressed: () {
                  setState(() {
                    soSao = index + 1; // Chọn số sao
                  });
                },
              );
            }),
          ),

          const SizedBox(height: 10),

          // Ô nhập nội dung
          TextField(
            controller: _noiDungController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Sản phẩm này thế nào? Hãy chia sẻ nhé...',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),

          const SizedBox(height: 15),

          // Nút gửi
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              onPressed: _guiDanhGia,
              child: const Text('GỬI ĐÁNH GIÁ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}