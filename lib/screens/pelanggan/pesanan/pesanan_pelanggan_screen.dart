import 'package:flutter/material.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/booking_model.dart';
import '../../../services/api_service.dart';
import 'detail_pesanan_screen.dart';
import 'widgets/booking_order_card.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../widgets/app_elements.dart';

class PesananPelangganScreen extends StatefulWidget {
  const PesananPelangganScreen({super.key});

  @override
  State<PesananPelangganScreen> createState() => _PesananPelangganScreenState();
}

class _PesananPelangganScreenState extends State<PesananPelangganScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<BookingModel> _bookings = [];
  List<BookingModel> _orders = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final bFuture = ApiService.get(ApiEndpoints.customerBookings);
    final oFuture = ApiService.get(ApiEndpoints.customerOrders);
    final results = await Future.wait([bFuture, oFuture]);

    if (!mounted) return;

    final bRes = results[0];
    final oRes = results[1];

    if (bRes.success && bRes.data is List) {
      _bookings = (bRes.data as List).map((e) => BookingModel.fromBookingJson(e as Map<String, dynamic>)).toList();
    }
    if (oRes.success && oRes.data is List) {
      _orders = (oRes.data as List).map((e) => BookingModel.fromOrderJson(e as Map<String, dynamic>)).toList();
    }

    setState(() {
      _isLoading = false;
      if (!bRes.success && !oRes.success) _errorMessage = bRes.message;
    });
  }

  Widget _buildList(List<BookingModel> list, String emptyMsg) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_errorMessage != null) {
      return ScrollableCenter(child: ErrorState(message: _errorMessage!, onRetry: _loadData));
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: list.isEmpty
          ? ScrollableCenter(child: EmptyState(icon: Icons.receipt_long_outlined, title: emptyMsg))
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                final item = list[index];
                return BookingOrderCard(
                  item: item,
                  onTap: () =>
                      Navigator.push(context, MaterialPageRoute(builder: (_) => DetailPesananScreen(item: item))),
                );
              },
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.fromLTRB(20, 8, 20, 4),
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: AppColors.softBlue,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: TabBar(
            controller: _tabController,
            labelColor: Colors.white,
            unselectedLabelColor: AppColors.primaryNavy,
            labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            unselectedLabelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            labelPadding: const EdgeInsets.symmetric(horizontal: 4),
            indicatorSize: TabBarIndicatorSize.tab,
            dividerColor: Colors.transparent,
            splashBorderRadius: BorderRadius.circular(AppRadius.sm),
            indicator: BoxDecoration(
              color: AppColors.primaryNavy,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            tabs: const [
              Tab(height: 42, text: 'Booking Layanan'),
              Tab(height: 42, text: 'Pesanan Drop-off'),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildList(_bookings, 'Belum ada booking layanan.'),
              _buildList(_orders, 'Belum ada pesanan drop-off.'),
            ],
          ),
        ),
      ],
    );
  }
}
