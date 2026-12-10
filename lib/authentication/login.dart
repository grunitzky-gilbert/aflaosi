import 'dart:convert';
import 'package:aflaosi/Screens/DashBoard.dart';
import 'package:aflaosi/Widgets/cartAnnes.dart';
import 'package:aflaosi/Widgets/loading_view.dart';
import 'package:aflaosi/authentication/register.dart';
import 'package:aflaosi/controller/user_provider.dart';
import 'package:aflaosi/models/user_model.dart';
import 'package:aflaosi/services/api_calls.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Widgets/custom_snackbar.dart';
import '../theme/palette.dart';
import 'package:aflaosi/Screens/forgot_password.dart';

class LoginScreen extends StatefulWidget {
  static const String routeName = '/loginScreen';
  static Route route() {
    return MaterialPageRoute(
      settings: const RouteSettings(name: routeName),
      builder: (_) => const LoginScreen(),
    );
  }

  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreen();
}

class _LoginScreen extends State<LoginScreen> {
  final TextEditingController merchant_email = TextEditingController();
  final TextEditingController merchant_password = TextEditingController();
  bool loading = false;
  final formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getUser();
  }

  @override
  void dispose() {
    merchant_email.dispose();
    merchant_password.dispose();
    super.dispose();
  }
  void _showErrorAlert(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  getUser() async {
    final prefs = await SharedPreferences.getInstance();
    call_api call_center = call_api();
    final jsonString = prefs.getString('buyer');
    if (jsonString != null) {
      Map<String, dynamic> user = jsonDecode(jsonString);
      user_model newUser = user_model.fromJson(user);
      Provider.of<userProvider>(context, listen: false).updateUser(newUser);

      bool status = await call_center.checkAccount(newUser.user_uid);

        if(!status){
          customSnackBar("LogIn Error", "Your account has been suspended. Contact admin", Palette.error);
        }else if(status){
          Get.offAll(() => HomePage());
          customSnackBar(" ", "Authentication successful", Palette.success);
        }

    }
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    return Scaffold(
          backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
           padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),

          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 450),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                 Container(
                    height: 70,
                    width: 70,
                    decoration: BoxDecoration(
                      color: Colors.deepPurple.shade50,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person,
                      size: 36,
                      color: Colors.deepPurple,
                    ),
                  ),
                  SizedBox(height: 20),
                                    const Text(
                    "Welcome Back",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Sign in to access your dashboard",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 36),
  TextFormField(
                    controller: merchant_email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your email address';
                      }
                      if (!GetUtils.isEmail(value.trim())) {
                        return 'Please enter a valid email address';
                      }
                      return null;
                    },
                    decoration: InputDecoration(
                      labelText: 'Email Address',
                      hintText: 'name@business.com',
                      prefixIcon: const Icon(
                        Icons.email_outlined,
                        color: Colors.deepPurple,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 18,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Colors.deepPurple,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                   // --- PASSWORD FIELD ---
                  TextFormField(
                    controller: merchant_password,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.done,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your password';
                      }
                      return null;
                    },
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(
                        Icons.lock_outline,
                        color: Colors.deepPurple,
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: Colors.grey.shade600,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 18,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Colors.deepPurple,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                                   // --- FORGOT PASSWORD ---
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => Get.to(() => ForgotPasswordPage()),
                      child: const Text(
                        'Forgot Password?',
                        style: TextStyle(
                          color: Colors.deepPurple,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // --- LOGIN BUTTON ---
                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        
                        if (formKey.currentState!.validate()) {
						 sign_vendor_( merchant_email.text.toString().trim(),merchant_password.text.toString().trim(),);
                        }
                      },
                      child: const Text(
                        'Login',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // --- REGISTER LINK ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Don't have an account? ",
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontSize: 14,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Get.to(() => RegisterScreen()),
                        child: const Text(
                          "Register",
                          style: TextStyle(
                            color: Colors.deepPurple,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
               
                ]
                ,
              ),
            ),
          ),
        ),
      ),
      );
  }

  Future<void> _showAlertDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return LoadingView();
      },
    );
  }

  void loader(BuildContext context) async {
    setState(() {
      loading = true;
    });

    await _showAlertDialog(context);

    // Simulate authentication
    await Future.delayed(const Duration(seconds: 20));

    setState(() {
      loading = false;
    });
  }

  sign_vendor_(String email, String pass) async {
    call_api call_center = call_api();
    final prefs = await SharedPreferences.getInstance();

    // Show loader dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return LoadingView();
      },
    );

    try {
      final value = await call_center.buyerSigin(email, pass);

      if (value['message'] == 'Login successful!') {

        final user_model userw = user_model(
          user_name: value['data']['user_name'],
          user_phone_number: value['data']['user_phone_number'],
          user_country: value['data']['user_country'],
          user_city: value['data']['user_city'],
          user_email: value['data']['user_email'],
          user_password: value['data']['user_password'],
          user_photo: value['data']['user_photo'],
          user_uid: value['data']['user_uid'],
          authorization: value['data']['authorization'],
          token: value['data']['token'],
        );

        final usrStrData = jsonEncode(userw.toMap());
        prefs.setString("buyer", usrStrData);
        Provider.of<userProvider>(context, listen: false).updateUser(userw);
        bool status = await call_center.checkAccount(value['data']['user_uid']);
        if(!status){          
          customSnackBar("LogIn Error", "Your account has been suspended. Contact admin", Palette.error);
         if (Navigator.canPop(context)) Navigator.of(context).pop();

        }else if(status){
          Get.offAll(() => HomePage());
          customSnackBar(" ", "Authentication successful", Palette.success);
          if (Navigator.canPop(context)) Navigator.of(context).pop();

        }

      } else {
        customSnackBar("LogIn Error", value['message'], Palette.error);
        if (Navigator.canPop(context)) Navigator.of(context).pop();

      }
    } catch (e) {
      Navigator.of(context).pop(); // Close loader if error
      customSnackBar("Error", e.toString(), Palette.error);
    }
  }
}
