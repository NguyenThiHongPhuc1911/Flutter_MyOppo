class Sanpham
{
  final String id;
  final String tensp;
  final String hinhsp;
  final double giasp;
  final String tendanhmuc;
  late final int soluong;


  Sanpham
      ({
    required this.id,
    required this.tensp,
    required this.hinhsp,
    required this.giasp,
    required this.tendanhmuc,
    this.soluong = 1,
  });
}
