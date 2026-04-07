import 'package:buoi1/Components/Kho_Voucher_Screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Import Firebase Auth
import 'package:shared_preferences/shared_preferences.dart'; // Import SharedPreferences
import 'Lich_Su_Don_Hang.dart';
import 'login.dart'; // Import trang Login của bạn

class TaiKhoanScreen extends StatelessWidget {
  const TaiKhoanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. LẤY THÔNG TIN USER ĐANG ĐĂNG NHẬP
    final user = FirebaseAuth.instance.currentUser;
    final userEmail = user?.email ?? 'Chưa đăng nhập';

    return Scaffold(
      appBar: AppBar(title: const Text('Tài khoản')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const CircleAvatar(
            radius: 50,
            backgroundColor: Colors.orangeAccent,
            child: Icon(Icons.person, size: 50, color: Colors.white),
          ),
          const SizedBox(height: 10),
          Center(
            // 2. HIỂN THỊ EMAIL THẬT THAY VÌ
            child: Text(userEmail, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 30),

          _buildMenu(context, Icons.shopping_bag, 'Đơn hàng của tôi', const LichSuDonHangScreen()),
          _buildMenu(context, Icons.local_activity, 'Kho Voucher', const KhoVoucherScreen()), // Chèn link KhoVoucherScreen vào đây nếu bạn muốn
          _buildMenu(context, Icons.location_on, 'Địa chỉ giao hàng', null),
          _buildMenu(context, Icons.settings, 'Cài đặt', null),

          const SizedBox(height: 20),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade100, elevation: 0),
            onPressed: () async {
              // 3. XỬ LÝ LOGIC ĐĂNG XUẤT
              // - Đăng xuất khỏi Firebase
              await FirebaseAuth.instance.signOut();

              // - Xóa trạng thái đăng nhập trong SharedPreferences
              final SharedPreferences prefs = await SharedPreferences.getInstance();
              await prefs.setBool('isLoggedIn', false);

              // - Đẩy về trang Login và xóa sạch lịch sử trang trước đó
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const Login()),
                      (Route<dynamic> route) => false,
                );
              }
            },
            icon: const Icon(Icons.logout, color: Colors.red),
            label: const Text('Đăng xuất', style: TextStyle(color: Colors.red)),
          )
        ],
      ),
    );
  }

  Widget _buildMenu(BuildContext context, IconData icon, String title, Widget? destination) {
    return ListTile(
      leading: Icon(icon, color: Colors.orange),
      title: Text(title, style: const TextStyle(fontSize: 16)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: () {
        if (destination != null) {
          Navigator.push(context, MaterialPageRoute(builder: (context) => destination));
        }
      },
    );
  }
}