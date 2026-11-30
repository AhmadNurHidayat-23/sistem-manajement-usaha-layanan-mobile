import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/business_name_formatter.dart';
import '../../../models/service_model.dart';
import '../../../widgets/service_image.dart';
import 'buat_booking_screen.dart';
import '../pesanan/buat_pesanan_screen.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../widgets/app_elements.dart';

class DetailLayananScreen extends StatefulWidget {
  final ServiceModel service;

  const DetailLayananScreen({super.key, required this.service});

  @override
  State<DetailLayananScreen> createState() => _DetailLayananScreenState();
}

class _DetailLayananScreenState extends State<DetailLayananScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onBook() {
    final s = widget.service;
    final isDropOff = s.serviceType == 'drop_off' || s.isWeightBased;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => isDropOff
            ? BuatPesananScreen(initialBranchId: s.branchId, initialServiceId: s.id)
            : BuatBookingScreen(initialBranchId: s.branchId, initialServiceId: s.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.service;
    final images = s.images.isNotEmpty
        ? s.images
        : (s.imageUrl != null && s.imageUrl!.isNotEmpty ? [s.imageUrl!] : <String>[]);

    return Scaffold(
      backgroundColor: AppColors.surface,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        leadingWidth: 68,
        leading: Navigator.canPop(context)
            ? Center(
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  tooltip: 'Kembali',
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.surface,
                    foregroundColor: AppColors.textPrimary,
                  ),
                  icon: const Icon(Icons.arrow_back_rounded, size: 22),
                ),
              )
            : null,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildGallery(images),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
              child: _buildInfo(s),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomActionBar(
        child: ElevatedButton(
          onPressed: _onBook,
          child: Text(
            s.serviceType == 'drop_off' || s.isWeightBased ? 'Pesan' : 'Booking',
          ),
        ),
      ),
    );
  }

  Widget _buildGallery(List<String> images) {
    return SizedBox(
      height: 340,
      child: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: images.isEmpty ? 1 : images.length,
            onPageChanged: (idx) => setState(() => _currentIndex = idx),
            itemBuilder: (_, index) => ServiceImage(
              imageUrl: images.isNotEmpty ? images[index] : null,
              width: double.infinity,
              height: 340,
              fit: BoxFit.cover,
              borderRadius: BorderRadius.zero,
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: -1,
            child: Container(
              height: AppRadius.xl,
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
              ),
            ),
          ),
          if (images.length > 1) ...[
            Positioned(
              right: 20,
              bottom: 48,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.darkNavy.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${_currentIndex + 1} / ${images.length}',
                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
            ),
            Positioned(
              left: 24,
              bottom: 54,
              child: Row(
                children: List.generate(
                  images.length,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.only(right: 6),
                    width: _currentIndex == i ? 22 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: _currentIndex == i ? 1 : 0.55),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfo(ServiceModel s) {
    final currency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          s.name,
          style: const TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
            height: 1.2,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Text.rich(
          TextSpan(
            text: currency.format(s.price),
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
              color: AppColors.primaryNavy,
            ),
            children: [
              if (s.unit.isNotEmpty)
                TextSpan(
                  text: ' / ${s.unit}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0,
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (s.durationFormatted != null) AppPill(label: s.durationFormatted!, icon: Icons.schedule_rounded),
            if (s.categoryName != null)
              AppPill(
                label: s.categoryName!,
                icon: Icons.category_outlined,
                color: AppColors.textSecondary,
                background: AppColors.borderSubtle,
              ),
            if (s.branchName != null)
              AppPill(
                label: BusinessNameFormatter.format(s.branchName),
                icon: Icons.storefront_outlined,
                color: AppColors.textSecondary,
                background: AppColors.borderSubtle,
              ),
          ],
        ),
        const SizedBox(height: 24),
        const Divider(),
        const SizedBox(height: 24),
        const SectionTitle('Deskripsi Layanan'),
        const SizedBox(height: 10),
        Text(
          (s.description != null && s.description!.isNotEmpty)
              ? s.description!
              : 'Layanan profesional dengan standar kualitas terbaik SIMAUL.',
          style: const TextStyle(fontSize: 15, color: AppColors.textSecondary, height: 1.65),
        ),
      ],
    );
  }
}
