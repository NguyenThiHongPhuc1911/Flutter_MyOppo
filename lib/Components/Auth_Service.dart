import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  // Khởi tạo đối tượng FirebaseAuth
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // 1. Hàm Đăng Ký (Sign Up)
  Future<User?> signUpWithEmailPassword(String email, String password) async {
    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'weak-password') {
        print('Mật khẩu quá yếu.');
      } else if (e.code == 'email-already-in-use') {
        print('Email này đã được sử dụng.');
      }
      return null;
    } catch (e) {
      print('Lỗi không xác định: $e');
      return null;
    }
  }

  // 2. Hàm Đăng Nhập (Sign In)
  Future<User?> signInWithEmailPassword(String email, String password) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        print('Không tìm thấy tài khoản với email này.');
      } else if (e.code == 'wrong-password') {
        print('Sai mật khẩu.');
      }
      return null;
    }
  }

  // 3. Hàm Đăng Xuất (Sign Out)
  Future<void> signOut() async {
    await _auth.signOut();
  }

}