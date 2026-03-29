import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'Auth_Service.dart';
import 'login.dart';

class SignUp extends StatefulWidget {
  const SignUp({super.key});

  @override
  State<SignUp> createState() => _SignUpState();
}

class _SignUpState extends State<SignUp>
{
  bool _matKhau = true;

  bool rememberMe = false;
  bool _isLoading = false;
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final AuthService _authService = AuthService();

  // Phương thức đăng ký với email/password
  Future<void> _signUpWithEmailPassword() async {
    if (_fullNameController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _passwordController.text.isEmpty ||
        _confirmPasswordController.text.isEmpty) {
      _showErrorDialog('Vui lòng nhập đầy đủ thông tin');
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      _showErrorDialog('Mật khẩu xác nhận không khớp');
      return;
    }

    if (_passwordController.text.length < 6) {
      _showErrorDialog('Mật khẩu phải có ít nhất 6 ký tự');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // SỬA LẠI CHỖ NÀY: Gọi đúng tên hàm signUpWithEmailPassword và truyền biến vào
      User? user = await _authService.signUpWithEmailPassword(
        _emailController.text.trim(),
        _passwordController.text,
      );

      // Thêm điều kiện: Phải có user trả về thì mới báo thành công
      if (user != null) {
        _showSuccessDialog('Đăng ký thành công!');
        // Chuyển về màn hình đăng nhập
        Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => Login())
        );
      } else {
        // Nếu user null (do lỗi email trùng, pass yếu,... đã in ra ở Auth_Service)
        _showErrorDialog('Đăng ký thất bại. Vui lòng kiểm tra lại!');
      }

    } catch (e) {
      _showErrorDialog(e.toString());
    } finally {
      setState(() {
        _isLoading = false;
      });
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

  // Hiển thị dialog thành công
  void _showSuccessDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Thành công'),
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
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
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
                    Text('Sign Up',style: TextStyle(fontSize: 30,fontWeight: FontWeight.bold),),

                    //Already have an account??
                    Row(
                      children: [
                        Text("Already have an account??", style: TextStyle(fontSize: 8),),
                        TextButton(onPressed: (){
                          Navigator.push(context, MaterialPageRoute(builder: (context) => Login()));
                        },
                            child: Text('sign in', style: TextStyle(color: Colors.grey[700],fontSize: 8),))
                      ],
                    ),
                    const SizedBox(height: 10),

                    //account
                    TextField(
                      controller: _fullNameController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        prefixIcon: Icon(Icons.account_circle,size: 20,color: Colors.grey[600],),
                        hintText: 'Full Name',
                        hintStyle: TextStyle(fontSize: 10,color: Colors.grey[500]),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(40),),
                      ),
                    ),
                    const SizedBox(height: 10),

                    //Email
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        prefixIcon: Icon(Icons.email,size: 20,color: Colors.grey[600],),
                        hintText: 'Email',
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

                    // confirm password
                    TextField(
                      controller: _confirmPasswordController,
                      keyboardType: TextInputType.emailAddress,
                      obscureText: _matKhau,
                      decoration: InputDecoration(
                        prefixIcon: Icon(Icons.lock,size: 20,color: Colors.grey[600],),
                        hintText: 'Confirm Password',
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
                    const SizedBox(height: 20),



                    // button login
                    Center(
                        child: ElevatedButton(
                          // Xử lý logic đăng nhập
                          onPressed: _isLoading ? null : _signUpWithEmailPassword,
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
                            "Sign up",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                    ),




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
