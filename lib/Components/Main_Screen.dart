import 'package:flutter/material.dart';
import 'Danh_Sach_San_Pham.dart';
import 'Gio_Hang_Screen.dart';
import 'Thong_Bao_Screen.dart';
import 'Tai_Khoan_Screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  // Danh sách các màn hình tương ứng với các tab
  final List<Widget> _screens = [
    const ProductScreen(), // Dùng file DanhSachSanPham của bạn làm Trang chủ
    const GioHangScreen(),
    const ThongBaoScreen(),
    const TaiKhoanScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index; // Chuyển đổi tab
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex], // Hiển thị màn hình theo index
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed, // Cố định các tab
        selectedItemColor: Colors.orange, // Màu chủ đạo của bạn
        unselectedItemColor: Colors.grey,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Trang chủ'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: 'Giỏ hàng'),
          BottomNavigationBarItem(icon: Icon(Icons.notifications), label: 'Thông báo'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Tài khoản'),
        ],
      ),
    );
  }
}