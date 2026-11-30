import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/api_endpoints.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_elements.dart';
import '../../widgets/brand_logo.dart';
import '../../widgets/brand_panel.dart';
import '../auth/login_screen.dart';
import '../auth/widgets/server_config_dialog.dart';
import '../pelanggan/booking/katalog_layanan_screen.dart';
import 'widgets/register_info_sheet.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHero(context),
              Transform.translate(
                offset: const Offset(0, -44),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _buildFeatures(),
                ),
              ),
              Transform.translate(
                offset: const Offset(0, -32),
                child: Column(
                  children: [
                    TextButton.icon(
                      icon: const Icon(Icons.person_add_outlined, size: 18),
                      label: const Text('Cara Daftar'),
                      onPressed: () => RegisterInfoSheet.show(context),
                      style: TextButton.styleFrom(
                        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ),
                    Text(
                      'Server: ${ApiEndpoints.baseUrl}',
                      style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: BottomActionBar(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ElevatedButton.icon(
                icon: const Icon(Icons.login_rounded, size: 20),
                label: const Text('Masuk'),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  );
                },
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                icon: const Icon(Icons.grid_view_rounded, size: 20),
                label: const Text('Katalog'),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const KatalogLayananScreen(showAppBar: true)),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHero(BuildContext context) {
    return BrandPanel(
      elevated: false,
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(AppRadius.xl)),
      padding: EdgeInsets.fromLTRB(24, MediaQuery.paddingOf(context).top + 16, 12, 76),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Flexible(child: BrandLogo(height: 54)),
              const SizedBox(width: 12),
              IconButton(
                icon: const Icon(Icons.settings_outlined, color: Colors.white),
                tooltip: 'Konfigurasi Server API',
                onPressed: () => ServerConfigDialog.show(context),
              ),
            ],
          ),
          const SizedBox(height: 36),
          const Padding(
            padding: EdgeInsets.only(right: 24),
            child: Text(
              'Layanan Perawatan & Servis Terpadu',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.6,
                height: 1.18,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Padding(
            padding: EdgeInsets.only(right: 24),
            child: Text(
              'Kelola booking auto care, salon, drop-off laundry, serta pantau pengerjaan secara transparan dan mudah.',
              style: TextStyle(fontSize: 14, height: 1.55, color: AppColors.softBlue),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatures() {
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        children: [
          _buildFeatureRow(Icons.calendar_month_rounded, 'Reservasi & Janji Temu Mudah'),
          const AppMenuDivider(),
          _buildFeatureRow(Icons.local_shipping_rounded, 'Pantau Progres Drop-off Real-Time'),
          const AppMenuDivider(),
          _buildFeatureRow(Icons.stars_rounded, 'Poin Loyalitas & Diskon Eksklusif'),
        ],
      ),
    );
  }

  Widget _buildFeatureRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      child: Row(
        children: [
          IconTile(icon: icon),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
