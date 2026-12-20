import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/product_record.dart';

/// Admin catalog is intentionally read-only. Shop owners own product CRUD.
class ProductRepository {
  ProductRepository(this._client);
  final SupabaseClient _client;

  Future<List<ProductOption>> _allOptions(String table, String label) async {
    const size = 200;
    final results = <ProductOption>[];
    for (var start = 0; ; start += size) {
      final rows = await _client.from(table).select('id,$label')
          .order('id').range(start, start + size - 1);
      results.addAll(rows.map((row) => ProductOption(
        row['id'].toString(), row[label]?.toString() ?? '—',
      )));
      if (rows.length < size) break;
    }
    results.sort((a,b) => a.label.toLowerCase().compareTo(b.label.toLowerCase()));
    return results;
  }

  Future<ProductLookups> lookups() async {
    final responses = await Future.wait<Object>([
      _allOptions('shops', 'shop_name'),
      _allOptions('product_categories', 'name'),
      _client.from('shops').count(CountOption.exact).eq('approval_status','pending'),
    ]);
    return ProductLookups(
      shops: responses[0] as List<ProductOption>,
      categories: responses[1] as List<ProductOption>,
      pending: responses[2] as int,
    );
  }

  Future<ProductPage> list({
    required ProductLookups options,
    required String shopId,
    required String category,
    required String availability,
    required String search,
    required int page,
    int pageSize = 20,
  }) async {
    var query = _client.from('products').select(
      'id,shop_id,category_id,name,description,image_url,selling_price,offer_price,unit,quantity,is_available',
    );
    if (shopId.isNotEmpty) query = query.eq('shop_id', shopId);
    if (category.isNotEmpty) query = query.eq('category_id', int.parse(category));
    if (availability == 'available') query = query.eq('is_available', true);
    if (availability == 'unavailable') query = query.eq('is_available', false);
    if (search.trim().isNotEmpty) query = query.ilike('name', '%${search.trim()}%');

    final rows = await query.order('name').order('id')
        .range(page * pageSize, (page + 1) * pageSize);
    final shops = {for (final shop in options.shops) shop.id: shop.label};
    final categories = {for (final category in options.categories) category.id: category.label};
    final records = await Future.wait<ProductRecord>(
      rows.take(pageSize).map((row) async => ProductRecord.fromRow(
        row,
        shopName: shops[row['shop_id'].toString()] ?? 'Unknown shop',
        categoryName: categories[row['category_id'].toString()] ?? 'Unknown category',
        signedImage: await _signedImage(row['image_url']?.toString() ?? ''),
      )),
    );
    return ProductPage(records, rows.length > pageSize);
  }

  Future<String?> _signedImage(String path) async {
    path = path.trim();
    if (path.isEmpty) return null;
    final uri = Uri.tryParse(path);
    if (uri != null && uri.hasScheme) {
      final index = uri.pathSegments.indexOf('product-images');
      if (index < 0 || index == uri.pathSegments.length - 1) return null;
      path = uri.pathSegments.skip(index + 1).join('/');
    } else if (path.startsWith('product-images/')) {
      path = path.substring('product-images/'.length);
    }
    if (path.startsWith('/') || path.contains('..') || !path.contains('/')) return null;
    try {
      return await _client.storage.from('product-images').createSignedUrl(path, 3600);
    } catch (_) {
      return null;
    }
  }
}
