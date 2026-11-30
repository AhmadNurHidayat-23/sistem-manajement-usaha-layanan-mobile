import 'package:flutter/material.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/branch_model.dart';
import '../../../models/service_model.dart';
import '../../../services/api_service.dart';
import '../../../core/utils/session_manager.dart';
import '../../auth/login_screen.dart';
import 'buat_booking_screen.dart';
import '../pesanan/buat_pesanan_screen.dart';
import 'detail_layanan_screen.dart';
import 'widgets/service_item_card.dart';
import '../../../widgets/app_elements.dart';

class KatalogLayananScreen extends StatefulWidget {
  final bool showAppBar;
  const KatalogLayananScreen({super.key, this.showAppBar = false});

  @override
  State<KatalogLayananScreen> createState() => _KatalogLayananScreenState();
}

class _KatalogLayananScreenState extends State<KatalogLayananScreen> {
  final _searchController = TextEditingController();
  List<ServiceModel> _services = [];
  List<BranchModel> _branches = [];
  int? _selectedBranchId;
  int _requestId = 0;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadBranches();
    _loadServices();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadBranches() async {
    final res = await ApiService.get(ApiEndpoints.branches);
    if (res.success && res.data is List && mounted) {
      setState(() {
        _branches = (res.data as List).map((e) => BranchModel.fromJson(e as Map<String, dynamic>)).toList();
      });
    }
  }

  Future<void> _loadServices() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final keyword = _searchController.text.trim();
    final params = <String, String>{
      if (_selectedBranchId != null) 'branch_id': '$_selectedBranchId',
      if (keyword.isNotEmpty) 'q': keyword,
    };
    String url = ApiEndpoints.services;
    if (params.isNotEmpty) url += '?${Uri(queryParameters: params).query}';

    // Abaikan respons lama bila filter sudah diganti sebelum respons tiba.
    final requestId = ++_requestId;
    final res = await ApiService.get(url);
    if (!mounted || requestId != _requestId) return;

    if (res.success && res.data is List) {
      setState(() {
        _services = ServiceModel.listFromJson(res.data as List);
        _isLoading = false;
      });
    } else {
      setState(() {
        _isLoading = false;
        _errorMessage = res.message;
      });
    }
  }

  void _onBookService(ServiceModel s) {
    if (!SessionManager.hasToken()) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          icon: const Center(child: IconTile(icon: Icons.lock_outline_rounded, size: 64)),
          title: const Text('Perlu Masuk Akun', textAlign: TextAlign.center),
          content: Text(
            'Untuk memesan atau reservasi layanan "${s.name}", silakan masuk ke akun SIMAUL terlebih dahulu.',
            textAlign: TextAlign.center,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(minimumSize: const Size(64, 46)),
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              },
              child: const Text('Masuk'),
            ),
          ],
        ),
      );
      return;
    }

    if (s.serviceType == 'drop_off' || s.isWeightBased) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => BuatPesananScreen(initialBranchId: s.branchId, initialServiceId: s.id)));
    } else {
      Navigator.push(context, MaterialPageRoute(builder: (_) => BuatBookingScreen(initialBranchId: s.branchId, initialServiceId: s.id)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final content = Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Cari layanan...',
              fillColor: AppColors.surface,
              prefixIcon: const Icon(Icons.search_rounded, size: 22),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        _loadServices();
                      },
                    )
                  : null,
            ),
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _loadServices(),
          ),
        ),
        if (_branches.isNotEmpty)
          SizedBox(
            width: double.infinity,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  ChoiceChip(
                    label: const Text('Semua Cabang'),
                    selected: _selectedBranchId == null,
                    onSelected: (_) {
                      setState(() => _selectedBranchId = null);
                      _loadServices();
                    },
                  ),
                  ..._branches.map((b) => Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: ChoiceChip(
                          label: Text(b.displayName),
                          selected: _selectedBranchId == b.id,
                          onSelected: (val) {
                            setState(() => _selectedBranchId = val ? b.id : null);
                            _loadServices();
                          },
                        ),
                      )),
                ],
              ),
            ),
          ),
        const SizedBox(height: 4),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadServices,
            child: _buildList(),
          ),
        ),
      ],
    );

    if (widget.showAppBar) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Katalog Layanan'),
        ),
        body: content,
      );
    }

    return content;
  }

  Widget _buildList() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    if (_errorMessage != null) {
      return ScrollableCenter(child: ErrorState(message: _errorMessage!, onRetry: _loadServices));
    }

    if (_services.isEmpty) {
      return const ScrollableCenter(
        child: EmptyState(icon: Icons.search_off_rounded, title: 'Tidak ada layanan yang sesuai.'),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      itemCount: _services.length,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (_, index) => ServiceItemCard(
        service: _services[index],
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetailLayananScreen(service: _services[index]),
          ),
        ),
        onBookTap: () => _onBookService(_services[index]),
      ),
    );
  }
}
