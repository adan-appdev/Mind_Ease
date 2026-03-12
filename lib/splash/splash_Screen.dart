import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mind_ease_ui/auth/LoginScreen.dart';
import 'package:mind_ease_ui/screens/main_navigation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // ====== Durasi (kamu bisa tweak) ======
  static const _shakePhase = Duration(milliseconds: 1400);
  static const _splitDuration = Duration(milliseconds: 1300);
  static const _growthDuration = Duration(milliseconds: 1600);
  static const _holdAfter = Duration(milliseconds: 900);

  late final AnimationController _shakeController;
  late final AnimationController _splitController;
  late final AnimationController _growthController;
  late final AnimationController _floatController;

  late final Animation<double> _shakeAnimation;
  late final Animation<double> _splitAnimation;
  late final Animation<double> _growthAnimation;
  late final Animation<Color?> _brainColorAnimation;

  @override
  void initState() {
    super.initState();

    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
    );
    _shakeAnimation =
        Tween<double>(begin: -2.5, end: 2.5).animate(_shakeController);

    _splitController = AnimationController(
      vsync: this,
      duration: _splitDuration,
    );
    _splitAnimation = CurvedAnimation(
      parent: _splitController,
      curve: Curves.easeInOutCubic,
    );

    _growthController = AnimationController(
      vsync: this,
      duration: _growthDuration,
    );
    _growthAnimation = CurvedAnimation(
      parent: _growthController,
      curve: Curves.easeOutBack,
    );

    _brainColorAnimation = ColorTween(
      begin: const Color(0xFFFF6B6B),
      end: const Color(0xFFEAF4FF),
    ).animate(_splitController);

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat(reverse: true);

    _startSequence();
  }

  Future<void> _startSequence() async {
    _shakeController.repeat(reverse: true);
    await Future.delayed(_shakePhase);

    _shakeController.stop();
    _shakeController.reset();

    await _splitController.forward();

    await Future.delayed(const Duration(milliseconds: 180));
    await _growthController.forward();

    await Future.delayed(_holdAfter);

    if (!mounted) return;

    final session = Supabase.instance.client.auth.currentSession;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) =>
            session != null ? const MainNavigation() : const LoginScreen(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 320),
      ),
    );
  }

  @override
  void dispose() {
    _shakeController.dispose();
    _splitController.dispose();
    _growthController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFF051636);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: backgroundColor,
        body: Stack(
          children: [
            // Background biru
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF051636),
                      Color(0xFF0B3A8D),
                      Color(0xFF0AA6C6),
                    ],
                  ),
                ),
              ),
            ),

            // Glow bokeh
            Positioned.fill(
              child: CustomPaint(
                painter: _GlowPainter(progress: _floatController),
              ),
            ),

            // ikon daun/pohon floating
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _floatController,
                builder: (context, _) {
                  final t = _floatController.value;
                  return Stack(
                    children: [
                      _floatingIcon(
                        t: t,
                        left: 24,
                        top: 110,
                        icon: Icons.eco_rounded,
                        size: 34,
                        color: const Color(0xFF00E676).withOpacity(0.28),
                        drift: 10,
                      ),
                      _floatingIcon(
                        t: t,
                        right: 26,
                        top: 150,
                        icon: Icons.park_rounded,
                        size: 44,
                        color: Colors.white.withOpacity(0.10),
                        drift: 12,
                      ),
                      _floatingIcon(
                        t: t,
                        left: 22,
                        bottom: 140,
                        icon: Icons.forest_rounded,
                        size: 52,
                        color: const Color(0xFF00C2A8).withOpacity(0.16),
                        drift: 14,
                      ),
                      _floatingIcon(
                        t: t,
                        right: 18,
                        bottom: 170,
                        icon: Icons.eco_rounded,
                        size: 30,
                        color: const Color(0xFF9C27B0).withOpacity(0.14),
                        drift: 10,
                      ),
                    ],
                  );
                },
              ),
            ),

            // Konten utama
            Center(
              child: SizedBox(
                width: 320,
                height: 390,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Glass card background
                    ClipRRect(
                      borderRadius: BorderRadius.circular(32),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                        child: Container(
                          width: 290,
                          height: 330,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.06),
                            border:
                                Border.all(color: Colors.white.withOpacity(0.16)),
                            borderRadius: BorderRadius.circular(32),
                          ),
                        ),
                      ),
                    ),

                    // Tree (growth)
                    Positioned(
                      bottom: 120,
                      child: AnimatedBuilder(
                        animation: _growthAnimation,
                        builder: (context, _) {
                          return RepaintBoundary(
                            child: CustomPaint(
                              size: const Size(300, 110),
                              painter: TreePainter(progress: _growthAnimation.value),
                            ),
                          );
                        },
                      ),
                    ),

                    // Brain hemispheres (shake + split + color)
                    AnimatedBuilder(
                      animation: Listenable.merge([_shakeController, _splitController]),
                      builder: (context, _) {
                        final shakeX =
                            _shakeController.isAnimating ? _shakeAnimation.value : 0.0;
                        final splitVal = _splitAnimation.value * 38.0;

                        return Transform.translate(
                          offset: Offset(shakeX, 0),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Transform.translate(
                                offset: Offset(-splitVal, 0),
                                child: RepaintBoundary(
                                  child: CustomPaint(
                                    size: const Size(210, 210),
                                    painter: BrainHemispherePainter(
                                      isLeft: true,
                                      color: _brainColorAnimation.value ??
                                          const Color(0xFFEAF4FF),
                                    ),
                                  ),
                                ),
                              ),
                              Transform.translate(
                                offset: Offset(splitVal, 0),
                                child: RepaintBoundary(
                                  child: CustomPaint(
                                    size: const Size(210, 210),
                                    painter: BrainHemispherePainter(
                                      isLeft: false,
                                      color: _brainColorAnimation.value ??
                                          const Color(0xFFEAF4FF),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),

                    // Heart + leaf (growth)
                    Positioned(
                      top: 92,
                      child: AnimatedBuilder(
                        animation: _growthAnimation,
                        builder: (context, _) {
                          return Transform.scale(
                            scale: _growthAnimation.value,
                            child: Opacity(
                              opacity: _growthAnimation.value.clamp(0.0, 1.0),
                              child: RepaintBoundary(
                                child: CustomPaint(
                                  size: const Size(90, 90),
                                  painter: HeartLeafPainter(),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    // Title + tagline
                    Positioned(
                      bottom: 36,
                      child: AnimatedBuilder(
                        animation: _growthAnimation,
                        builder: (context, _) {
                          return Opacity(
                            opacity: _growthAnimation.value.clamp(0.0, 1.0),
                            child: Transform.translate(
                              offset: Offset(0, 18 * (1 - _growthAnimation.value)),
                              child: Column(
                                children: [
                                  const Text(
                                    "MindEase",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 34,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 1.0,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    "Tenangkan hati, jernihkan pikiran",
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.78),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  const SizedBox(
                                    width: 26,
                                    height: 26,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.6,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _floatingIcon({
    required double t,
    double? left,
    double? right,
    double? top,
    double? bottom,
    required IconData icon,
    required double size,
    required Color color,
    required double drift,
  }) {
    final dy = math.sin(t * math.pi * 2) * drift;
    return Positioned(
      left: left,
      right: right,
      top: top != null ? top + dy : null,
      bottom: bottom != null ? bottom + dy : null,
      child: Icon(icon, size: size, color: color),
    );
  }
}

// ======== GLOW BACKGROUND PAINTER ========

class _GlowPainter extends CustomPainter {
  final Animation<double> progress;
  _GlowPainter({required this.progress}) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;

    void glow(Offset c, double r, Color color) {
      final paint = Paint()
        ..color = color
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r / 2);
      canvas.drawCircle(c, r, paint);
    }

    glow(
      Offset(size.width * 0.20, size.height * (0.25 + 0.02 * math.sin(t * math.pi * 2))),
      95,
      const Color(0xFF4A66FF).withOpacity(0.18),
    );
    glow(
      Offset(size.width * 0.78, size.height * (0.28 + 0.02 * math.cos(t * math.pi * 2))),
      115,
      const Color(0xFF00E676).withOpacity(0.10),
    );
    glow(
      Offset(size.width * 0.55, size.height * 0.76),
      130,
      const Color(0xFF00C2A8).withOpacity(0.10),
    );
    glow(
      Offset(size.width * 0.30, size.height * 0.82),
      95,
      const Color(0xFF9C27B0).withOpacity(0.10),
    );
  }

  @override
  bool shouldRepaint(covariant _GlowPainter oldDelegate) => false;
}

// ======== PAINTERS (yang sebelumnya belum ada) ========

class TreePainter extends CustomPainter {
  final double progress; // 0..1
  TreePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final p = progress.clamp(0.0, 1.0);
    final center = Offset(size.width / 2, size.height);

    // trunk
    final trunkPaint = Paint()
      ..color = const Color(0xFFEAF4FF).withOpacity(0.20 * p)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    final trunkTop = Offset(center.dx, size.height - (70 * p));
    canvas.drawLine(center, trunkTop, trunkPaint);

    // branches
    final branchPaint = Paint()
      ..color = const Color(0xFF00C2A8).withOpacity(0.16 * p)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    void branch(double dir, double len, double up) {
      final end = Offset(
        trunkTop.dx + (len * dir * p),
        trunkTop.dy - (up * p),
      );
      final path = Path()
        ..moveTo(trunkTop.dx, trunkTop.dy)
        ..quadraticBezierTo(
          trunkTop.dx + (len * dir * 0.35 * p),
          trunkTop.dy - (up * 0.35 * p),
          end.dx,
          end.dy,
        );
      canvas.drawPath(path, branchPaint);
    }

    branch(-1, 70, 32);
    branch(1, 70, 32);
    branch(-1, 42, 18);
    branch(1, 42, 18);

    // leaves dots
    final leafPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = const Color(0xFF00E676).withOpacity(0.10 * p);

    final rnd = <Offset>[
      Offset(trunkTop.dx - 70, trunkTop.dy - 38),
      Offset(trunkTop.dx - 48, trunkTop.dy - 50),
      Offset(trunkTop.dx - 20, trunkTop.dy - 58),
      Offset(trunkTop.dx + 18, trunkTop.dy - 58),
      Offset(trunkTop.dx + 46, trunkTop.dy - 50),
      Offset(trunkTop.dx + 68, trunkTop.dy - 38),
    ];

    for (final o in rnd) {
      canvas.drawCircle(o, 10 * p, leafPaint);
      canvas.drawCircle(o.translate(10, -6), 6 * p, leafPaint);
    }
  }

  @override
  bool shouldRepaint(covariant TreePainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class BrainHemispherePainter extends CustomPainter {
  final bool isLeft;
  final Color color;

  BrainHemispherePainter({required this.isLeft, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.save();

    // Mirror untuk kanan
    if (!isLeft) {
      canvas.translate(w, 0);
      canvas.scale(-1, 1);
    }

    final fill = Paint()
      ..color = color.withOpacity(0.95)
      ..style = PaintingStyle.fill;

    final stroke = Paint()
      ..color = const Color(0xFF00C2A8).withOpacity(0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // Bentuk “blob” hemisphere
    final path = Path();
    path.moveTo(w * 0.52, h * 0.15);
    path.quadraticBezierTo(w * 0.15, h * 0.12, w * 0.12, h * 0.42);
    path.quadraticBezierTo(w * 0.10, h * 0.78, w * 0.45, h * 0.88);
    path.quadraticBezierTo(w * 0.66, h * 0.93, w * 0.70, h * 0.78);
    path.quadraticBezierTo(w * 0.78, h * 0.58, w * 0.70, h * 0.42);
    path.quadraticBezierTo(w * 0.62, h * 0.24, w * 0.52, h * 0.15);
    path.close();

    canvas.drawPath(path, fill);

    // garis “lipatan” otak
    final foldPaint = Paint()
      ..color = const Color(0xFF051636).withOpacity(0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    void fold(List<Offset> pts) {
      final p = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (int i = 1; i < pts.length; i++) {
        p.quadraticBezierTo(
          (pts[i - 1].dx + pts[i].dx) / 2,
          (pts[i - 1].dy + pts[i].dy) / 2,
          pts[i].dx,
          pts[i].dy,
        );
      }
      canvas.drawPath(p, foldPaint);
    }

    fold([
      Offset(w * 0.25, h * 0.30),
      Offset(w * 0.48, h * 0.26),
      Offset(w * 0.56, h * 0.40),
      Offset(w * 0.34, h * 0.44),
    ]);

    fold([
      Offset(w * 0.22, h * 0.50),
      Offset(w * 0.46, h * 0.48),
      Offset(w * 0.60, h * 0.62),
      Offset(w * 0.36, h * 0.66),
    ]);

    fold([
      Offset(w * 0.26, h * 0.72),
      Offset(w * 0.44, h * 0.70),
      Offset(w * 0.56, h * 0.78),
      Offset(w * 0.40, h * 0.82),
    ]);

    // outline tipis
    canvas.drawPath(path, stroke);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant BrainHemispherePainter oldDelegate) =>
      oldDelegate.isLeft != isLeft || oldDelegate.color != color;
}

class HeartLeafPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Heart gradient
    final heartRect = Rect.fromLTWH(0, 0, w, h);
    final heartPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF00C2A8), Color(0xFF9C27B0)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(heartRect)
      ..style = PaintingStyle.fill;

    // Heart shape
    final heart = Path();
    heart.moveTo(w * 0.50, h * 0.78);
    heart.cubicTo(w * 0.18, h * 0.58, w * 0.16, h * 0.34, w * 0.32, h * 0.26);
    heart.cubicTo(w * 0.42, h * 0.20, w * 0.48, h * 0.26, w * 0.50, h * 0.30);
    heart.cubicTo(w * 0.52, h * 0.26, w * 0.58, h * 0.20, w * 0.68, h * 0.26);
    heart.cubicTo(w * 0.84, h * 0.34, w * 0.82, h * 0.58, w * 0.50, h * 0.78);
    heart.close();

    // shadow glow
    canvas.drawShadow(
      heart,
      const Color(0xFF00E676).withOpacity(0.18),
      8,
      false,
    );

    canvas.drawPath(heart, heartPaint);

    // Leaf (small) on top
    final leafPaint = Paint()
      ..color = const Color(0xFF00E676).withOpacity(0.85)
      ..style = PaintingStyle.fill;

    final leaf = Path();
    leaf.moveTo(w * 0.56, h * 0.18);
    leaf.quadraticBezierTo(w * 0.82, h * 0.12, w * 0.78, h * 0.34);
    leaf.quadraticBezierTo(w * 0.70, h * 0.52, w * 0.56, h * 0.44);
    leaf.quadraticBezierTo(w * 0.44, h * 0.36, w * 0.56, h * 0.18);
    leaf.close();

    canvas.drawPath(leaf, leafPaint);

    // leaf vein
    final veinPaint = Paint()
      ..color = const Color(0xFF051636).withOpacity(0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    final vein = Path()
      ..moveTo(w * 0.56, h * 0.20)
      ..quadraticBezierTo(w * 0.70, h * 0.30, w * 0.72, h * 0.42);
    canvas.drawPath(vein, veinPaint);
  }

  @override
  bool shouldRepaint(covariant HeartLeafPainter oldDelegate) => false;
}