import 'package:flutter/material.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/membership_model.dart';
import '../../../services/api_service.dart';
import 'widgets/membership_summary_card.dart';
import 'widgets/point_history_card.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_elements.dart';

class MembershipScreen extends StatefulWidget {
  const MembershipScreen({super.key});

  @override
  State<MembershipScreen> createState() => _MembershipScreenState();
}

class _MembershipScreenState extends State<MembershipScreen> {
  bool _isLoading = true;
  bool _isRegistering = false;
  String? _errorMessage;
  MembershipModel? _membership;

  @override
  void initState() {
    super.initState();
    _loadMembership();
  }

  Future<void> _loadMembership() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final response = await ApiService.get(ApiEndpoints.customerMembership);
    if (!mounted) return;

    if (response.success) {
      if (response.data != null && response.data is Map<String, dynamic>) {
        setState(() {
          _membership = MembershipModel.fromJson(response.data as Map<String, dynamic>);
          _isLoading = false;
        });
      } else {
        setState(() {
          _membership = null;
          _isLoading = false;
        });
      }
    } else {
      setState(() {
        _errorMessage = response.message;
        _isLoading = false;
      });
    }
  }

  Future<void> _registerMembership() async {
    setState(() {
      _isRegistering = true;
    });

    final response = await ApiService.post(ApiEndpoints.customerMembershipRegister);
    if (!mounted) return;

    setState(() {
      _isRegistering = false;
    });

    if (response.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response.message.isNotEmpty ? response.message : 'Berhasil mendaftar member!'),
          backgroundColor: AppColors.success,
        ),
      );
      _loadMembership();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response.message),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Membership & Poin'),
      ),
      body: RefreshIndicator(
        onRefresh: _loadMembership,
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return ScrollableCenter(child: ErrorState(message: _errorMessage!, onRetry: _loadMembership));
    }

    final txs = _membership?.recentTransactions ?? [];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        MembershipSummaryCard(
          membership: _membership,
          onRegister: _registerMembership,
          isRegistering: _isRegistering,
        ),
        if (_membership != null) ...[
          const SizedBox(height: 28),
          const SectionTitle('Riwayat Transaksi Poin'),
          const SizedBox(height: 14),
          if (txs.isEmpty)
            const AppCard(
              child: EmptyState(icon: Icons.history_rounded, title: 'Belum ada riwayat transaksi poin'),
            )
          else
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: [
                  for (var i = 0; i < txs.length; i++) ...[
                    if (i > 0) const AppMenuDivider(),
                    PointHistoryCard(transaction: txs[i]),
                  ],
                ],
              ),
            ),
        ],
      ],
    );
  }
}
