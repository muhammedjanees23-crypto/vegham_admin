class ProductOption {
  const ProductOption(this.id, this.label);
  final String id;
  final String label;
}

class ProductLookups {
  const ProductLookups({required this.shops, required this.categories, required this.pending});
  final List<ProductOption> shops;
  final List<ProductOption> categories;
  final int pending;
}

class ProductRecord {
  const ProductRecord({
    required this.id, required this.shopId, required this.categoryId,
    required this.name, required this.shopName, required this.categoryName,
    required this.sellingPrice, required this.offerPrice, required this.unit,
    required this.quantity, required this.description, required this.available,
    required this.imagePath, this.signedImage,
  });

  final String id, shopId, categoryId, name, shopName, categoryName;
  final String unit, description, imagePath;
  final double sellingPrice, quantity;
  final double? offerPrice;
  final bool available;
  final String? signedImage;

  bool get inStock => quantity > 0;

  static double number(Object? value) {
    final parsed = value is num ? value.toDouble() : double.tryParse(value?.toString() ?? '');
    if (parsed == null || !parsed.isFinite) {
      throw const FormatException('Invalid numeric product value');
    }
    return parsed;
  }

  factory ProductRecord.fromRow(
    Map<String, dynamic> row, {
    required String shopName,
    required String categoryName,
    String? signedImage,
  }) => ProductRecord(
    id: row['id'].toString(),
    shopId: row['shop_id'].toString(),
    categoryId: row['category_id'].toString(),
    name: row['name']?.toString() ?? 'Unnamed product',
    shopName: shopName, categoryName: categoryName,
    sellingPrice: number(row['selling_price']),
    offerPrice: row['offer_price'] == null ? null : number(row['offer_price']),
    unit: row['unit']?.toString() ?? '—',
    quantity: number(row['quantity']),
    description: row['description']?.toString() ?? '',
    available: row['is_available'] == true,
    imagePath: row['image_url']?.toString() ?? '',
    signedImage: signedImage,
  );
}

class ProductPage {
  const ProductPage(this.rows, this.hasMore);
  final List<ProductRecord> rows;
  final bool hasMore;
}
