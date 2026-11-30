import 'package:flutter/material.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/session_manager.dart';
import '../../../models/user_model.dart';
import '../../../services/auth_service.dart';
import '../../landing/landing_screen.dart';
import '../membership/membership_screen.dart';
import 'promo_screen.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_elements.dart';
import '../../../widgets/profile_parts.dart';

class ProfilPelangganScreen extends StatefulWidget {
  const ProfilPelangganScreen({super.key});

  @override
  State<ProfilPelangganScreen> createState() => _ProfilPelangganScreenState();
}

class _ProfilPelangganScreenState extends State<ProfilPelangganScreen> {
  UserModel? _user;

  @override
  void initState() {
    super.initState();
    _user = SessionManager.getUser();
  }

  Future<void> _handleLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Logout'),
        content: const Text('Apakah Anda yakin ingin keluar dari aplikasi?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Keluar')),
        ],
      ),
    );

    if (confirm == true) {
      await AuthService.logout();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LandingScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProfileHeader(
            name: _user?.name ?? 'Pengguna',
            initial: (_user?.name.isNotEmpty == true) ? _user!.name[0].toUpperCase() : 'U',
            lines: [
              _user?.email ?? '',
              if (_user?.phone != null) _user!.phone!,
            ],
          ),
          const SizedBox(height: 20),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                AppMenuRow(
                  leading: const IconTile(icon: Icons.stars_rounded, color: Colors.amber),
                  title: 'Membership & Poin',
                  subtitle: '${_user?.points ?? 0} Poin Loyalty Aktif',
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MembershipScreen())),
                ),
                const AppMenuDivider(),
                AppMenuRow(
                  leading: const IconTile(icon: Icons.local_offer_rounded, color: AppColors.warning),
                  title: 'Promo & Diskon',
                  subtitle: 'Katalog kupon & penawaran spesial',
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PromoScreen())),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                AppMenuRow(
                  leading: const IconTile(icon: Icons.link_rounded),
                  title: 'Host Server Backend',
                  subtitle: ApiEndpoints.baseUrl,
                ),
                const AppMenuDivider(),
                const AppMenuRow(
                  leading: IconTile(icon: Icons.info_outline_rounded),
                  title: 'Versi Aplikasi',
                  trailing: Text('v1.0.0', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          LogoutButton(onPressed: _handleLogout),
        ],
      ),
    );
  }
}
