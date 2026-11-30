import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/session_manager.dart';
import 'landing_screen.dart';
import '../pelanggan/dashboard/dashboard_pelanggan_screen.dart';
import '../karyawan/dashboard/dashboard_karyawan_screen.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_tokens.dart';
import '../../widgets/brand_panel.dart';
import '../../widgets/brand_logo.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _checkSession();
      }
    });
  }

  Route<void> _fadeTo(Widget page) {
    return PageRouteBuilder<void>(
      pageBuilder: (_, __, ___) => page,
      transitionDuration: const Duration(milliseconds: 450),
      transitionsBuilder: (_, animation, __, child) => FadeTransition(opacity: animation, child: child),
    );
  }

  Future<void> _checkSession() async {
    // Tampilkan splash selama sekitar 1.8 detik setelah frame pertama selesai ditampilkan
    await Future.delayed(const Duration(milliseconds: 1800));

    if (!mounted || _hasNavigated) return;
    _hasNavigated = true;

    if (SessionManager.hasToken()) {
      final role = SessionManager.getRole();
      if (role == 'customer') {
        Navigator.of(context).pushReplacement(
          _fadeTo(const DashboardPelangganScreen()),
        );
        return;
      } else if (role == 'employee') {
        Navigator.of(context).pushReplacement(
          _fadeTo(const DashboardKaryawanScreen()),
        );
        return;
      } else {
        // Role tidak valid / sesi corrupt -> bersihkan sesi
        await SessionManager.clearAuth();
      }
    }

    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      _fadeTo(const LandingScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.primaryNavy,
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(gradient: AppGradients.brand),
          child: Stack(
            children: [
              const Positioned(right: -120, top: -110, child: BrandRing(size: 340, alpha: 0.045)),
              const Positioned(left: -140, bottom: -120, child: BrandRing(size: 360, alpha: 0.035)),
              SafeArea(
                child: Center(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 800),
                    curve: Curves.easeOutCubic,
                    builder: (_, t, child) => Opacity(
                      opacity: t,
                      child: Transform.scale(scale: 0.92 + 0.08 * t, child: child),
                    ),
                    child: const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        BrandMark(size: 124, elevated: true),
                        SizedBox(height: 32),
                        Text(
                          'SIMAUL',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 38,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 4,
                            height: 1.1,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Service Management Application',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.softBlue, fontSize: 14, letterSpacing: 0.2),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const Positioned(
                left: 0,
                right: 0,
                bottom: 64,
                child: Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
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
