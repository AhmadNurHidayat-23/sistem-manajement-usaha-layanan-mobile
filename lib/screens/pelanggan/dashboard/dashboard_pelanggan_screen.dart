import 'package:flutter/material.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/session_manager.dart';
import '../../../models/branch_model.dart';
import '../../../models/user_model.dart';
import '../../../services/api_service.dart';
import '../booking/buat_booking_screen.dart';
import '../pesanan/buat_pesanan_screen.dart';
import '../booking/katalog_layanan_screen.dart';
import '../membership/membership_screen.dart';
import '../pesanan/pesanan_pelanggan_screen.dart';
import 'profil_pelanggan_screen.dart';
import 'promo_screen.dart';
import 'widgets/branch_card.dart';
import 'widgets/welcome_loyalty_card.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_elements.dart';
import '../../../widgets/brand_logo.dart';

class DashboardPelangganScreen extends StatefulWidget {
  const DashboardPelangganScreen({super.key});

  @override
  State<DashboardPelangganScreen> createState() => _DashboardPelangganScreenState();
}

class _DashboardPelangganScreenState extends State<DashboardPelangganScreen> {
  int _currentIndex = 0;
  UserModel? _user;
  List<BranchModel> _branches = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _user = SessionManager.getUser();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final res = await ApiService.get(ApiEndpoints.branches);
    if (!mounted) return;

    if (res.success && res.data is List) {
      final list = (res.data as List).map((e) => BranchModel.fromJson(e as Map<String, dynamic>)).toList();
      setState(() {
        _branches = list;
        _isLoading = false;
      });
    } else {
      setState(() {
        _isLoading = false;
        _errorMessage = res.message;
      });
    }
  }

  Widget _buildHomeView() {
    return RefreshIndicator(
      onRefresh: _loadDashboardData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            WelcomeLoyaltyCard(
              user: _user,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MembershipScreen())),
            ),
            const SizedBox(height: 24),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _buildActionBtn(
                      title: 'Buat Booking',
                      subtitle: 'Janji Temu',
                      icon: Icons.calendar_month_rounded,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BuatBookingScreen())),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildActionBtn(
                      title: 'Drop-off Pesanan',
                      subtitle: 'Laundry & Cuci',
                      icon: Icons.local_laundry_service_rounded,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BuatPesananScreen())),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _buildActionBtn(
                      title: 'Promo & Diskon',
                      subtitle: 'Kupon Spesial',
                      icon: Icons.local_offer_rounded,
                      color: AppColors.warning,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PromoScreen())),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildActionBtn(
                      title: 'Membership & Poin',
                      subtitle: 'Loyalty Rewards',
                      icon: Icons.card_membership_rounded,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MembershipScreen())),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            const SectionTitle('Layanan Usaha Tersedia'),
            const SizedBox(height: 14),
            if (_isLoading)
              const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator()))
            else if (_errorMessage != null)
              AppCard(child: ErrorState(message: _errorMessage!, onRetry: _loadDashboardData))
            else if (_branches.isEmpty)
              const AppCard(
                child: EmptyState(icon: Icons.storefront_rounded, title: 'Tidak ada cabang tersedia.'),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _branches.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, index) => BranchCard(branch: _branches[index]),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionBtn({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
    Color color = AppColors.primaryNavy,
  }) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconTile(icon: icon, color: color, size: 46),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 14,
              letterSpacing: -0.1,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 3),
          Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildHomeView(),
      const KatalogLayananScreen(),
      const PesananPelangganScreen(),
      const ProfilPelangganScreen(),
    ];

    final titles = ['SIMAUL', 'Katalog Layanan', 'Pesanan & Booking', 'Profil Pelanggan'];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          children: [
            if (_currentIndex == 0) ...[
              const BrandMark(size: 38),
              const SizedBox(width: 10),
            ],
            Flexible(child: Text(titles[_currentIndex], overflow: TextOverflow.ellipsis)),
          ],
        ),
      ),
      body: pages[_currentIndex],
      bottomNavigationBar: AppNavBar(
        selectedIndex: _currentIndex,
        onSelected: (idx) => setState(() => _currentIndex = idx),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Beranda'),
          NavigationDestination(icon: Icon(Icons.grid_view_outlined), selectedIcon: Icon(Icons.grid_view_rounded), label: 'Layanan'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long_rounded), label: 'Pesanan'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person_rounded), label: 'Profil'),
        ],
      ),
    );
  }
}
