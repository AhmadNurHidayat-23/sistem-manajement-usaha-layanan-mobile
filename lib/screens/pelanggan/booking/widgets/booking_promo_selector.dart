import 'package:flutter/material.dart';
import '../../../../widgets/app_elements.dart';

class BookingPromoSelector extends StatelessWidget {
  final List<Map<String, dynamic>> promos;
  final Map<String, dynamic>? selectedPromo;
  final ValueChanged<Map<String, dynamic>?> onChanged;
  final int step;

  const BookingPromoSelector({
    super.key,
    required this.promos,
    required this.selectedPromo,
    required this.onChanged,
    this.step = 4,
  });

  @override
  Widget build(BuildContext context) {
    if (promos.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: FormSection(
        title: '$step. Promo Tersedia (Opsional)',
        child: DropdownButtonFormField<Map<String, dynamic>?>(
          initialValue: selectedPromo,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Gunakan Promo'),
          items: [
            const DropdownMenuItem(value: null, child: Text('Tanpa Promo')),
            ...promos.map((p) => DropdownMenuItem(
                  value: p,
                  child: Text(
                    '${p['code']} - ${p['name']}',
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                )),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}
