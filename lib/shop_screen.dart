import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:lottie/lottie.dart';

// ---- Custom animated background for Shop ----
class ShopAnimatedBackground extends StatefulWidget {
  const ShopAnimatedBackground({super.key});
  @override
  State<ShopAnimatedBackground> createState() => _ShopAnimatedBackgroundState();
}

class _ShopAnimatedBackgroundState extends State<ShopAnimatedBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 16),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        return CustomPaint(
          painter: _ShopBgPainter(_controller.value),
          size: MediaQuery.of(context).size,
        );
      },
    );
  }
}

class _ShopBgPainter extends CustomPainter {
  final double t;
  _ShopBgPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    // Abstract waves, glows, and floating particles
    final Paint paint = Paint()..isAntiAlias = true;
    // Animated peach wave
    paint.color = Color(0xFFFFE3C1).withOpacity(0.29);
    final wave1 = Path()
      ..moveTo(0, size.height * (0.25 + 0.02 * sin(t * 2 * 3.1415)))
      ..cubicTo(
        size.width * 0.25,
        size.height * 0.20,
        size.width * 0.75,
        size.height * 0.32,
        size.width,
        size.height * (0.22 + 0.04 * cos(t * 2 * 3.1415)),
      );
    wave1.lineTo(size.width, 0);
    wave1.lineTo(0, 0);
    wave1.close();
    canvas.drawPath(wave1, paint);

    // Animated blue wave
    paint.color = Color(0xFFCDECF6).withOpacity(0.19);
    final wave2 = Path()
      ..moveTo(0, size.height * (0.80 + 0.02 * sin(t * 3.1415)))
      ..cubicTo(
        size.width * 0.1,
        size.height * 0.7,
        size.width * 0.9,
        size.height * 0.95,
        size.width,
        size.height * (0.88 + 0.02 * cos(t * 3.1415)),
      );
    wave2.lineTo(size.width, size.height);
    wave2.lineTo(0, size.height);
    wave2.close();
    canvas.drawPath(wave2, paint);

    // Glow orb
    paint.color = Color(
      0xFFF3F2FF,
    ).withOpacity(0.15 + 0.07 * sin(t * 2 * 3.1415));
    canvas.drawCircle(
      Offset(
        size.width * 0.24 + size.width * 0.12 * sin(t * 2 * 3.1415),
        size.height * 0.68,
      ),
      140 + 16 * sin(t * 2 * 3.1415),
      paint,
    );

    // Random glowing particles - sparkle effect
    for (int i = 0; i < 13; i++) {
      paint.color = Colors.white.withOpacity(0.05 + 0.11 * ((i + 3) % 5 / 5));
      final double px =
          size.width * ((i * 7271) % 100) / 100.0 +
          24 * sin(t * (0.8 + i / 11));
      final double py =
          size.height *
          (((i * 53 + 700) % 100) / 100.0 + 0.09 * cos(t * (0.6 + i / 13)));
      canvas.drawCircle(
        Offset(px, py),
        6.0 + 4 * sin(t * 2 * 3.1415 + i),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_ShopBgPainter old) => true;
}

// ---- Shop Item Widget ----
class ShopItemCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final int price;
  final VoidCallback? onBuy;
  final bool loading;
  final String? extra;
  final bool hasPrice;
  const ShopItemCard({
    super.key,
    required this.label,
    required this.icon,
    required this.price,
    required this.onBuy,
    required this.loading,
    required this.hasPrice,
    this.extra,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Material(
        color: Colors.white.withOpacity(0.06),
        elevation: 8,
        borderRadius: BorderRadius.circular(27),
        child: Container(
          width: 150,
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.bold,
                  fontSize: 19,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
              if (extra != null)
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Row(
                    spacing: 4,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        extra!,
                        style: TextStyle(
                          color: Color(0xFF8AB4F8),
                          fontWeight: FontWeight.w900,
                          fontFamily: 'Poppins',
                          fontSize: 24,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      Icon(icon, color: Color(0xFF8AB4F8), size: 34),
                    ],
                  ),
                ),
              Text(
                '$price Energy',
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  color: Colors.white70,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
                textAlign: TextAlign.center,
              ),
              TextButton(
                onPressed: loading || !hasPrice ? null : onBuy,
                child: Text(
                  hasPrice?'Buy':'No enough energy',
                  style: TextStyle(
                    color: hasPrice? Colors.white : Colors.white38,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---- Shop Offer Card ----
class ShopOfferCard extends StatelessWidget {
  final String offerName;
  final int price;
  final int batteriesNumber;
  final DateTime startTime;
  final bool claimable;
  final bool alreadyBought;
  final int secondsLeft;
  final VoidCallback? onBuy;
  final bool hasPrice;
  final bool loading;

  const ShopOfferCard({
    super.key,
    required this.offerName,
    required this.price,
    required this.batteriesNumber,
    required this.startTime,
    required this.claimable,
    required this.secondsLeft,
    required this.alreadyBought,
    required this.hasPrice,
    required this.loading,
    this.onBuy,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Material(
        color: claimable ? const Color(0xFFFFD54F).withOpacity(0.18) : Colors.white10,
        borderRadius: BorderRadius.circular(24),
        elevation: 8,
        child: Container(
          width: double.infinity,
          alignment: Alignment.center,
          padding: EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                offerName,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 20,
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 4,
                children: [
                  Text(
                    '+$batteriesNumber',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      color: Color(0xFF8AB4F8),
                      fontWeight: FontWeight.w900,
                      fontSize: 24,
                    ),
                  ),
                  Icon(Icons.battery_full_rounded, color: Color(0xFF8AB4F8), size: 34),
                ],
              ),
              SizedBox(height: 6),
              !claimable && !alreadyBought
                  ? Column(
                      children: [
                        Text(
                          'Starts at:',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            color: Colors.white70,
                            fontWeight: FontWeight.w400,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          '${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Countdown: ${formatDuration(Duration(seconds: secondsLeft))}',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            color: Colors.white70,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    )
                  : alreadyBought
                  ? Text(
                      "Bought by another user!",
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.bold,
                        color: Colors.red[300],
                        fontSize: 16,
                      ),
                    )
                  : ElevatedButton(
                      onPressed: claimable && hasPrice && !loading ? onBuy : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF2C2948),
                        shape: StadiumBorder(),
                        padding: EdgeInsets.symmetric(
                          horizontal: 30,
                          vertical: 12,
                        ),
                      ),
                      child: Text(
                        hasPrice ? "Buy for $price" : "Not enough energy",
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          color: hasPrice ? Colors.white : Colors.white38,
                        ),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }

  String formatDuration(Duration d) {
    final minutes = d.inMinutes;
    final seconds = d.inSeconds % 60;
    return "${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}";
  }
}

// ---- Full Shop Page ----
class ShopScreen extends StatefulWidget {
  final String username;
  final int userId;
  const ShopScreen({super.key, required this.username, required this.userId});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  late StreamController<Map?> _shopStream;
  late RealtimeChannel _shopChannel;
  late final RealtimeChannel _energyChannel;
  late StreamController<Map?> _energyStream;

  bool buyingBattery = false;
  bool buyingOffer = false;
  Timer? offerCountdownTimer;
  int offerSeconds = 0;

  @override
  void initState() {
    super.initState();
    _energyStream = StreamController<Map?>();
    _fetchAndListenEnergy();

    _shopStream = StreamController<Map?>();
    _fetchAndListenShop();

    // for counter
    offerCountdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {}); // Just to update countdown
    });
  }

  void _fetchAndListenShop() async {
    final supabase = Supabase.instance.client;

    // Initial fetch
    final shopData = await supabase.from('shop_state_view').select().single();
    _shopStream.add(shopData);

    // Listen to shop_prices and offers, no filter!
    _shopChannel = supabase.channel('public:shop')
      ..onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'shop_prices',
        callback: (payload) async {
          final newData = await supabase.from('shop_state_view').select().single();
          _shopStream.add(newData);
        },
      )
      ..onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'offers',
        callback: (payload) async {
          final newData = await supabase.from('shop_state_view').select().single();
          _shopStream.add(newData);
        },
      )
      ..subscribe();
  }

  void _fetchAndListenEnergy() {
    final supabase = Supabase.instance.client;
    // Initial fetch
    supabase
        .from('robots')
        .select('energy, battery')
        .eq('username', widget.username)
        .single()
        .then(_energyStream.add);

    // Listen to changes
    _energyChannel = supabase.channel('public:robots:username=eq.${widget.username}')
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
          debugPrint(payload.newRecord.toString());
          // If your payload provides 'new' as in old API:
          if ((payload.newRecord['username'] ?? '') == widget.username) {
            _energyStream.add(payload.newRecord);
          }
          // Or just always update:
          // _userStream.add(payload['new']);
        },
      )
      ..subscribe();
  }

  @override
  void dispose() {
    _energyChannel.unsubscribe();
    _energyStream.close();
    _shopChannel.unsubscribe();
    _shopStream.close();
    offerCountdownTimer?.cancel();
    super.dispose();
  }

  int buyingBatteryIndex = -1;

  Future<void> _buyBattery(int userId, int price, int batteriesNumber) async {
    setState(() => buyingBattery = true);
    final supabase = Supabase.instance.client;
    try {
      await supabase.rpc(
        'buy_battery',
        params: {
          'p_user_id': userId,
          'p_price': price,
          'p_batteries_number': batteriesNumber,
        },
      );
    } finally {
      setState(() => buyingBattery = false);
    }
  }

  Future<void> _buyOffer(int userId, int offerId) async {
    setState(() => buyingOffer = true);
    try {
      try {
        debugPrint('CALLING buy_offer with: USER $userId OFFER $offerId');
        final response = await Supabase.instance.client.rpc(
          'buy_offer',
          params: {'p_user_id': userId, 'p_offer_id': offerId},
        );
        debugPrint('buy_offer response: $response');
      } catch (e) {
        debugPrint('Error calling buy_offer: $e');
      }
    } finally {
      setState(() => buyingOffer = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          const ShopAnimatedBackground(),
          Center(
            child: StreamBuilder(
              stream: _energyStream.stream,
              builder: (context, asyncSnapshot) {
                final int energy = (asyncSnapshot.data ?? {}) ['energy'] ?? 0;
                final int battery = (asyncSnapshot.data ?? {}) ['battery'] ?? 0;

                return StreamBuilder<Map?>(
                  stream: _shopStream.stream,
                  builder: (context, snap) {
                    final shop = snap.data ?? {};
                    final batteryBundles = ((shop['battery_bundles'] ?? []) as List)
                        .map<Map<String, dynamic>>((b) => Map<String, dynamic>.from(b))
                        .toList();

                    // Offer
                    final offer = shop['offer'];
                    final currentUser = widget.username;
                    int? offerId;
                    int? offerPrice;
                    bool claimable = false, alreadyBought = false;
                    DateTime? startTime;
                    int secondsLeft = 0;
                    String offerName = "";
                    int batteriesNumber = 0;

                    if (offer != null) {
                      offerId = offer['id'];
                      offerName = offer['label'] ?? 'Special Offer';
                      offerPrice = offer['price'] ?? 8;
                      startTime = offer['start_on'] != null ? DateTime.parse(offer['start_on']) : DateTime.now();
                      batteriesNumber = offer['batteries_number'] ?? 0;
                      final boughtBy = offer['bought_by'];
                      alreadyBought =
                          boughtBy != null &&
                          boughtBy.isNotEmpty &&
                          boughtBy != currentUser;
                      final now = DateTime.now().toUtc();
                      secondsLeft = startTime.difference(now).inSeconds;
                      claimable =
                          !alreadyBought &&
                          secondsLeft <= 0 &&
                          (boughtBy == null || boughtBy == "");
                    }

                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: kToolbarHeight),

                        Text(
                          "Shop",
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.bold,
                            fontSize: 32,
                            color: Colors.white,
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Energy: $energy",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Lottie.asset(
                              "assets/energy.json",
                              height: 90,
                              repeat: true,
                            ),
                            SizedBox(width: 16),
                            Text(
                              "Battery: $battery",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Lottie.asset(
                              "assets/battery.json",
                              height: 90,
                              repeat: true,
                            ),
                          ],
                        ),

                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 18.0),
                            child: Stack(
                              children: [
                                // The GridView
                                GridView.builder(
                                  padding: const EdgeInsets.only(bottom: 36, top: 24),
                                  physics: const BouncingScrollPhysics(),
                                  itemCount: batteryBundles.length,
                                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    crossAxisSpacing: 16,
                                    mainAxisSpacing: 20,
                                    childAspectRatio: 0.67,
                                  ),
                                  itemBuilder: (context, i) {
                                    final bundle = batteryBundles[i];
                                    final label = bundle['label'] ?? 'Battery Pack';
                                    final batteriesNumber = bundle['batteries_number'] ?? 1;
                                    final price = bundle['price'] ?? 0;

                                    return ShopItemCard(
                                      label: label,
                                      extra: '+$batteriesNumber',
                                      icon: Icons.battery_full_rounded,
                                      price: price,
                                      loading: buyingBattery,
                                      hasPrice: energy >= price,
                                      onBuy: buyingBattery || energy < price
                                          ? null
                                          : () async {
                                        setState(() => buyingBattery = true);
                                        try {
                                          await _buyBattery(widget.userId, price, batteriesNumber);
                                        } finally {
                                          setState(() => buyingBattery = false);
                                        }
                                      },
                                    );
                                  },
                                ),
                                // Bottom fade
                                IgnorePointer(
                                  child: Align(
                                    alignment: Alignment.bottomCenter,
                                    child: Container(
                                      height: 36,
                                      decoration: const BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.bottomCenter,
                                          end: Alignment.topCenter,
                                          colors: [
                                            Color(0xFF0F0F0F), // match dark background
                                            Color(0x000F0F0F), // transparent
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 35),

                        // OFFER
                        if (offer != null)
                          ShopOfferCard(
                            offerName: offerName,
                            price: offerPrice!,
                            batteriesNumber: batteriesNumber,
                            startTime: startTime!,
                            claimable: claimable,
                            alreadyBought: alreadyBought,
                            secondsLeft: secondsLeft > 0 ? secondsLeft : 0,
                            loading: buyingOffer,
                            hasPrice: energy >= offerPrice,
                            onBuy: buyingOffer || !claimable || energy < offerPrice
                                ? null
                                : () async {
                                    await _buyOffer(widget.userId, offerId!);
                                  },
                          ),
                        const SizedBox(height: 30),
                        TextButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white,
                            backgroundColor: Colors.white12,
                            padding: EdgeInsets.symmetric(
                              horizontal: 22,
                              vertical: 12,
                            ),
                            shape: StadiumBorder(),
                          ),
                          icon: Icon(
                            Icons.keyboard_return_rounded,
                            color: Colors.white,
                          ),
                          label: Text(
                            "Return",
                            style: TextStyle(
                              fontFamily: "Poppins",
                              fontWeight: FontWeight.w600,
                              fontSize: 17,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        SizedBox(height: 36),
                      ],
                    );
                  },
                );
              }
            ),
          ),

          if (buyingBattery || buyingOffer)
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
