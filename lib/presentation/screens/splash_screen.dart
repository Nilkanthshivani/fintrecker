import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback toggleTheme;
  const SplashScreen({super.key, required this.toggleTheme});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _blurController;

  @override
  void initState() {
    super.initState();

   
    _blurController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    Timer(const Duration(seconds: 2), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 800),
            pageBuilder: (_, __, ___) =>
                HomeScreen(toggleTheme: widget.toggleTheme),
            transitionsBuilder: (_, animation, __, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _blurController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color primaryIndigo = const Color(0xFF6366F1);
    final Color accentColor = isDark
        ? const Color(0xFF818CF8)
        : const Color(0xFF4338CA);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF020617) : Colors.white,
      body: Stack(
        children: [
          // 1. UNIQUE: Animated "Liquid" Background Blobs
          AnimatedBuilder(
            animation: _blurController,
            builder: (context, child) {
              return Stack(
                children: [
                  Positioned(
                    top: 100 + (20 * _blurController.value),
                    left: -50,
                    child: _buildBlurBlob(150, primaryIndigo.withOpacity(0.3)),
                  ),
                  Positioned(
                    bottom: 150 - (30 * _blurController.value),
                    right: -30,
                    child: _buildBlurBlob(200, accentColor.withOpacity(0.2)),
                  ),
                ],
              );
            },
          ),

        
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 60,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withOpacity(0.03)
                        : Colors.black.withOpacity(0.02),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withOpacity(0.05)
                          : Colors.black.withOpacity(0.05),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Minimalist "Coin" Icon with Glow
                      Container(
                        height: 70,
                        width: 70,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: primaryIndigo.withOpacity(0.4),
                              blurRadius: 20,
                              spreadRadius: 2,
                            ),
                          ],
                          gradient: LinearGradient(
                            colors: [primaryIndigo, accentColor],
                          ),
                        ),
                        child: const Icon(
                          Icons.auto_graph_rounded,
                          color: Colors.white,
                          size: 35,
                        ),
                      ),
                      const SizedBox(height: 30),

                      // Kinetic Typography
                      const Text(
                        "FORTUNA", 
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight:
                              FontWeight.w200,
                          letterSpacing: 10,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "WEALTH ARCHITECT",
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2,
                          color: primaryIndigo,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

  
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                "v 1.0.0",
                style: TextStyle(
                  fontSize: 10,
                  color: isDark ? Colors.white24 : Colors.black26,
                  letterSpacing: 2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBlurBlob(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: color, blurRadius: 100, spreadRadius: 50)],
      ),
    );
  }
}
