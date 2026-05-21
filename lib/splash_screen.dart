import 'package:flutter/material.dart';
import 'package:animated_text_kit/animated_text_kit.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _waveController;
  late AnimationController _fadeController;
  late AnimationController _dotsController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _dotsController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    );

    _fadeController.forward();

    // Pindah ke login screen setelah 4 detik
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
    });
  }

  @override
  void dispose() {
    _waveController.dispose();
    _fadeController.dispose();
    _dotsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2AACAC),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(flex: 2),

              // Logo & Title
              const Text(
                'SIDIAM',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 4,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Stasiun Pondok Cina',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white70,
                  letterSpacing: 1.5,
                ),
              ),

              const Spacer(flex: 2),

              // Wave Animation
              SizedBox(
                height: 80,
                child: AnimatedBuilder(
                  animation: _waveController,
                  builder: (context, child) {
                    return CustomPaint(
                      painter: WavePainter(_waveController.value),
                      size: Size(MediaQuery.of(context).size.width, 80),
                    );
                  },
                ),
              ),

              const Spacer(flex: 2),

              // Subtitle animated
              AnimatedTextKit(
                animatedTexts: [
                  TypewriterAnimatedText(
                    'Noise Monitoring System',
                    textStyle: const TextStyle(
                      fontSize: 14,
                      color: Colors.white70,
                      letterSpacing: 1.2,
                    ),
                    speed: const Duration(milliseconds: 80),
                  ),
                ],
                totalRepeatCount: 1,
              ),

              const Spacer(flex: 2),

              // Dots indicator animasi
              AnimatedBuilder(
                animation: _dotsController,
                builder: (context, child) {
                  int activeDot = (_dotsController.value * 3).floor() % 3;
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(3, (index) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: activeDot == index ? 20 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: activeDot == index
                            ? Colors.white
                            : Colors.white38,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    )),
                  );
                },
              ),

              const Spacer(),

              // Footer
              const Padding(
                padding: EdgeInsets.only(bottom: 24),
                child: Text(
                  '© KRL Library • Noise Monitoring',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white38,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Custom painter untuk gelombang suara
class WavePainter extends CustomPainter {
  final double progress;
  WavePainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final path = Path();
    final waveCount = 40;
    final segmentWidth = size.width / waveCount;

    path.moveTo(0, size.height / 2);

    for (int i = 0; i < waveCount; i++) {
      final x = i * segmentWidth;
      final heightFactor = (i % 5 == 0)
          ? 0.8
          : (i % 3 == 0)
          ? 0.5
          : 0.25;
      final amplitude = size.height * heightFactor * 0.5;
      final offset = (progress * 2 * 3.14159) + (i * 0.3);

      path.lineTo(
        x + segmentWidth / 2,
        size.height / 2 + amplitude * (i.isEven ? 1 : -1) *
            (0.5 + 0.5 * (offset % 1.0)),
      );
      path.lineTo(x + segmentWidth, size.height / 2);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(WavePainter oldDelegate) => true;
}