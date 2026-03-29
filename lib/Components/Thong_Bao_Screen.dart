import 'package:flutter/material.dart';

class ThongBaoScreen extends StatelessWidget {
  const ThongBaoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Dữ liệu tĩnh mẫu
    final List<String> thongBao = [
      "Đơn hàng của bạn đã được giao thành công!",
      "Khuyến mãi 50% cho dòng OPPO mới nhất.",
      "Sản phẩm bạn yêu thích đang có hàng lại."
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Thông báo')),
      body: ListView.separated(
        itemCount: thongBao.length,
        separatorBuilder: (context, index) => const Divider(),
        itemBuilder: (context, index) {
          return ListTile(
            leading: const CircleAvatar(
              backgroundColor: Colors.orange,
              child: Icon(Icons.notifications_active, color: Colors.white),
            ),
            title: Text(thongBao[index]),
            subtitle: const Text('Hôm nay'),
            onTap: () {},
          );
        },
      ),
    );
  }
}