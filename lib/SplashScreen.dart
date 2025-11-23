import 'package:flutter/material.dart';

/// Splash screen for the Talala app.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final AnimationController _glowController;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _textOpacity;
  late final Animation<double> _glowScale;

  @override
  void initState() {
    super.initState();

    // Main fade-in controller.
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..forward();

    // Gentle pulsing glow behind the logo.
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
      lowerBound: 0.0,
      upperBound: 1.0,
    )..repeat(reverse: true);

    // Logo fades in during the first 800ms of the timeline.
    _logoOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
    );

    // Name and tagline fade in slightly later for a smooth reveal.
    _textOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.2, 0.8, curve: Curves.easeOut),
    );

    // Subtle scale pulse for the glow effect.
    _glowScale = Tween<double>(begin: 0.9, end: 1.05).animate(
      CurvedAnimation(
        parent: _glowController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final size = MediaQuery.of(context).size;
    final isDark = brightness == Brightness.dark;

    // Background gradient with dark mode inversion.
    final gradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: isDark
          ? const [Color(0xFFEFE4FF), Color(0xFFF9F5FF)]
          : const [Color(0xFFF9F5FF), Color(0xFFEFE4FF)],
    );

    // Responsive sizing for logo and text spacing.
    final double logoSize = size.width * 0.3;
    final double minLogoSize = 120;
    final double maxLogoSize = 200;
    final double clampedLogoSize = logoSize.clamp(minLogoSize, maxLogoSize);
    final double verticalSpacing = size.height * 0.02;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(gradient: gradient),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: constraints.maxWidth * 0.08,
                  vertical: constraints.maxHeight * 0.04,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(height: verticalSpacing * 2),

                    // Logo section with animation and glow.
                    LogoWidget(
                      size: clampedLogoSize,
                      fadeAnimation: _logoOpacity,
                      glowScale: _glowScale,
                      isDark: isDark,
                    ),
                    SizedBox(height: verticalSpacing * 1.5),

                    // Brand name.
                    BrandNameWidget(fadeAnimation: _textOpacity),
                    SizedBox(height: verticalSpacing * 0.8),

                    // Tagline text.
                    TaglineWidget(fadeAnimation: _textOpacity),

                    // Spacer to push language selector to the bottom.
                    const Spacer(),

                    // Language selector links.
                    LanguageSelectorWidget(),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Logo placeholder with a soft glow and graceful asset fallback.
class LogoWidget extends StatelessWidget {
  const LogoWidget({
    super.key,
    required this.size,
    required this.fadeAnimation,
    required this.glowScale,
    required this.isDark,
  });

  final double size;
  final Animation<double> fadeAnimation;
  final Animation<double> glowScale;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final shadowColor = isDark
        ? const Color(0xFF3D1A5A).withOpacity(0.25)
        : const Color(0xFF5A2D82).withOpacity(0.18);

    return AnimatedBuilder(
      animation: Listenable.merge([fadeAnimation, glowScale]),
      builder: (context, child) {
        return Opacity(
          opacity: fadeAnimation.value,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Soft pulsing glow behind the logo.
              Transform.scale(
                scale: glowScale.value,
                child: Container(
                  width: size * 0.9,
                  height: size * 0.9,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: shadowColor,
                        blurRadius: size * 0.2,
                        spreadRadius: size * 0.05,
                      ),
                    ],
                  ),
                ),
              ),

              // Logo image with graceful fallback.
              SizedBox(
                width: size,
                height: size,
                child: Image.asset(
                  'assets/logo.png',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => _LogoFallback(size: size),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LogoFallback extends StatelessWidget {
  const _LogoFallback({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.6),
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFF5A2D82).withOpacity(0.3)),
      ),
      child: Icon(
        Icons.camera_alt_outlined,
        size: size * 0.45,
        color: const Color(0xFF5A2D82),
      ),
    );
  }
}

/// Brand name in modern, elegant style.
class BrandNameWidget extends StatelessWidget {
  const BrandNameWidget({
    super.key,
    required this.fadeAnimation,
  });

  final Animation<double> fadeAnimation;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return FadeTransition(
      opacity: fadeAnimation,
      child: Text(
        'Talala',
        textAlign: TextAlign.center,
        style: textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: const Color(0xFF5A2D82),
              letterSpacing: 0.6,
            ) ??
            const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w600,
              color: Color(0xFF5A2D82),
              letterSpacing: 0.6,
            ),
      ),
    );
  }
}

/// Tagline text beneath the brand name.
class TaglineWidget extends StatelessWidget {
  const TaglineWidget({
    super.key,
    required this.fadeAnimation,
  });

  final Animation<double> fadeAnimation;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final Color textColor =
        isDark ? Colors.white.withOpacity(0.75) : Colors.black.withOpacity(0.54);
    return FadeTransition(
      opacity: fadeAnimation,
      child: Text(
        'Your Event, One Connection',
        textAlign: TextAlign.center,
        style: textTheme.bodyLarge?.copyWith(
              color: textColor,
              letterSpacing: 1.1,
              fontWeight: FontWeight.w500,
            ) ??
            TextStyle(
              fontSize: 16,
              color: textColor,
              letterSpacing: 1.1,
              fontWeight: FontWeight.w500,
            ),
      ),
    );
  }
}

/// Language selector placed at the bottom of the page.
class LanguageSelectorWidget extends StatelessWidget {
  const LanguageSelectorWidget({super.key});

  void _onArabicTap() {
    debugPrint('Arabic selected');
  }

  void _onEnglishTap() {
    debugPrint('English selected');
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor =
        isDark ? Colors.white.withOpacity(0.8) : Colors.black.withOpacity(0.6);
    final textStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
          color: baseColor,
          fontWeight: FontWeight.w500,
        ) ??
        TextStyle(
          color: baseColor,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        );

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: _onArabicTap,
          child: Text('العربية', style: textStyle),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: Text('|', style: textStyle.copyWith(color: textStyle.color?.withOpacity(0.4))),
        ),
        GestureDetector(
          onTap: _onEnglishTap,
          child: Text('English', style: textStyle),
        ),
      ],
    );
  }
}
