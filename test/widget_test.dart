import 'package:flutter_test/flutter_test.dart';
import 'package:vegham_admin/main.dart';

void main() {
  testWidgets('Admin app renders', (tester) async {
    await tester.pumpWidget(const VeghamAdminApp());

    expect(find.text('Vegham Delivery Admin'), findsOneWidget);
  });
}
