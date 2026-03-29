import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../main.dart';
import 'Auth_Service.dart';
import 'Main_Screen.dart';
import 'sign_up.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login>
{
  bool _matKhau = true;
  bool rememberMe = false;
  bool _isLoading = false; // chờ load khi đăng nhập
  //final _fullNameController = TextEditingController();
  final _emailController = TextEditingController(); // lấy dữ liệu email
  final _passwordController = TextEditingController(); // lấy dữ liệu password
  final AuthService _authService = AuthService();


  // Hàm xử lý logic đăng nhập với Firebase
  Future<void> _dangNhap() async {
    try
    {
      // 👉 đăng nhập bằng FirebaseAuth
      UserCredential userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      User? user = userCredential.user; // lấy user đã đăng nhập, object chứa thông tin người dùng đã đăng nhập

      if (user != null && context.mounted) {
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isLoggedIn', true); //lần sau mở app có thể tự đăng nhập lại.

        Navigator.of(context).pushAndRemoveUntil( // xóa hết stack cũ (không cho user back về màn hình Login).
          MaterialPageRoute(builder: (context) => MainScreen()),
              (Route<dynamic> route) => false,
        );
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        _showErrorDialog('Không tìm thấy tài khoản với email này.');
      } else if (e.code == 'wrong-password') {
        _showErrorDialog('Sai mật khẩu.');
      } else {
        _showErrorDialog('Lỗi: ${e.message}');
      }
    } catch (e) {
      _showErrorDialog('Lỗi không xác định: $e');
    }
  }


  // Hiển thị dialog lỗi
  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Lỗi'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }


  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context)
  {
    return Scaffold
      (
      body: SingleChildScrollView(
        child: Container(
          height: MediaQuery.of(context).size.height*1,
          decoration: BoxDecoration(
            image: DecorationImage(image: AssetImage("images/hinhnen.png"), fit: BoxFit.cover),
          ),
          child: Center(

            // khung login
            child: Container
              (
              margin: EdgeInsets.all(50),
              width: MediaQuery.of(context).size.width*0.75,
              height: MediaQuery.of(context).size.height*0.65,
              decoration: BoxDecoration(
                //border: Border.all(width: 1),
                borderRadius: BorderRadius.all(Radius.circular(30)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.4), // màu bóng (đen mờ)
                    spreadRadius: 5,  // độ lan bóng
                    blurRadius: 10,    // độ mờ bóng
                    offset: Offset(4, 4), // vị trí bóng (x,y)
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(15.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    //login
                    Text('Login',style: TextStyle(fontSize: 30,fontWeight: FontWeight.bold),),

                    // Don't have an account??
                    Row(
                      children: [
                        Text("Don't have an account??", style: TextStyle(fontSize: 8),),
                        TextButton(onPressed: (){
                          Navigator.push(context, MaterialPageRoute(builder: (context) => SignUp()));
                        },
                            child: Text('sign up', style: TextStyle(color: Colors.grey[700],fontSize: 8),))
                      ],
                    ),
                    const SizedBox(height: 20),

                    //account
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        prefixIcon: Icon(Icons.account_circle,size: 20,color: Colors.grey[600],),
                        hintText: 'Email Or User Name',
                        hintStyle: TextStyle(fontSize: 10,color: Colors.grey[500]),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(40),),
                      ),
                    ),
                    const SizedBox(height: 10),


                    // password
                    TextField(
                      controller: _passwordController,
                      keyboardType: TextInputType.emailAddress,
                      obscureText: _matKhau,
                      decoration: InputDecoration(
                        prefixIcon: Icon(Icons.lock,size: 20,color: Colors.grey[600],),
                        hintText: 'Password',
                        hintStyle: TextStyle(fontSize: 10,color: Colors.grey[500]),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(40),),
                        suffixIcon: IconButton
                          (
                          icon: Icon
                            (
                            _matKhau ? Icons.visibility_off : Icons.visibility,
                          ),
                          onPressed: ()
                          {
                            // toggle hiển/ẩn mật khẩu
                            setState(()
                            {
                              _matKhau = !_matKhau;
                            });
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),


                    // forget password
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(onPressed: (){},
                          child: Text('Forget password', style: TextStyle(color: Colors.grey[600],fontSize: 8),)),
                    ),

                    // button login
                    Center(
                        child: ElevatedButton(
                          // Xử lý logic đăng nhập
                          onPressed: _dangNhap,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey, // Màu nền của button
                            foregroundColor: Colors.white, // Màu chữ
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(50),
                            ),
                          ),
                          child: _isLoading
                              ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                              : Text(
                            "Log in",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                    ),
                    const SizedBox(height: 30),

                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
