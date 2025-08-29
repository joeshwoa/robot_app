import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:lottie/lottie.dart';
import 'package:robot_app/login_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'shop_screen.dart';

// ------------- Custom Animated BG ---------------
class PowerfulAnimatedBackground extends StatefulWidget {
  const PowerfulAnimatedBackground({super.key});
  @override
  State<PowerfulAnimatedBackground> createState() => _PowerfulAnimatedBackgroundState();
}

class _PowerfulAnimatedBackgroundState extends State<PowerfulAnimatedBackground>
    with TickerProviderStateMixin {
  late AnimationController _ring1;
  late AnimationController _ring2;
  late AnimationController _ring3;

  @override
  void initState() {
    super.initState();
    _ring1 = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 9),
    )..repeat();
    _ring2 = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 13),
    )..repeat();
    _ring3 = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 19),
    )..repeat();
  }

  @override
  void dispose() {
    _ring1.dispose();
    _ring2.dispose();
    _ring3.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      Positioned.fill(
        child: Container(color: const Color(0xFF0F0F0F)),
      ),
      // Big rotating ring
      Positioned.fill(
        child: AnimatedBuilder(
          animation: _ring1,
          builder: (_, __) {
            return CustomPaint(
              painter: _RingPainter(
                color: const Color(0xFF8AB4F8).withOpacity(0.14),
                thickness: 52, rotation: _ring1.value * 360, radius: 200,
              ),
            );
          },
        ),
      ),
      // Small rotating ring
      Positioned.fill(
        child: AnimatedBuilder(
          animation: _ring2,
          builder: (_, __) {
            return CustomPaint(
              painter: _RingPainter(
                color: const Color(0xFF03DAC6).withOpacity(0.12),
                thickness: 32, rotation: _ring2.value * 360, radius: 120,
              ),
            );
          },
        ),
      ),
      // smallest
      Positioned.fill(
        child: AnimatedBuilder(
          animation: _ring3,
          builder: (_, __) {
            return CustomPaint(
              painter: _RingPainter(
                color: const Color(0xFFB39DDB).withOpacity(0.12), // Changed to light variant
                thickness: 36, rotation: _ring3.value * 360, radius: 65,
              ),
            );
          },
        ),
      ),
    ]);
  }
}

class _RingPainter extends CustomPainter {
  final double rotation, thickness, radius;
  final Color color;

  _RingPainter({required this.color, required this.thickness, required this.rotation, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2 - 24);
    final Rect circle = Rect.fromCircle(center: center, radius: radius);
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = thickness;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation * 3.14159 / 180);
    canvas.translate(-center.dx, -center.dy);
    canvas.drawArc(circle, 1.2, 2.7, false, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// --------------------------------------------------

class HomeScreen extends StatefulWidget {
  final String username;
  const HomeScreen({super.key, required this.username});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final RealtimeChannel _userChannel;
  late StreamController<Map?> _userStream;

  @override
  void initState() {
    super.initState();
    _userStream = StreamController<Map?>();

    _fetchAndListenUser();
  }

  void _fetchAndListenUser() {
    final supabase = Supabase.instance.client;
    // Initial fetch
    supabase
        .from('robots')
        .select()
        .eq('username', widget.username)
        .single()
        .then(_userStream.add);

    // Listen to changes
    _userChannel = supabase.channel('public:robots:username=eq.${widget.username}')
      ..onPostgresChanges(
        event: PostgresChangeEvent.all,  // Listen for insert, update, delete
        schema: 'public',
        table: 'robots',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'username',
          value: widget.username,
        ),
        callback: (payload) async {
          print(payload.newRecord);
          // If your payload provides 'new' as in old API:
          if ((payload.newRecord['username'] ?? '') == widget.username) {
            _userStream.add(payload.newRecord);
          }
          // Or just always update:
          // _userStream.add(payload['new']);
        },
      )
      ..subscribe();
  }

  @override
  void dispose() {
    _userChannel.unsubscribe();
    _userStream.close();
    super.dispose();
  }

  // -------- UI Section --------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          const PowerfulAnimatedBackground(),

          StreamBuilder<Map?>(
            stream: _userStream.stream,
            builder: (context, snap) {
              final data = snap.data;
              if (data == null) {
                return Container(
                  color: Colors.black.withOpacity(0.2),
                  child: Center(
                    child: Lottie.asset('assets/loading.json', width: 110, repeat: true),
                  ),
                );
              }
              final name = data['username'] ?? '';
              final batteries = data['battery'] ?? 0;
              final energy = data['energy'] ?? 0;
              final id = data['id'];

              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Animated Robot
                    Lottie.asset('assets/robot_anim.json', height: 180, repeat: true),
                    const SizedBox(height: 12),
                    Text(
                      name,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.bold,
                        fontSize: 28,
                        color: Colors.white,
                        letterSpacing: 1.3,
                      ),
                    ),
                    const SizedBox(height: 26),

                    // Bat & energy boxes
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _StatIconTile(
                          icon: Icons.battery_full_rounded,
                          label: "Batteries",
                          value: batteries.toString(),
                          color: const Color(0xFF8AB4F8),
                        ),
                        const SizedBox(width: 20),
                        _StatIconTile(
                          icon: Icons.bolt_rounded,
                          label: "Energy",
                          value: energy.toString(),
                          color: const Color(0xFF03DAC6),
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),

                    // Shop + Logout buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _CircleIconButton(
                          icon: Icons.shopping_bag_rounded,
                          onPressed: () {
                            Navigator.push(
                                context, MaterialPageRoute(builder: (_) => ShopScreen(username: name, userId: id,)));
                          },
                          bg: const Color(0xFF2C2948),
                          iconColor: Colors.white,
                        ),
                        const SizedBox(width: 26),
                        _CircleIconButton(
                          icon: Icons.logout_rounded,
                          onPressed: () async {
                            final storage = FlutterSecureStorage();
                            await storage.delete(key: 'username');
                            await storage.delete(key: 'password');
                            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginScreen()),);
                          },
                          bg: const Color(0xFF2C2948),
                          iconColor: Colors.white,
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ------ Home Helpers ----------

class _StatIconTile extends StatelessWidget {
  final IconData icon;
  final String label, value;
  final Color color;

  const _StatIconTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 110,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.35), blurRadius: 18, offset: const Offset(0, 8)),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.bold,
              fontSize: 22,
              color: Colors.white,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w400,
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  final VoidCallback onPressed;
  final IconData icon;
  final Color bg, iconColor;
  const _CircleIconButton({
    required this.icon,
    required this.onPressed,
    required this.bg,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bg,
      shape: const CircleBorder(),
      elevation: 6,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: IconButton(
          icon: Icon(icon, color: iconColor, size: 34),
          onPressed: onPressed,
          tooltip: '',
        ),
      ),
    );
  }
}