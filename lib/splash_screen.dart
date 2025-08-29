import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:robot_app/techy_animated_background.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'login_screen.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  final storage = FlutterSecureStorage();
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(vsync: this, duration: Duration(milliseconds: 400));
    _fadeAnimation = CurvedAnimation(parent: _fadeController, curve: Curves.easeIn);

    Future.delayed(Duration(seconds: 1), _checkLogin);
  }

  Future<void> _checkLogin() async {
    _fadeController.forward();
    String? username = await storage.read(key: 'username');
    String? password = await storage.read(key: 'password');
    
    await Future.delayed(Duration(seconds: 2));
    if (username != null && password != null) {
      try {
        final client = Supabase.instance.client;
        final res = await client
            .from('robots')
            .select()
            .eq('username', username)
            .eq('password', password)
            .single();

        if (res == null) {
          // Not found -> clear saved creds and go to login
          await storage.delete(key: 'username');
          await storage.delete(key: 'password');
          if (!mounted) return;
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginScreen()));
          return;
        }

        // Exists -> proceed to home
        if (!mounted) return;
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomeScreen(username: username,)));
      } catch (e) {
        // Query failed or not found -> clear saved creds and go to login
        await storage.delete(key: 'username');
        await storage.delete(key: 'password');
        if (!mounted) return;
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginScreen()));
      }
    } else {
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginScreen()));
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent, // dark theme base handled by background painter
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Full-screen animated tech/robot background
          const TechyAnimatedBackground(),
          Center(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Lottie.asset('assets/splash.json', height: 220),
                  SizedBox(height: 24),
                  Text(
                    'RoBots',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 36,
                      color: Colors.white,
                      letterSpacing: 2.5,
                    ),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}