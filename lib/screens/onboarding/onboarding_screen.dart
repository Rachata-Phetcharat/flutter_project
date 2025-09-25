import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../theme/app_colors.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  final _pages = const [
    _OnbPage(
      title: 'Welcome to the Galaxy Shop',
      subtitle: 'ยินดีต้อนรับสู่ร้านค้า Star Wars ออนไลน์\n'
          'รวมสินค้าและของสะสมจากจักรวาลสตาร์วอร์ส\n'
          'ที่ทุกแฟนต้องการ ครบจบในที่เดียว!',
      asset: 'assets/images/kylo.png',
    ),
    _OnbPage(
      title: 'Collect Your Favorite Items',
      subtitle: 'เลือกซื้อ Lightsaber, ชุดนักรบ, หุ่น Droid\n'
          'และโมเดลยานอวกาศคุณภาพสูง\n'
          'แท้ ๆ สำหรับนักสะสมทุกคน',
      asset: 'assets/images/stormtropper.png',
    ),
    _OnbPage(
      title: 'Fast Delivery Across the Galaxy',
      subtitle: 'มั่นใจในระบบจัดส่งที่รวดเร็ว ปลอดภัย\n'
          'พร้อมโปรโมชั่นพิเศษ และการบริการ\n'
          'ที่แฟน Star Wars คู่ควร',
      asset: 'assets/images/C3PO_BB8.png',
    ),
  ];

  bool get _isLast => _index == _pages.length - 1;

  void _toLast() => _controller.animateToPage(
        _pages.length - 1,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOut,
      );

  void _next() => _controller.nextPage(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOut,
      );

  @override
  Widget build(BuildContext context) {
    final padTop = MediaQuery.of(context).padding.top;

    return Scaffold(
      body: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: _pages.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (_, i) => _pages[i],
          ),

          // Indicator + Skip
          Positioned(
            left: 16,
            right: 16,
            top: padTop + 10,
            child: Row(
              children: [
                SmoothPageIndicator(
                  controller: _controller,
                  count: _pages.length,
                  effect: const ExpandingDotsEffect(
                    activeDotColor: AppColors.yellow,
                    dotColor: Colors.white30,
                    expansionFactor: 3.6,
                    dotHeight: 8,
                    dotWidth: 8,
                    spacing: 6,
                  ),
                ),
                const Spacer(),
                if (!_isLast)
                  TextButton(
                    onPressed: _toLast,
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white,
                      textStyle: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    child: const Text('Skip  ›'),
                  ),
              ],
            ),
          ),

          // Bottom buttons
          Positioned(
            left: 24,
            right: 24,
            bottom: 24 + MediaQuery.of(context).padding.bottom,
            child: _isLast
                ? Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => Navigator.pushReplacementNamed(
                              context, '/signup'),
                          child: const Text('Sign up'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pushReplacementNamed(
                              context, '/signin'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white70),
                            shape: const StadiumBorder(),
                            minimumSize: const Size.fromHeight(54),
                          ),
                          child: const Text('Login'),
                        ),
                      ),
                    ],
                  )
                : SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _next,
                      child: const Text('Continue'),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _OnbPage extends StatelessWidget {
  final String title;
  final String subtitle;
  final String asset;
  const _OnbPage({
    required this.title,
    required this.subtitle,
    required this.asset,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0D2B57), Color(0xFF1F5FB6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 70),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: Colors.white,
                      fontSize: 28, // ใหญ่ขึ้น
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Colors.white70,
                      height: 1.5,
                      fontSize: 18, // ใหญ่ขึ้น
                    ),
              ),
              const Spacer(),
              ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: Image.asset(
                  asset,
                  height: 500, // ใหญ่ขึ้น
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 120),
            ],
          ),
        ),
      ),
    );
  }
}
