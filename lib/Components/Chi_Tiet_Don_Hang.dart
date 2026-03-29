import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ChiTietDonHangScreen extends StatelessWidget {
  final Map<String, dynamic> orderData;
  final String orderId;

  const ChiTietDonHangScreen({super.key, required this.orderData, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');

    // Xử lý ngày tháng an toàn
    String ngayDatStr = 'Đang cập nhật';
    if (orderData['ngaydat'] != null) {
      DateTime date = (orderData['ngaydat'] as Timestamp).toDate();
      ngayDatStr = DateFormat('dd/MM/yyyy HH:mm').format(date);
    }

    // Lấy mảng sản phẩm
    List<dynamic> chiTiet = orderData['chitiet'] ?? [];

    // Xử lý tiền an toàn (Hỗ trợ cả đơn cũ và đơn mới)
    double tongTienHang = (orderData['tongtien_hang'] ?? orderData['tongtien'] ?? 0).toDouble();
    double phiVanChuyen = (orderData['phi_vanchuyen'] ?? 0).toDouble();
    double giamSp = (orderData['giam_sp'] ?? 0).toDouble();
    double giamVc = (orderData['giam_vc'] ?? 0).toDouble();
    double tongThanhToan = (orderData['tong_thanh_toan'] ?? tongTienHang).toDouble();

    return Scaffold(
      appBar: AppBar(title: const Text('Chi tiết đơn hàng')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. HEADER: MÃ ĐƠN & TRẠNG THÁI
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 5)]),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Mã đơn hàng:', style: TextStyle(color: Colors.grey)),
                      Text(orderId.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Ngày đặt:', style: TextStyle(color: Colors.grey)),
                      Text(ngayDatStr),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Trạng thái:', style: TextStyle(color: Colors.grey)),
                      Text(
                        orderData['trangthai'] ?? 'Chờ xử lý',
                        style: TextStyle(
                            color: orderData['trangthai'] == 'Đã nhận' ? Colors.green : Colors.orange,
                            fontWeight: FontWeight.bold
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 2. THÔNG TIN GIAO HÀNG
            _buildSectionTitle('Thông tin nhận hàng'),
            Card(
              child: ListTile(
                leading: const Icon(Icons.location_on, color: Colors.red),
                title: Text('${orderData['ten_nguoi_nhan'] ?? FirebaseAuth.instance.currentUser?.email ?? 'Khách'} - ${orderData['sdt_nguoi_nhan'] ?? 'Chưa cập nhật'}'),
                subtitle: Text(orderData['diachi_giaohang'] ?? 'Chưa cập nhật địa chỉ'),
              ),
            ),
            const SizedBox(height: 20),

            // 3. DANH SÁCH SẢN PHẨM
            _buildSectionTitle('Sản phẩm đã mua'),
            ...chiTiet.map((item) {
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      // Hiển thị ảnh sản phẩm
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                          width: 60, height: 60,
                          child: (item['hinhanh'] != null && item['hinhanh'].toString().isNotEmpty)
                              ? Image.network(item['hinhanh'], fit: BoxFit.cover, errorBuilder: (c, e, s) => const Icon(Icons.broken_image))
                              : const Icon(Icons.smartphone, size: 40, color: Colors.orange),
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Thông tin sản phẩm
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item['tensp'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold), maxLines: 2, overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 4),
                            Text('Màu: ${item['tenmau']} | SL: ${item['soluong']}', style: const TextStyle(color: Colors.grey, fontSize: 13)),
                            const SizedBox(height: 4),
                            Text(formatter.format(item['gia'] ?? 0), style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
            const SizedBox(height: 20),

            // 4. CHI TIẾT THANH TOÁN
            _buildSectionTitle('Chi tiết thanh toán'),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 5)]),
              child: Column(
                children: [
                  _buildPriceRow('Phương thức:', orderData['phuong_thuc_tt'] ?? 'Tiền mặt', isText: true),
                  const Divider(),
                  _buildPriceRow('Tổng tiền hàng:', formatter.format(tongTienHang)),
                  _buildPriceRow('Phí vận chuyển (${orderData['phuong_thuc_vc'] ?? 'Thường'}):', formatter.format(phiVanChuyen)),
                  if (giamSp > 0) _buildPriceRow('Voucher sản phẩm:', '- ${formatter.format(giamSp)}', isDiscount: true),
                  if (giamVc > 0) _buildPriceRow('Voucher vận chuyển:', '- ${formatter.format(giamVc)}', isDiscount: true),
                  const Divider(thickness: 1.5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Thành tiền', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      Text(formatter.format(tongThanhToan), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildPriceRow(String label, String value, {bool isDiscount = false, bool isText = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[700])),
          Text(
            value,
            style: TextStyle(
              color: isDiscount ? Colors.green : (isText ? Colors.blue : Colors.black),
              fontWeight: isText ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}