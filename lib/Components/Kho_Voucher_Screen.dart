import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class KhoVoucherScreen extends StatelessWidget {
  const KhoVoucherScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2, // Tạo 2 Tab
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Kho Voucher', style: TextStyle(fontWeight: FontWeight.bold)),
          elevation: 0,
          bottom: const TabBar(
            indicatorColor: Colors.white,
            indicatorWeight: 3,
            labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            tabs: [
              Tab(text: 'Miễn phí vận chuyển'),
              Tab(text: 'Giảm giá sản phẩm'),
            ],
          ),
        ),
        body: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('Voucher').snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Center(child: Text('Hiện chưa có sự kiện khuyến mãi nào.'));
            }

            var allVouchers = snapshot.data!.docs;

            // Truyền danh sách vào từng Tab tương ứng
            return TabBarView(
              children: [
                _buildDanhSachVoucher(allVouchers, 'vanchuyen'),
                _buildDanhSachVoucher(allVouchers, 'sanpham'),
              ],
            );
          },
        ),
      ),
    );
  }

  // --- HÀM XÂY DỰNG GIAO DIỆN DANH SÁCH VOUCHER ---
  Widget _buildDanhSachVoucher(List<QueryDocumentSnapshot> allVouchers, String loaiCanTim) {
    final formatter = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');

    // Lọc ra đúng loại voucher cho từng Tab
    var danhSachLoc = allVouchers.where((doc) {
      var vData = doc.data() as Map<String, dynamic>;
      return vData['loai'] == loaiCanTim;
    }).toList();

    if (danhSachLoc.isEmpty) {
      return const Center(child: Text('Không có voucher nào trong danh mục này.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: danhSachLoc.length,
      itemBuilder: (context, index) {
        var vData = danhSachLoc[index].data() as Map<String, dynamic>;
        String docId = danhSachLoc[index].id;

        double giamGia = (vData['giamgia'] ?? 0).toDouble();
        int soLuong = vData['soluong'] ?? 0;
        int? gioMoBan = vData['gio_mo_ban']; // Đọc giờ vàng từ Firebase

        // Kiểm tra User đã lưu/dùng chưa
        List<dynamic> dsDaLuu = vData['nguoi_da_luu'] ?? [];
        List<dynamic> dsDaDung = vData['nguoi_da_dung'] ?? [];
        bool daLuu = dsDaLuu.contains(FirebaseAuth.instance.currentUser?.email ?? 'Khách');
        bool daDung = dsDaDung.contains(FirebaseAuth.instance.currentUser?.email ?? 'Khách');
        bool hetHan = soLuong <= 0;

        // LOGIC GIỜ VÀNG: Kiểm tra giờ hiện tại của điện thoại
        int gioHienTai = DateTime.now().hour;
        bool chuaDenGio = gioMoBan != null && gioHienTai < gioMoBan;

        return Card(
          elevation: 3,
          margin: const EdgeInsets.only(bottom: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: IntrinsicHeight(
            child: Row(
              children: [
                // Phần màu sắc phân biệt bên trái
                Container(
                  width: 100,
                  decoration: BoxDecoration(
                    color: loaiCanTim == 'vanchuyen' ? Colors.blue : Colors.red,
                    borderRadius: const BorderRadius.only(topLeft: Radius.circular(12), bottomLeft: Radius.circular(12)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(loaiCanTim == 'vanchuyen' ? Icons.local_shipping : Icons.discount, color: Colors.white, size: 35),
                      const SizedBox(height: 5),
                      Text(loaiCanTim == 'vanchuyen' ? 'Freeship' : 'Giảm giá', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),

                // Phần thông tin bên phải
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(vData['tenvoucher'] ?? 'Voucher', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 5),
                        Text('Giảm mạnh: ${formatter.format(giamGia)}', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 5),

                        // Nếu là mã Giờ Vàng thì hiển thị Badge nhắc nhở
                        if (gioMoBan != null)
                          Container(
                            margin: const EdgeInsets.only(top: 4, bottom: 4),
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(color: Colors.orange.shade100, borderRadius: BorderRadius.circular(4)),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.timer, size: 12, color: Colors.orange),
                                const SizedBox(width: 4),
                                Text('Mở lưu lúc $gioMoBan:00', style: const TextStyle(fontSize: 11, color: Colors.orange, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),

                        // Thanh tiến độ hiển thị số lượng
                        Row(
                          children: [
                            Expanded(
                              child: LinearProgressIndicator(
                                value: soLuong > 100 ? 1.0 : soLuong / 100, // Giả sử tổng là 100 mã
                                backgroundColor: Colors.grey.shade200,
                                color: Colors.orange,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text('Còn $soLuong', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // Nút Lưu / Đã lưu / Đã dùng / Sắp mở
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  alignment: Alignment.center,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      // Đổi màu nút linh hoạt theo trạng thái
                      backgroundColor: daDung || hetHan ? Colors.grey :
                      (daLuu ? Colors.orange.shade100 :
                      (chuaDenGio ? Colors.blue.shade100 : Colors.orange)),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      minimumSize: const Size(80, 36),
                    ),
                    // Khóa nút nếu: Đã dùng, Đã lưu, Hết hạn, hoặc Chưa đến giờ mở bán
                    onPressed: (daLuu || daDung || hetHan || chuaDenGio) ? null : () async {
                      await FirebaseFirestore.instance.collection('Voucher').doc(docId).update({
                        'nguoi_da_luu': FieldValue.arrayUnion([FirebaseAuth.instance.currentUser?.email ?? 'Khách'])
                      });

                      // ScaffoldMessenger báo thành công...
                    },
                    child: Text(
                      daDung ? 'Đã dùng' :
                      hetHan ? 'Hết mã' :
                      chuaDenGio ? 'Sắp mở' :
                      daLuu ? 'Đã lưu' : 'Lưu',
                      style: TextStyle(
                          color: daDung || hetHan ? Colors.white :
                          chuaDenGio ? Colors.blue :
                          daLuu ? Colors.orange : Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.bold
                      ),
                    ),
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }
}