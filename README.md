# 📱 E-Commerce Mobile App (Flutter)

Một ứng dụng thương mại điện tử mượt mà và hiệu suất cao được phát triển bằng **Flutter**. Ứng dụng cung cấp trải nghiệm mua sắm toàn diện cho người dùng: từ việc tìm kiếm sản phẩm, săn voucher, quản lý giỏ hàng đến theo dõi tiến trình đơn hàng.

## 🚀 Tính năng nổi bật

### 🏠 1. Trang chủ (Home)
* **Carousel Banner:** Trình chiếu các sự kiện, chiến dịch khuyến mãi nổi bật.
* **Thanh tìm kiếm (Search Bar):** Giúp người dùng dễ dàng tìm kiếm sản phẩm mong muốn.
* **Kho Voucher:** Sử dụng `GridView` hiển thị danh sách các mã giảm giá hiện có.
* **Danh mục & Sản phẩm:** Giao diện trượt ngang/dọc trực quan hiển thị danh mục và danh sách sản phẩm.
* **Thao tác nhanh:** Tích hợp nút "Thêm vào giỏ hàng" ngay tại thẻ sản phẩm ở trang chủ.
* **Chi tiết sản phẩm (On-click):** * Điều hướng sang trang chi tiết với các lựa chọn phân loại (ví dụ: màu sắc).
  * Hiển thị danh sách **sản phẩm tương tự** (gợi ý theo mức giá).
  * Tích hợp tính năng **Đánh giá sản phẩm** (hiển thị và cho phép thao tác sau khi mua hàng thành công).

### 🛒 2. Giỏ hàng & Thanh toán (Cart & Checkout)
* **Quản lý giỏ hàng:** * Chọn một, nhiều hoặc tất cả sản phẩm.
  * Tùy chỉnh tăng/giảm số lượng từng mặt hàng linh hoạt.
* **Tiến hành thanh toán (Checkout):** * Kiểm tra lại danh sách sản phẩm đã chọn mua.
  * Thêm hoặc cập nhật địa chỉ nhận hàng.
  * Lựa chọn phương thức vận chuyển và phương thức thanh toán.
  * Áp dụng Voucher giảm giá trước khi chốt đơn.
  * Thực hiện "Đặt hàng" để hoàn tất quy trình.

### 🔔 3. Thông báo (Notifications)
* Thông báo tức thời khi đặt hàng thành công.
* Cập nhật liên tục tiến trình xử lý và giao hàng của đơn vị vận chuyển.

### 👤 4. Tài khoản (Account)
* **Lịch sử giao hàng:** Tra cứu lại các đơn hàng đã mua và trạng thái hiện tại.
* **Kho Voucher cá nhân:** Nơi lưu trữ mã giảm giá đã thu thập (hỗ trợ săn và lưu voucher theo các khung giờ cụ thể).
* *(Đang phát triển)* Các tính năng cá nhân hóa và quản lý tài khoản chuyên sâu khác đang được cập nhật.

---

## 🛠️ Công nghệ sử dụng (Tech Stack)

* **Framework:** Flutter (Dart)
* **Backend / Database:** Firebase (Authentication, Realtime Database) 
* **State Management:**   
  cupertino_icons: ^1.0.8
  intl: ^0.20.2
  firebase_core: ^4.2.1
  google_fonts: ^6.2.1 # font chữ
  cloud_firestore: ^6.1.0
  firebase_auth: ^6.0.2
  google_sign_in: ^6.2.1
  shared_preferences: ^2.2.3
* **Packages tiêu biểu:**
  * `carousel_slider`: Hiển thị banner trang chủ.
  * `firebase_storage`: Lưu trữ dữ liệu phiên đăng nhập/cài đặt cục bộ/dữ liệu tài khoản.

---

## ⚙️ Hướng dẫn cài đặt (Installation & Run)

Đảm bảo bạn đã cài đặt sẵn [Flutter SDK](https://docs.flutter.dev/get-started/install) trên máy tính.

1. **Clone repository này về máy:**
   ```bash
   git clone https://github.com/NguyenThiHongPhuc1911/Flutter_MyOppo

2. **Di chuyển vào thư mục dự án:**
   ```bash
   cd [tên-thư-mục-dự-án]

3. **Cải đặt các dependencies (Packages)::**
   ```bash
   flutter pub get

4. **Chạy ứng dụng(trên máy ảo hoặc thiết bị thật):**
   ```bash
   flutter run

---

## Lộ trình phát triển sắp tới (Roadmap)

   [ ] Hoàn thiện luồng tính năng nâng cao cho Account/Profile.

   [ ] Tối ưu hóa UI/UX ở phần đánh giá sản phẩm và hiệu ứng chuyển trang.

   [ ] Tích hợp cổng thanh toán trực tuyến (ZaloPay, MoMo, VNPay...).