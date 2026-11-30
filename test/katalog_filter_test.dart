import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simaul_mobile/core/theme/app_theme.dart';
import 'package:simaul_mobile/core/utils/session_manager.dart';
import 'package:simaul_mobile/screens/pelanggan/booking/katalog_layanan_screen.dart';

void main() {
  testWidgets('Katalog mengirim filter cabang dan kata pencarian ke API', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await SessionManager.init();

    final requests = <Uri>[];
    final client = MockClient((request) async {
      final isBranches = request.url.path.endsWith('/branches');
      if (!isBranches) requests.add(request.url);
      final data = isBranches
          ? [
              {'id': 7, 'name': 'SIMAUL Barbershop & Studio (Cabang Pusat)'}
            ]
          : [];
      return http.Response(jsonEncode({'success': true, 'data': data}), 200);
    });

    await http.runWithClient(() async {
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.lightTheme, home: const KatalogLayananScreen(showAppBar: true)),
      );
      await tester.pumpAndSettle();
      expect(requests.last.queryParameters, isEmpty);

      await tester.tap(find.text('Barbershop & Studio'));
      await tester.pumpAndSettle();
      expect(requests.last.queryParameters, {'branch_id': '7'});

      await tester.enterText(find.byType(TextField), 'cukur & jenggot');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(requests.last.queryParameters, {'branch_id': '7', 'q': 'cukur & jenggot'});

      await tester.tap(find.byIcon(Icons.clear_rounded));
      await tester.pumpAndSettle();
      expect(requests.last.queryParameters, {'branch_id': '7'});

      await tester.tap(find.text('Semua Cabang'));
      await tester.pumpAndSettle();
      expect(requests.last.queryParameters, isEmpty);
    }, () => client);
  });
}
