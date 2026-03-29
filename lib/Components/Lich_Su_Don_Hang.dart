import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'Form_Danh_Gia.dart';
import 'Chi_Tiet_Don_Hang.dart';

class LichSuDonHangScreen extends StatelessWidget {
  const LichSuDonHangScreen({super.key});


  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');


    return Scaffold(
      appBar: AppBar(title: const Text('Đơn hàng của tôi')),
      body: StreamBuilder<QuerySnapshot>(
        // Gọi dữ liệu từ bảng DonHang, của user , sắp xếp ngày đặt giảm dần
        stream: FirebaseFirestore.instance
            .collection('DonHang')
            .where('user', isEqualTo: FirebaseAuth.instance.currentUser?.email ?? 'Khách')
            .orderBy('ngaydat', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('Bạn chưa có đơn hàng nào.', style: TextStyle(fontSize: 16)));
          }

          final donHangs = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: donHangs.length,
            itemBuilder: (context, index) {
              final data = donHangs[index].data() as Map<String, dynamic>;

              // Xử lý an toàn cho ngày đặt
              String ngayDatStr = 'Đang cập nhật';
              if (data['ngaydat'] != null) {
                DateTime date = (data['ngaydat'] as Timestamp).toDate();
                ngayDatStr = DateFormat('dd/MM/yyyy HH:mm').format(date);
              }

              // Lấy mảng chi tiết sản phẩm
              List<dynamic> chiTiet = data['chitiet'] ?? [];
              int tongSoSanPham = chiTiet.fold(0, (sum, item) => sum + (item['soluong'] as int));

              // Khai báo biến trangThai để dễ kiểm tra
              String trangThai = data['trangthai'] ?? 'Chờ xử lý';
              String orderId = donHangs[index].id;

              return InkWell(
                onTap: () {
                  // Chuyển sang trang Chi Tiết Đơn Hàng
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ChiTietDonHangScreen(
                        orderData: data,      // Truyền toàn bộ dữ liệu đơn hàng
                        orderId: orderId,     // Truyền mã ID đơn hàng
                      ),
                    ),
                  );
                },
                child: Card(
                  elevation: 3,
                  margin: const EdgeInsets.only(bottom: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Dòng header: Mã đơn và Trạng thái
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Mã đơn: ${orderId.substring(0, 8).toUpperCase()}',
                              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: trangThai == 'Đã nhận' ? Colors.green.shade100 : Colors.orange.shade100,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                trangThai,
                                style: TextStyle(
                                    color: trangThai == 'Đã nhận' ? Colors.green : Colors.orange,
                                    fontWeight: FontWeight.bold
                                ),
                              ),
                            ),
                          ],
                        ),
                        //đường kẻ ngang mỏng.
                        const Divider(height: 20, thickness: 1),
                
                        const Text('Chi tiết sản phẩm:', style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 10),
                        // Vòng lặp hiển thị từng sản phẩm (Tối giản nút Đánh giá)
                        ...chiTiet.map((item) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text('• ${item['tensp']} (Màu: ${item['tenmau']}) x${item['soluong']}'),
                                ),
                
                                // NÚT ĐÁNH GIÁ TỐI GIẢN (Chỉ hiện khi trạng thái là 'Đã nhận')
                                  if (trangThai == 'Đã nhận')
                                  // Gọi Widget mới tạo ở đây
                                    NutDanhGia(
                                        sanphamId: item['sanpham_id'],
                                        tensp: item['tensp']
                                    ),
                              ],
                            ),
                          );
                        }).toList(),
                        const Divider(height: 20, thickness: 1),
                        // Dòng tổng tiền và Nút "Đã nhận hàng"
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Sửa lại dòng này để nó ưu tiên đọc 'tong_thanh_toan', nếu không có thì đọc 'tongtien' (đơn cũ), không có nữa mới cho bằng 0
                            Text(
                              'Tổng: ${formatter.format(data['tong_thanh_toan'] ?? data['tongtien'] ?? 0)}',
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.red),
                            ),
                
                            // XỬ LÝ ĐIỀU KIỆN ĐÃ NHẬN HÀNG
                            // Nút này chỉ hiện khi admin/hệ thống đã cập nhật trạng thái thành "Giao hàng thành công"
                            if (trangThai.toLowerCase().contains('giao hàng thành công'))
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                                  minimumSize: Size.zero,
                                ),
                                onPressed: () async {
                                  // Cập nhật trạng thái thành "Đã nhận" trên Firebase
                                  await FirebaseFirestore.instance.collection('DonHang').doc(orderId).update({
                                    'trangthai': 'Đã nhận',
                                  });
                                },
                                child: const Text('Đã nhận hàng', style: TextStyle(color: Colors.white, fontSize: 13)),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
  // Hàm tạo nút Đánh Giá thông minh
  Widget _buildNutDanhGia(BuildContext context, String sanphamId, String tensp) {
    return StreamBuilder<QuerySnapshot>(
      // Truy vấn xem user đã đánh giá sản phẩm này chưa
      stream: FirebaseFirestore.instance
          .collection('DanhGia')
          .where('sanpham_id', isEqualTo: sanphamId)
          .where('user', isEqualTo: FirebaseAuth.instance.currentUser?.email ?? 'Khách')
          .limit(1)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2));
        }

        // Kiểm tra xem đã có dữ liệu đánh giá chưa
        bool daDanhGia = snapshot.hasData && snapshot.data!.docs.isNotEmpty;

        return InkWell(
          onTap: () {
            if (daDanhGia) {
              // NẾU ĐÃ ĐÁNH GIÁ -> Hiện cửa sổ xem lại nội dung
              var reviewData = snapshot.data!.docs.first.data() as Map<String, dynamic>;
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Đánh giá của bạn'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: List.generate(5, (index) => Icon(
                          index < (reviewData['sao'] ?? 5) ? Icons.star : Icons.star_border,
                          color: Colors.orange,
                          size: 20,
                        )),
                      ),
                      const SizedBox(height: 10),
                      Text(reviewData['noidung'] ?? 'Không có nội dung', style: const TextStyle(fontSize: 16)),
                    ],
                  ),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context), child: const Text('Đóng'))
                  ],
                ),
              );
            } else {
              // NẾU CHƯA ĐÁNH GIÁ -> Mở form nhập đánh giá
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
                builder: (context) => FormDanhGia(
                  sanphamId: sanphamId,
                  tensp: tensp,
                ),
              );
            }
          },
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                  daDanhGia ? Icons.visibility : Icons.edit_note,
                  size: 16,
                  color: daDanhGia ? Colors.green : Colors.blue
              ),
              const SizedBox(width: 4),
              Text(
                daDanhGia ? 'Xem đánh giá' : 'Đánh giá',
                style: TextStyle(
                    color: daDanhGia ? Colors.green : Colors.blue,
                    fontSize: 13,
                    fontWeight: FontWeight.bold
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
// WIDGET NÚT ĐÁNH GIÁ ĐỘC LẬP (Không bị nhấp nháy)
class NutDanhGia extends StatefulWidget {
  final String sanphamId;
  final String tensp;

  const NutDanhGia({super.key, required this.sanphamId, required this.tensp});

  @override
  State<NutDanhGia> createState() => _NutDanhGiaState();
}

class _NutDanhGiaState extends State<NutDanhGia> {
  bool isLoading = true; // Biến trạng thái chờ tải
  bool daDanhGia = false;
  Map<String, dynamic>? reviewData;

  @override
  void initState() {
    super.initState();
    _kiemTraDanhGia();
  }

  // Hàm gọi Firebase đúng 1 lần
  Future<void> _kiemTraDanhGia() async {
    try {
      var snapshot = await FirebaseFirestore.instance
          .collection('DanhGia')
          .where('sanpham_id', isEqualTo: widget.sanphamId)
          .where('user', isEqualTo: FirebaseAuth.instance.currentUser?.email ?? 'Khách')
          .limit(1)
          .get(); // Dùng get() thay vì snapshots()

      if (snapshot.docs.isNotEmpty) {
        daDanhGia = true;
        reviewData = snapshot.docs.first.data() as Map<String, dynamic>;
      }
    } catch (e) {
      print("Lỗi tải đánh giá: $e");
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false; // Tải xong, tắt loading
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Trong lúc đang tải từ Firebase, hiển thị vòng xoay cực nhỏ để giữ chỗ
    if (isLoading) {
      return const SizedBox(width: 90, height: 20);
    }

    return InkWell(
      onTap: () async {
        if (daDanhGia && reviewData != null) {
          // XEM ĐÁNH GIÁ
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Đánh giá của bạn'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: List.generate(5, (index) => Icon(
                      index < (reviewData!['sao'] ?? 5) ? Icons.star : Icons.star_border,
                      color: Colors.orange,
                      size: 20,
                    )),
                  ),
                  const SizedBox(height: 10),
                  Text(reviewData!['noidung'] ?? 'Không có nội dung', style: const TextStyle(fontSize: 16)),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Đóng'))
              ],
            ),
          );
        } else {
          // THÊM MỚI ĐÁNH GIÁ
          await showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
            builder: (context) => FormDanhGia(
              sanphamId: widget.sanphamId,
              tensp: widget.tensp,
            ),
          );

          // QUAN TRỌNG: Sau khi bạn vuốt đóng bảng đánh giá, nó sẽ tự động load lại dữ liệu để đổi thành chữ "Xem đánh giá"
          setState(() {
            isLoading = true;
          });
          await _kiemTraDanhGia();
        }
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
              daDanhGia ? Icons.visibility : Icons.edit_note,
              size: 16,
              color: daDanhGia ? Colors.green : Colors.blue
          ),
          const SizedBox(width: 4),
          Text(
            daDanhGia ? 'Xem đánh giá' : 'Đánh giá',
            style: TextStyle(
                color: daDanhGia ? Colors.green : Colors.blue,
                fontSize: 13,
                fontWeight: FontWeight.bold
            ),
          ),
        ],
      ),
    );
  }
}