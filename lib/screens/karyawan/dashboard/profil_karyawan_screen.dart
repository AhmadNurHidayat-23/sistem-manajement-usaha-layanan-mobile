import 'package:flutter/material.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/utils/business_name_formatter.dart';
import '../../../core/utils/session_manager.dart';
import '../../../models/user_model.dart';
import '../../../services/auth_service.dart';
import '../../landing/landing_screen.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_elements.dart';
import '../../../widgets/profile_parts.dart';

class ProfilKaryawanScreen extends StatefulWidget {
  const ProfilKaryawanScreen({super.key});

  @override
  State<ProfilKaryawanScreen> createState() => _ProfilKaryawanScreenState();
}

class _ProfilKaryawanScreenState extends State<ProfilKaryawanScreen> {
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
        content: const Text('Apakah Anda yakin ingin keluar dari akun petugas?'),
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
            name: _user?.name ?? 'Petugas SIMAUL',
            initial: (_user?.name.isNotEmpty == true) ? _user!.name[0].toUpperCase() : 'P',
            lines: [_user?.email ?? ''],
            tag: 'Role: Karyawan / Petugas',
          ),
          const SizedBox(height: 20),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                AppMenuRow(
                  leading: const IconTile(icon: Icons.storefront_rounded),
                  title: 'Unit Usaha Penugasan',
                  subtitle: _user?.branchName != null && _user!.branchName!.isNotEmpty
                      ? BusinessNameFormatter.format(_user!.branchName)
                      : 'Semua Unit Usaha',
                ),
                const AppMenuDivider(),
                AppMenuRow(
                  leading: const IconTile(icon: Icons.link_rounded),
                  title: 'Host Server Backend',
                  subtitle: ApiEndpoints.baseUrl,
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
