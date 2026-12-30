import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../welcome/presentation/welcome_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late final Animation<double> _scaleAnimation;
  late final Timer _splashTimer;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
    _scaleAnimation = Tween<double>(begin: 0.82, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );
    _splashTimer = Timer(const Duration(seconds: 2), _openWelcome);
  }

  void _openWelcome() {
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const WelcomeScreen()),
    );
  }

  @override
  void dispose() {
    _splashTimer.cancel();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF17336D), Color(0xFF343782), Color(0xFF6842B8)],
          ),
        ),
        child: SafeArea(
          child: Stack(
            fit: StackFit.expand,
            children: [
              const Positioned(
                top: 76,
                left: 48,
                child: Icon(
                  Icons.star_rounded,
                  color: Color(0xCCFFFFFF),
                  size: 20,
                ),
              ),
              const Positioned(
                top: 148,
                right: 52,
                child: Icon(
                  Icons.auto_awesome_rounded,
                  color: Color(0xD9FFFFFF),
                  size: 24,
                ),
              ),
              const Positioned(
                bottom: 150,
                left: 64,
                child: Icon(
                  Icons.star_rounded,
                  color: Color(0xB3FFFFFF),
                  size: 16,
                ),
              ),
              const Positioned(
                bottom: 190,
                right: 44,
                child: Icon(
                  Icons.star_outline_rounded,
                  color: Color(0xCCFFFFFF),
                  size: 22,
                ),
              ),
              Center(
                child: FadeTransition(
                  opacity: _animationController,
                  child: ScaleTransition(
                    scale: _scaleAnimation,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Semantics(
                          image: true,
                          label: 'Sleep Pilot moon and stars logo',
                          child: Container(
                            width: 184,
                            height: 184,
                            decoration: BoxDecoration(
                              color: const Color(0x24FFFFFF),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0x66FFFFFF),
                                width: 1.5,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x446D5BD0),
                                  blurRadius: 36,
                                  spreadRadius: 5,
                                ),
                              ],
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                const Icon(
                                  Icons.nights_stay_rounded,
                                  color: Colors.white,
                                  size: 94,
                                ),
                                Positioned(
                                  top: 38,
                                  right: 42,
                                  child: Icon(
                                    Icons.auto_awesome_rounded,
                                    color: Colors.amber.shade100,
                                    size: 25,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 30),
                        const Text(
                          'Sleep Pilot',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 38,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.2,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'A GENTLER WAY TO SLEEP',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xE6FFFFFF),
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const Positioned(
                left: 24,
                right: 24,
                bottom: 28,
                child: Text(
                  'Restful nights. Brighter days.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xE6FFFFFF),
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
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
