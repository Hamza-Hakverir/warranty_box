// WarrantyBox widget testi
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:warranty_box/main.dart';

void main() {
  testWidgets('WarrantyBox smoke test', (WidgetTester tester) async {
    // Uygulamayı başlat
    await tester.pumpWidget(const WarrantyBoxApp());
    // Uygulama hata vermeden açılıyor mu kontrol et
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
