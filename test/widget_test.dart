import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vegham_admin/features/dashboard/widgets/dashboard_stat_card.dart';
import 'package:vegham_admin/features/products/models/product_record.dart';
import 'package:vegham_admin/features/shops/models/shop_record.dart';

void main() {
  group('Shop approval', () {
    test('Parses all supported statuses', () {
      expect(ShopApproval.parse('pending'), ShopApproval.pending);
      expect(ShopApproval.parse('approved'), ShopApproval.approved);
      expect(ShopApproval.parse('rejected'), ShopApproval.rejected);
    });
    test('Rejects unsupported status', () {
      expect(() => ShopApproval.parse('invalid'), throwsFormatException);
    });
  });

  group('Product mapping', () {
    Map<String, dynamic> row({
      Object sellingPrice = 40,
      Object? offerPrice = '32.50',
      Object quantity = 2.5,
    }) => {
      'id': 'product-1', 'shop_id': 'shop-1', 'category_id': 1,
      'name': 'Test product', 'selling_price': sellingPrice,
      'offer_price': offerPrice, 'quantity': quantity, 'unit': 'kg',
      'is_available': true, 'description': 'Test description',
      'image_url': '',
    };

    test('Accepts numeric and decimal-string values', () {
      final product = ProductRecord.fromRow(row(),
          shopName: 'Test shop', categoryName: 'Test category');
      expect(product.sellingPrice, 40);
      expect(product.offerPrice, 32.5);
      expect(product.quantity, 2.5);
      expect(product.inStock, isTrue);
      expect(product.available, isTrue);
    });

    test('Allows no offer price and zero stock', () {
      final product = ProductRecord.fromRow(row(offerPrice: null, quantity: 0),
          shopName: 'Test shop', categoryName: 'Test category');
      expect(product.offerPrice, isNull);
      expect(product.inStock, isFalse);
    });

    test('Rejects invalid numeric values', () {
      expect(() => ProductRecord.fromRow(row(sellingPrice: 'invalid'),
          shopName: 'Test shop', categoryName: 'Test category'), throwsFormatException);
    });
  });

  testWidgets('Compact dashboard card renders value and label', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: 145,
          child: DashboardStatCard(
            label: 'Total Registered Shops',
            value: '12',
            icon: Icons.storefront,
            watermark: Icons.storefront_outlined,
            background: Color(0xFFE6F8EA),
            foreground: Color(0xFF087B30),
          ),
        ),
      ),
    ));
    expect(find.text('Total Registered Shops'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
