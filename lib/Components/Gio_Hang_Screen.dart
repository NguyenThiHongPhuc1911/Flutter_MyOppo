import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'thanh_toan_screen.dart'; // Nhớ import file ThanhToanScreen bạn vừa tạo

class GioHangScreen extends StatefulWidget {
  const GioHangScreen({super.key});

  @override
  State<GioHangScreen> createState() => _GioHangScreenState();
}

class _GioHangScreenState extends State<GioHangScreen> {
  final formatter = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');

  // Biến lưu danh sách các ID của sản phẩm đang được "tick" (chọn)
  Set<String> selectedDocIds = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Giỏ hàng của bạn')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('GioHang')
            .where('user', isEqualTo: FirebaseAuth.instance.currentUser?.email ?? 'Khách')
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          var docs = snapshot.data!.docs;
          if (docs.isEmpty) return const Center(child: Text('Giỏ hàng trống'));

          // 1. TÍNH TỔNG TIỀN (Chỉ cộng tiền những món được chọn)
          double tongTien = 0;
          for (var doc in docs) {
            if (selectedDocIds.contains(doc.id)) {
              tongTien += (doc['gia'] as num) * (doc['soluong'] as num);
            }
          }

          // Kiểm tra xem có đang chọn "Tất cả" không
          bool isAllSelected = docs.isNotEmpty && selectedDocIds.length == docs.length;

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    var data = docs[index].data() as Map<String, dynamic>;
                    String docId = docs[index].id;
                    bool isSelected = selectedDocIds.contains(docId);

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      child: Row(
                        children: [
                          // 2. CHECKBOX CHO TỪNG SẢN PHẨM
                          Checkbox(
                            value: isSelected,
                            activeColor: Colors.orange,
                            onChanged: (bool? value) {
                              setState(() {
                                if (value == true) {
                                  selectedDocIds.add(docId); // Tick vào thì thêm ID vào danh sách
                                } else {
                                  selectedDocIds.remove(docId); // Bỏ tick thì xóa ID đi
                                }
                              });
                            },
                          ),

                          Expanded(
                            child: ListTile(
                              contentPadding: const EdgeInsets.only(right: 10),
                              leading: ClipRRect(
                                borderRadius: BorderRadius.circular(8), // Bo góc cho ảnh nhìn mềm mại hơn
                                child: SizedBox(
                                  width: 55,
                                  height: 55,
                                  child: (data['hinhanh'] != null && data['hinhanh'].toString().isNotEmpty)
                                      ? Image.network(
                                    data['hinhanh'],
                                    fit: BoxFit.cover, // Cắt ảnh cho vừa khung hình vuông
                                    errorBuilder: (context, error, stackTrace) =>
                                    const Icon(Icons.broken_image, color: Colors.grey), // Báo lỗi nếu link ảnh hỏng
                                  )
                                      : const Icon(Icons.smartphone, size: 40, color: Colors.orange), // Dùng lại icon nếu SP không có ảnh
                                ),
                              ),
                              title: Text(data['tensp'], style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Màu: ${data['tenmau']}'),
                                  Text(formatter.format(data['gia']), style: const TextStyle(color: Colors.red)),
                                ],
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.remove_circle_outline),
                                    onPressed: () {
                                      if (data['soluong'] > 1) {
                                        FirebaseFirestore.instance.collection('GioHang').doc(docId).update({'soluong': FieldValue.increment(-1)});
                                      } else {
                                        FirebaseFirestore.instance.collection('GioHang').doc(docId).delete();
                                        // Nếu xóa sản phẩm khỏi giỏ, ta cũng gỡ ID nó khỏi danh sách đã chọn
                                        setState(() {
                                          selectedDocIds.remove(docId);
                                        });
                                      }
                                    },
                                  ),
                                  Text('${data['soluong']}', style: const TextStyle(fontSize: 16)),
                                  IconButton(
                                    icon: const Icon(Icons.add_circle_outline),
                                    onPressed: () {
                                      FirebaseFirestore.instance.collection('GioHang').doc(docId).update({'soluong': FieldValue.increment(1)});
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // 3. THANH THANH TOÁN BÊN DƯỚI
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 5)]),
                child: Row(
                  children: [
                    // Checkbox chọn tất cả
                    Checkbox(
                      value: isAllSelected,
                      activeColor: Colors.orange,
                      onChanged: (bool? value) {
                        setState(() {
                          if (value == true) {
                            selectedDocIds = docs.map((doc) => doc.id).toSet();
                          } else {
                            selectedDocIds.clear();
                          }
                        });
                      },
                    ),
                    const Text('Tất cả'),
                    const Spacer(),

                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text('Tổng thanh toán', style: TextStyle(fontSize: 12)),
                        Text(formatter.format(tongTien), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.red)),
                      ],
                    ),
                    const SizedBox(width: 10),

                    // NÚT MUA HÀNG
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: selectedDocIds.isNotEmpty ? Colors.orange : Colors.grey,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      ),
                      onPressed: selectedDocIds.isEmpty ? null : () {
                        // Chỉ lấy những sản phẩm đã được tick chọn
                        List<Map<String, dynamic>> cartItems = docs
                            .where((doc) => selectedDocIds.contains(doc.id))
                            .map((doc) {
                          var data = doc.data() as Map<String, dynamic>;
                          data['doc_id'] = doc.id; // Truyền theo ID để tý nữa đặt hàng xong biết đường mà xoá
                          return data;
                        }).toList();

                        // Chuyển sang trang Thanh Toán
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ThanhToanScreen(
                              cartItems: cartItems,
                              tongTienGoc: tongTien,
                            ),
                          ),
                        );
                      },
                      child: Text('Mua Hàng (${selectedDocIds.length})', style: const TextStyle(color: Colors.white)),
                    )
                  ],
                ),
              )
            ],
          );
        },
      ),
    );
  }
}