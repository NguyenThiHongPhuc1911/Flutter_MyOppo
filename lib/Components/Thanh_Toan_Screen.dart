import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ThanhToanScreen extends StatefulWidget {
  final List<Map<String, dynamic>> cartItems;
  final double tongTienGoc;

  const ThanhToanScreen({super.key, required this.cartItems, required this.tongTienGoc});

  @override
  State<ThanhToanScreen> createState() => _ThanhToanScreenState();
}

class _ThanhToanScreenState extends State<ThanhToanScreen> {
  final formatter = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');

  // Thông tin giao hàng (Có thể lấy từ Firebase User, ở đây đang fix cứng để demo)
  String tenNguoiNhan = "Hồng Phúc";
  String sdtNguoiNhan = "0901234567";
  String diaChi = "123 Đường Mẫu, Quận 1, TP.HCM";

  // Vận chuyển
  String phuongThucVC = "Thường";
  double phiVanChuyen = 25000;

  // Voucher đã chọn
  Map<String, dynamic>? voucherSanPham;
  Map<String, dynamic>? voucherVanChuyen;

  // Thanh toán
  String phuongThucThanhToan = "Tiền mặt khi nhận hàng (COD)";


  // Hàm tính toán chi phí
  double get totalGiamGiaSP {
    if (voucherSanPham == null) return 0;
    // Đảm bảo dùng đúng chữ 'giamgia' khớp với Firebase của bạn
    double giam = (voucherSanPham!['giamgia'] ?? 0).toDouble();
    return giam > widget.tongTienGoc ? widget.tongTienGoc : giam;
  }

  double get totalGiamGiaVC {
    if (voucherVanChuyen == null) return 0;
    // Đảm bảo dùng đúng chữ 'giamgia' khớp với Firebase của bạn
    double giam = (voucherVanChuyen!['giamgia'] ?? 0).toDouble();
    return giam > phiVanChuyen ? phiVanChuyen : giam;
  }

  double get tongThanhToan {
    double tong = widget.tongTienGoc + phiVanChuyen - totalGiamGiaSP -
        totalGiamGiaVC;
    return tong < 0 ? 0 : tong; // Đảm bảo tổng tiền không bao giờ bị âm
  }

  // Cập nhật địa chỉ
  void _capNhatDiaChi() {
    TextEditingController controller = TextEditingController(text: diaChi);
    showDialog(
      context: context,
      builder: (context) =>
          AlertDialog(
            title: const Text('Cập nhật địa chỉ'),
            content: TextField(
              controller: controller,
              decoration: const InputDecoration(hintText: 'Nhập địa chỉ mới'),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context),
                  child: const Text('Hủy')),
              ElevatedButton(
                onPressed: () {
                  setState(() => diaChi = controller.text);
                  // TODO: Bạn có thể code thêm update vào Firebase User ở đây
                  Navigator.pop(context);
                },
                child: const Text('Lưu'),
              )
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Thanh Toán')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. THÔNG TIN GIAO HÀNG
            _buildSectionTitle('Thông tin giao hàng'),
            Card(
              child: ListTile(
                leading: const Icon(Icons.location_on, color: Colors.red),
                title: Text('$tenNguoiNhan - $sdtNguoiNhan'),
                subtitle: Text(diaChi),
                trailing: IconButton(
                    icon: const Icon(Icons.edit), onPressed: _capNhatDiaChi),
              ),
            ),
            const SizedBox(height: 15),


            // 2. LIST SẢN PHẨM ĐÃ CHỌN
            _buildSectionTitle('Sản phẩm (${widget.cartItems.length})'),
            ...widget.cartItems.map((item) =>
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: Text(
                          '${item['tensp']} (${item['tenmau']}) x${item['soluong']}')),
                      Text(formatter.format(item['gia'] * item['soluong']),
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                )),
            const Divider(),


            // 3. CHỌN PHƯƠNG THỨC VẬN CHUYỂN
            _buildSectionTitle('Phương thức vận chuyển'),
            DropdownButtonFormField<String>(
              value: phuongThucVC,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: const [
                DropdownMenuItem(
                    value: "Thường", child: Text('Giao hàng thường (25.000đ)')),
                DropdownMenuItem(
                    value: "Nhanh", child: Text('Giao hàng nhanh (35.000đ)')),
                DropdownMenuItem(
                    value: "Hỏa tốc", child: Text('Hỏa tốc (70.000đ)')),
              ],
              onChanged: (value) {
                setState(() {
                  phuongThucVC = value!;
                  if (value == "Thường") phiVanChuyen = 25000;
                  if (value == "Nhanh") phiVanChuyen = 35000;
                  if (value == "Hỏa tốc") phiVanChuyen = 70000;
                });
              },
            ),
            const SizedBox(height: 15),


            // 4. ÁP DỤNG VOUCHER
            _buildSectionTitle('Voucher / Khuyến mãi'),
            InkWell(
              onTap: () => _hienThiBangChonVoucher(context),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    border: Border.all(color: Colors.orange),
                    borderRadius: BorderRadius.circular(8)),
                child: Row(
                  children: [
                    const Icon(Icons.local_activity, color: Colors.orange),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        (voucherSanPham != null || voucherVanChuyen != null)
                            ? 'Đã áp dụng voucher'
                            : 'Áp dụng voucher ở đây',
                        style: const TextStyle(
                            color: Colors.orange, fontWeight: FontWeight.bold),
                      ),
                    ),
                    // NÚT XÓA VOUCHER (Chỉ hiện khi đã chọn voucher)
                    if (voucherSanPham != null || voucherVanChuyen != null)
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            voucherSanPham = null;
                            voucherVanChuyen = null;
                          });
                        },
                        child: const Icon(Icons.cancel, color: Colors.grey),
                      )
                    else
                      const Icon(Icons.arrow_forward_ios, size: 16,
                          color: Colors.orange),
                  ],
                ),
              ),
            ),
            // Dùng trực tiếp hàm totalGiamGia để đảm bảo luôn hiển thị đúng số
            if (voucherSanPham != null)
              Text('Bạn áp dụng mã ${voucherSanPham!['tenvoucher']}',
                  style: const TextStyle(
                      color: Colors.orange, fontWeight: FontWeight.bold)),
            if (voucherVanChuyen != null)
              Text('Bạn áp dụng mã ${voucherVanChuyen!['tenvoucher']}',
                  style: const TextStyle(
                      color: Colors.green, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),


            // 5. PHƯƠNG THỨC THANH TOÁN
            _buildSectionTitle('Phương thức thanh toán'),
            Card(
              child: ListTile(
                // Đổi icon tương ứng với từng phương thức cho đẹp mắt
                leading: Icon(
                  phuongThucThanhToan.contains('Tiền mặt') ? Icons.payments :
                  phuongThucThanhToan.contains('VNPay')
                      ? Icons.qr_code_scanner
                      :
                  phuongThucThanhToan.contains('MoMo') ? Icons
                      .account_balance_wallet :
                  Icons.account_balance,
                  color: Colors.blue,
                  size: 30,
                ),
                title: Text(phuongThucThanhToan,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => _hienThiBangChonThanhToan(context),
              ),
            ),
            const SizedBox(height: 20),


            // 6. CHI TIẾT THANH TOÁN
            _buildSectionTitle('Chi tiết thanh toán'),
            _buildPriceRow('Tổng tiền hàng', widget.tongTienGoc),
            _buildPriceRow('Phí vận chuyển', phiVanChuyen),

            // Hiển thị phần voucher bị trừ ra (truyền số âm)
            if (voucherSanPham != null)
              _buildPriceRow(
                  'Voucher sản phẩm', -totalGiamGiaSP, isDiscount: true),
            if (voucherVanChuyen != null)
              _buildPriceRow(
                  'Voucher vận chuyển', -totalGiamGiaVC, isDiscount: true),

            const Divider(thickness: 1.5),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Tổng thanh toán', style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold)),
                Text(
                    formatter.format(tongThanhToan),
                    style: const TextStyle(fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.red)
                ),
              ],
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
            onPressed: () async {
              // 1. Bật vòng quay loading chờ xử lý
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => const Center(child: CircularProgressIndicator(color: Colors.orange)),
              );

              try {
                // 2. Chuẩn bị mảng chi tiết sản phẩm
                List<Map<String, dynamic>> chiTietDonHang = widget.cartItems.map((item) {
                  return {
                    'sanpham_id': item['sanpham'],
                    'tensp': item['tensp'],
                    'tenmau': item['tenmau'],
                    'gia': item['gia'],
                    'soluong': item['soluong'],
                    'hinhanh': item['hinhanh'] ?? '', // Kèm theo ảnh để hiển thị ở Lịch sử đơn hàng
                  };
                }).toList();

                // 3. LƯU ĐƠN HÀNG LÊN FIREBASE
                await FirebaseFirestore.instance.collection('DonHang').add({
                  'user': FirebaseAuth.instance.currentUser?.email ?? 'Khách', // Tên/ID User đang đăng nhập
                  'ten_nguoi_nhan': tenNguoiNhan,
                  'sdt_nguoi_nhan': sdtNguoiNhan,
                  'diachi_giaohang': diaChi,

                  // Mảng sản phẩm
                  'chitiet': chiTietDonHang,

                  // Các thông tin tài chính & Vận chuyển
                  'tongtien_hang': widget.tongTienGoc,
                  'phuong_thuc_vc': phuongThucVC,
                  'phi_vanchuyen': phiVanChuyen,

                  // Ghi nhận Voucher (Nếu có)
                  'voucher_sp': voucherSanPham != null ? voucherSanPham!['tenvoucher'] : null,
                  'giam_sp': totalGiamGiaSP,
                  'voucher_vc': voucherVanChuyen != null ? voucherVanChuyen!['tenvoucher'] : null,
                  'giam_vc': totalGiamGiaVC,

                  // Thanh toán & Tổng kết
                  'phuong_thuc_tt': phuongThucThanhToan,
                  'tong_thanh_toan': tongThanhToan,

                  // Trạng thái & Thời gian
                  'trangthai': 'Chờ xác nhận',
                  'ngaydat': FieldValue.serverTimestamp(),
                });

                // 4. TRỪ SỐ LƯỢNG VÀ KHÓA VOUCHER VỚI USER NÀY
                if (voucherSanPham != null && voucherSanPham!['doc_id'] != null) {
                  await FirebaseFirestore.instance.collection('Voucher').doc(voucherSanPham!['doc_id']).update({
                    'soluong': FieldValue.increment(-1),
                    'nguoi_da_dung': FieldValue.arrayUnion([FirebaseAuth.instance.currentUser?.email ?? 'Khách'])
                  });
                }

                if (voucherVanChuyen != null && voucherVanChuyen!['doc_id'] != null) {
                  await FirebaseFirestore.instance.collection('Voucher').doc(voucherVanChuyen!['doc_id']).update({
                    'soluong': FieldValue.increment(-1),
                    'nguoi_da_dung': FieldValue.arrayUnion([FirebaseAuth.instance.currentUser?.email ?? 'Khách'])
                  });
                }

                // 5. XÓA CÁC SẢN PHẨM VỪA MUA KHỎI GIỎ HÀNG
                for (var item in widget.cartItems) {
                  if (item['doc_id'] != null) {
                    await FirebaseFirestore.instance.collection('GioHang').doc(item['doc_id']).delete();
                  }
                }

                // 6. Đóng Dialog Loading
                if (context.mounted) Navigator.pop(context);

                // 7. Thông báo và đưa người dùng về Trang Chủ
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('🎉 Đặt hàng thành công!'),
                      backgroundColor: Colors.green,
                      duration: Duration(seconds: 2),
                    ),
                  );
                  // Dùng lệnh này để xóa toàn bộ các trang trung gian, đưa thẳng về màn hình gốc
                  Navigator.popUntil(context, (route) => route.isFirst);
                }

              } catch (e) {
                if (context.mounted) Navigator.pop(context); // Tắt loading nếu có lỗi
                print("Lỗi khi đặt hàng: $e");
              }
            },
            child: const Text('ĐẶT HÀNG', style: TextStyle(color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold)),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 10),
      child: Text(title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildPriceRow(String label, double amount,
      {bool isDiscount = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[700])),
          Text(
            formatter.format(amount),
            style: TextStyle(color: isDiscount ? Colors.green : Colors.black),
          ),
        ],
      ),
    );
  }

  // --- HÀM HIỂN THỊ BOTTOM SHEET CHỌN VOUCHER ---
  void _hienThiBangChonVoucher(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return SizedBox(
          height: MediaQuery
              .of(context)
              .size
              .height * 0.7,
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.all(15),
                child: Text('Chọn Voucher', style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('Voucher').snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                    var allVouchers = snapshot.data!.docs;

                    // BỘ LỌC TÀNG HÌNH: Lọc ra những mã ĐÃ LƯU + CHƯA DÙNG + CÒN HẠN
                    var dsVoucherKhaDung = allVouchers.where((doc) {
                      var vData = doc.data() as Map<String, dynamic>;
                      int soLuong = vData['soluong'] ?? 0;

                      // Lấy 2 mảng từ Firebase ra
                      List<dynamic> danhSachDaDung = vData['nguoi_da_dung'] ?? [];
                      List<dynamic> danhSachDaLuu = vData['nguoi_da_luu'] ?? []; // THÊM DÒNG NÀY

                      bool daDung = danhSachDaDung.contains(FirebaseAuth.instance.currentUser?.email ?? 'Khách');
                      bool daLuu = danhSachDaLuu.contains(FirebaseAuth.instance.currentUser?.email ?? 'Khách');   // THÊM DÒNG NÀY
                      bool hetHan = soLuong <= 0;

                      // ĐIỀU KIỆN CHUẨN: User PHẢI LƯU RỒI, CHƯA DÙNG, VÀ MÃ CÒN HẠN
                      return daLuu && !daDung && !hetHan;
                    }).toList();

                    // Nếu danh sách sau khi lọc trống trơn (User chưa lưu cái nào)
                    if (dsVoucherKhaDung.isEmpty) {
                      return const Center(child: Text("Bạn chưa lưu voucher nào hoặc voucher đã hết hạn.\nHãy vào Kho Voucher để lấy thêm nhé!"));
                    }

                    // Hiển thị danh sách đã được lọc
                    return ListView.builder(
                      itemCount: dsVoucherKhaDung.length,
                      itemBuilder: (context, index) {
                        var vData = dsVoucherKhaDung[index].data() as Map<String, dynamic>;
                        String docId = dsVoucherKhaDung[index].id;
                        vData['doc_id'] = docId;

                        String loai = vData['loai'];
                        double giamGia = (vData['giamgia'] ?? 0).toDouble();
                        int soLuong = vData['soluong'] ?? 0;

                        return Card(
                          margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                          child: ListTile(
                            leading: Icon(
                              loai == 'vanchuyen' ? Icons.local_shipping : Icons.discount,
                              color: loai == 'vanchuyen' ? Colors.blue : Colors.red,
                            ),
                            title: Text(vData['tenvoucher'] ?? 'Voucher'),
                            subtitle: Text('Giảm: ${formatter.format(giamGia)}\nCòn lại: $soLuong mã'),
                            trailing: ElevatedButton(
                              // Vì đã lọc hết mã lỗi rồi, nên nút này luôn luôn sáng (màu cam)
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                              onPressed: () {
                                setState(() {
                                  if (loai == 'sanpham') {
                                    voucherSanPham = vData;
                                  } else if (loai == 'vanchuyen') {
                                    voucherVanChuyen = vData;
                                  }
                                });
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Đã chọn voucher!'), duration: Duration(seconds: 1))
                                );
                              },
                              child: const Text('Dùng', style: TextStyle(color: Colors.white)),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

// --- HÀM HIỂN THỊ BOTTOM SHEET CHỌN PHƯƠNG THỨC THANH TOÁN ---
  void _hienThiBangChonThanhToan(BuildContext context) {
    // Danh sách các phương thức (Bạn có thể thêm bớt tùy ý)
    final List<Map<String, dynamic>> dsPhuongThuc = [
      {
        'ten': 'Tiền mặt khi nhận hàng (COD)',
        'icon': Icons.payments,
        'color': Colors.green
      },
      {
        'ten': 'Thanh toán qua VNPay',
        'icon': Icons.qr_code_scanner,
        'color': Colors.blue
      },
      {
        'ten': 'Thanh toán qua Ví MoMo',
        'icon': Icons.account_balance_wallet,
        'color': Colors.pink
      },
      {
        'ten': 'Chuyển khoản ngân hàng',
        'icon': Icons.account_balance,
        'color': Colors.orange
      },
    ];

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min, // Trượt lên vừa đủ danh sách
            children: [
              const Text('Chọn phương thức thanh toán',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),

              // Tạo danh sách các nút chọn
              ...dsPhuongThuc.map((pt) {
                bool isSelected = phuongThucThanhToan == pt['ten'];

                return ListTile(
                  leading: Icon(pt['icon'], color: pt['color'], size: 30),
                  title: Text(
                      pt['ten'],
                      style: TextStyle(
                        fontWeight: isSelected ? FontWeight.bold : FontWeight
                            .normal,
                        color: isSelected ? Colors.orange : Colors.black,
                      )
                  ),
                  // Nếu đang được chọn thì hiện dấu tick màu cam
                  trailing: isSelected ? const Icon(
                      Icons.check_circle, color: Colors.orange) : null,
                  onTap: () {
                    setState(() {
                      phuongThucThanhToan = pt['ten']; // Cập nhật biến state
                    });
                    Navigator.pop(context); // Đóng bảng chọn
                  },
                );
              }).toList(),
            ],
          ),
        );
      },
    );
  }
}