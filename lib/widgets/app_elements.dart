import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/theme/app_tokens.dart';
import 'app_card.dart';

/// Ikon di dalam kotak lembut.
class IconTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color? background;
  final double size;

  const IconTile({
    super.key,
    required this.icon,
    this.color = AppColors.primaryNavy,
    this.background,
    this.size = 44,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background ?? (color == AppColors.primaryNavy ? AppColors.softBlue : color.withValues(alpha: 0.12)),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(icon, color: color, size: size * 0.5),
    );
  }
}

/// Label kecil berbentuk kapsul.
class AppPill extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color color;
  final Color background;

  const AppPill({
    super.key,
    required this.label,
    this.icon,
    this.color = AppColors.primaryNavy,
    this.background = AppColors.softBlue,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color),
            ),
          ),
        ],
      ),
    );
  }
}

/// Judul bagian halaman.
class SectionTitle extends StatelessWidget {
  final String title;
  final Widget? trailing;

  const SectionTitle(this.title, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

/// Judul di dalam kartu.
class CardTitle extends StatelessWidget {
  final String title;

  const CardTitle(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.1,
        color: AppColors.textPrimary,
      ),
    );
  }
}

/// Pasangan label dan nilai.
class DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool emphasize;

  const DetailRow({super.key, required this.label, required this.value, this.emphasize = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: emphasize ? 15 : 13,
                fontWeight: emphasize ? FontWeight.w800 : FontWeight.w600,
                color: emphasize ? AppColors.primaryNavy : AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Daftar [DetailRow] dengan garis pemisah tipis.
class DetailList extends StatelessWidget {
  final List<Widget> rows;

  const DetailList({super.key, required this.rows});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) const Divider(color: AppColors.borderSubtle),
          rows[i],
        ],
      ],
    );
  }
}

/// Tampilan kosong yang konsisten.
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? message;

  const EmptyState({super.key, required this.icon, required this.title, this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconTile(icon: icon, size: 64),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
          ),
          if (message != null) ...[
            const SizedBox(height: 6),
            Text(
              message!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}

/// Tampilan gagal memuat yang konsisten.
class ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const ErrorState({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const IconTile(
            icon: Icons.cloud_off_rounded,
            color: AppColors.error,
            background: AppColors.errorLight,
            size: 64,
          ),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Coba Lagi'),
            style: OutlinedButton.styleFrom(minimumSize: const Size(64, 46)),
          ),
        ],
      ),
    );
  }
}

/// Bungkus agar [EmptyState]/[ErrorState] di tengah tetap bisa ditarik untuk refresh.
class ScrollableCenter extends StatelessWidget {
  final Widget child;

  const ScrollableCenter({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight, minWidth: constraints.maxWidth),
          child: Center(child: child),
        ),
      ),
    );
  }
}

/// Bar aksi yang menempel di bawah layar.
class BottomActionBar extends StatelessWidget {
  final Widget child;

  const BottomActionBar({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: AppColors.surface, boxShadow: AppShadows.bar),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
          child: child,
        ),
      ),
    );
  }
}

/// Navigasi bawah dengan bayangan halus.
class AppNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final List<NavigationDestination> destinations;

  const AppNavBar({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    required this.destinations,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(color: AppColors.surface, boxShadow: AppShadows.bar),
      child: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: onSelected,
        destinations: destinations,
      ),
    );
  }
}

/// Kotak pemberitahuan sebaris.
class InlineNotice extends StatelessWidget {
  final String message;
  final IconData icon;
  final Color color;
  final Color background;

  const InlineNotice({
    super.key,
    required this.message,
    this.icon = Icons.info_outline_rounded,
    this.color = AppColors.warning,
    this.background = AppColors.warningLight,
  });

  const InlineNotice.error({super.key, required this.message})
      : icon = Icons.error_outline_rounded,
        color = AppColors.error,
        background = AppColors.errorLight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(AppRadius.md)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontSize: 13, height: 1.45, color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu satu langkah formulir.
class FormSection extends StatelessWidget {
  final String title;
  final Widget child;

  const FormSection({super.key, required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardTitle(title),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

/// Indikator muat kecil untuk tombol.
class ButtonLoader extends StatelessWidget {
  final Color color;

  const ButtonLoader({super.key, this.color = Colors.white});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 20,
      height: 20,
      child: CircularProgressIndicator(strokeWidth: 2.2, color: color),
    );
  }
}

/// Ikon unit usaha berdasarkan nama tampilannya.
IconData businessIcon(String? name) {
  final n = (name ?? '').toLowerCase();
  if (n.contains('barber')) return Icons.content_cut_rounded;
  if (n.contains('laundry') || n.contains('shoe')) return Icons.local_laundry_service_rounded;
  if (n.contains('auto') || n.contains('detail')) return Icons.directions_car_rounded;
  return Icons.storefront_rounded;
}
