import 'package:flutter/material.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/promo_model.dart';
import '../../../services/api_service.dart';
import 'widgets/promo_card.dart';
import '../../../widgets/app_elements.dart';

class PromoScreen extends StatefulWidget {
  final bool isSelectMode;

  const PromoScreen({
    super.key,
    this.isSelectMode = false,
  });

  @override
  State<PromoScreen> createState() => _PromoScreenState();
}

class _PromoScreenState extends State<PromoScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  List<PromoModel> _promos = [];

  @override
  void initState() {
    super.initState();
    _loadPromos();
  }

  Future<void> _loadPromos() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final response = await ApiService.get(ApiEndpoints.customerPromos);
    if (!mounted) return;

    if (response.success && response.data is List) {
      final list = response.data as List<dynamic>;
      setState(() {
        _promos = list.map((e) => PromoModel.fromJson(e as Map<String, dynamic>)).toList();
        _isLoading = false;
      });
    } else {
      setState(() {
        _errorMessage = response.message;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.isSelectMode ? 'Pilih Promo' : 'Promo & Diskon'),
      ),
      body: RefreshIndicator(
        onRefresh: _loadPromos,
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return ScrollableCenter(child: ErrorState(message: _errorMessage!, onRetry: _loadPromos));
    }

    if (_promos.isEmpty) {
      return const ScrollableCenter(
        child: EmptyState(
          icon: Icons.local_offer_outlined,
          title: 'Belum ada promo aktif saat ini',
          message: 'Silakan cek kembali secara berkala.',
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      itemCount: _promos.length,
      itemBuilder: (context, index) {
        final promo = _promos[index];
        return PromoCard(
          promo: promo,
          onUse: widget.isSelectMode
              ? () {
                  Navigator.pop(context, promo.code);
                }
              : null,
        );
      },
    );
  }
}
