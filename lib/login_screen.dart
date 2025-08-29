import 'package:flutter/material.dart';
import 'package:robot_app/home_screen.dart';
import 'package:robot_app/techy_animated_background.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'main_button.dart';

class LoginScreen extends StatefulWidget {
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final storage = FlutterSecureStorage();

  final _userController = TextEditingController();
  final _passController = TextEditingController();

  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;

  bool _loading = false;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      duration: Duration(milliseconds: 600),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(begin: Offset(0, 1), end: Offset(0, 0))
        .animate(CurvedAnimation(parent: _slideController, curve: Curves.decelerate));
    _slideController.forward();
  }

  @override
  void dispose() {
    _userController.dispose();
    _passController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() {
      _loading = true;
      _errorMsg = null;
    });

    final username = _userController.text.trim();
    final password = _passController.text;

    try {
      // Replace with your real Supabase credentials & logic
      final client = Supabase.instance.client;

      final res = await client
          .from('robots')
          .select()
          .eq('username', username)
          .eq('password', password)
          .single();

      if (res == null) {
        setState(() {
          _errorMsg = 'Invalid name or password';
          _loading = false;
        });
        return;
      }

      await storage.write(key: 'username', value: username);
      await storage.write(key: 'password', value: password);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => HomeScreen(username: username,)),
      );
    } catch (e) {
      setState(() {
        _errorMsg = 'Login failed: ${e.toString()}';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          const TechyAnimatedBackground(),
          Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: const [
                      BoxShadow(color: Colors.black54, blurRadius: 24, offset: Offset(0, 10)),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                    child: Column(
                      children: [
                        // Animated robot header
                        Padding(
                          padding: const EdgeInsets.only(top: 12, bottom: 10),
                          child: Lottie.asset('assets/robot_anim.json', height: 88),
                        ),
                        // Welcome Header
                        Text(
                          'RoBots',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.bold,
                            fontSize: 32,
                            color: Colors.white,
                            letterSpacing: 2.5,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          "Please sign in",
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 18,
                            fontWeight: FontWeight.w400,
                            fontFamily: 'Poppins',
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        TextFormField(
                          controller: _userController,
                          decoration: InputDecoration(
                            hintText: 'Robot Name',
                            hintStyle: const TextStyle(color: Colors.white60),
                            filled: true,
                            fillColor: Colors.white10,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(18),
                              borderSide: BorderSide.none,
                            ),
                            prefixIcon: Container(
                              margin: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2C2948),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.person, color: Colors.white, size: 22),
                            ),
                          ),
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 17,
                          ),
                        ),
                        const SizedBox(height: 18),
                        TextFormField(
                          obscureText: true,
                          controller: _passController,
                          decoration: InputDecoration(
                            hintText: 'Password',
                            hintStyle: const TextStyle(color: Colors.white60),
                            filled: true,
                            fillColor: Colors.white10,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(18),
                              borderSide: BorderSide.none,
                            ),
                            prefixIcon: Container(
                              margin: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2C2948),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.lock_rounded, color: Colors.white, size: 22),
                            ),
                          ),
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 17,
                          ),
                        ),
                        const SizedBox(height: 26),

                        // Error text (if needed)
                        if (_errorMsg != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: Text(
                              _errorMsg!,
                              style: const TextStyle(
                                color: Color(0xFFFF8A80),
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                        MainAppButton(
                          text: 'Log In',
                          onPressed: _loading ? null : _login,
                          loading: false, // Place loader in overlay, not in button
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Loader overlay
          if (_loading)
            Container(
              color: Colors.black.withOpacity(0.2),
              child: Center(
                child: Lottie.asset('assets/loading.json', width: 110, repeat: true),
              ),
            ),
        ],
      ),
    );
  }
}