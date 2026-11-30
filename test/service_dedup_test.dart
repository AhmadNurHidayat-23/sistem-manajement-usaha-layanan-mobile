import 'package:flutter_test/flutter_test.dart';
import 'package:simaul_mobile/models/service_model.dart';

void main() {
  Map<String, dynamic> service(int id, String name, {int branch = 1, int price = 50000}) => {
        'id': id,
        'name': name,
        'price': price,
        'unit': 'sesi',
        'service_type': 'appointment',
        'branch': {'id': branch, 'name': 'Cabang $branch'},
      };

  test('layanan kembar hanya muncul sekali, varian berbeda tetap ada', () {
    final list = ServiceModel.listFromJson([
      service(28, 'Potong Rambut Pria'),
      service(10, 'Potong Rambut Pria'),
      service(46, 'Potong Rambut Pria '),
      service(11, 'Cuci Helm'),
      service(12, 'Cuci Helm', branch: 2),
      service(13, 'Cuci Helm', price: 60000),
    ]);

    expect(list.map((s) => s.id), [10, 11, 12, 13]);
  });
}
