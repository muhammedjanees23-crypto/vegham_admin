import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/dashboard_data.dart';

/// Read-only dashboard access. The shared Supabase client carries the logged-in
/// administrator session. Table grants and RLS remain authoritative.
class DashboardRepository {
  DashboardRepository(this._client);

  final SupabaseClient _client;

  static const _colors = [
    Color(0xFF078C36),
    Color(0xFF83D925),
    Color(0xFFB2F643),
    Color(0xFFF6C83A),
    Color(0xFFA6E4D2),
    Color(0xFF51CFC5),
    Color(0xFFCFD9D5),
    Color(0xFF3692B8),
    Color(0xFFC49B6B),
  ];

  Future<DashboardData> fetchDashboard() async {
    // Exact HEAD counts return counts, not the full underlying row lists.
    final countFuture = Future.wait<int>([
      _client.from('shops').count(CountOption.exact),
      _client
          .from('shops')
          .count(CountOption.exact)
          .eq('is_active', true)
          .eq('approval_status', 'approved'),
      _client
          .from('shops')
          .count(CountOption.exact)
          .eq('approval_status', 'pending'),
      _client
          .from('shops')
          .count(CountOption.exact)
          .eq('approval_status', 'rejected'),
      _client.from('products').count(CountOption.exact),
    ]);

    final lookupFuture = Future.wait<List<Map<String, dynamic>>>([
      _client.from('shop_categories').select('id,name').order('id'),
      _client.from('delivery_zones').select('id,zone_number,name').order('zone_number'),
    ]);

    // Attach handlers to both futures immediately; one failure must not leave
    // another asynchronous exception unhandled.
    final responses = await Future.wait<Object>([countFuture, lookupFuture]);
    final metrics = responses[0] as List<int>;
    final lookup = responses[1] as List<List<Map<String, dynamic>>>;
    final categoryRows = lookup[0];
    final zoneRows = lookup[1];

    final categoryCounts = await Future.wait<int>([
      for (final row in categoryRows)
        _client
            .from('shops')
            .count(CountOption.exact)
            .eq('category_id', row['id'] as num),
      _client
          .from('shops')
          .count(CountOption.exact)
          .isFilter('category_id', null),
    ]);

    final categories = <ShopCategoryCount>[
      for (var index = 0; index < categoryRows.length; index++)
        ShopCategoryCount(
          id: categoryRows[index]['id'].toString(),
          name: categoryRows[index]['name'] as String,
          count: categoryCounts[index],
          color: _colors[index % _colors.length],
        ),
      if (categoryCounts.last > 0)
        ShopCategoryCount(
          id: 'uncategorized',
          name: 'Uncategorized',
          count: categoryCounts.last,
          color: const Color(0xFFCFD9D5),
        ),
    ];

    final zones = zoneRows.map((row) {
      final name = (row['name'] as String?)?.trim();
      return DashboardFilterOption(
        row['id'].toString(),
        name == null || name.isEmpty ? 'Zone ${row['zone_number']}' : name,
      );
    }).toList(growable: false);

    return DashboardData(
      totalShops: metrics[0],
      activeShops: metrics[1],
      pendingShops: metrics[2],
      rejectedShops: metrics[3],
      totalProducts: metrics[4],
      categories: categories,
      zones: zones,
    );
  }

  Future<DashboardShopPage> fetchShops({
    required DashboardData dashboard,
    required String categoryId,
    required String zoneId,
    required String status,
    required String search,
    required int page,
    required int pageSize,
  }) async {
    var query = _client.from('shops').select(
          'id,shop_name,owner_name,category_id,zone_id,created_at,'
          'approval_status,is_active,image_url',
        );

    if (categoryId == 'uncategorized') {
      query = query.isFilter('category_id', null);
    } else if (categoryId.isNotEmpty) {
      query = query.eq('category_id', int.parse(categoryId));
    }
    if (zoneId.isNotEmpty) {
      query = query.eq('zone_id', int.parse(zoneId));
    }
    if (status.isNotEmpty) {
      query = query.eq('approval_status', ShopStatus.fromDatabase(status).name);
    }

    final term = search.trim();
    if (term.isNotEmpty) {
      // Typed ilike filter (not hand-built raw PostgREST OR expressions).
      query = query.ilike('shop_name', '%$term%' );
    }

    final start = page * pageSize;
    // The extra row tells the ViewModel if another page is available.
    final rows = await query
        .order('created_at', ascending: false)
        .order('id', ascending: false)
        .range(start, start + pageSize);

    final pageRows = rows.take(pageSize).toList(growable: false);
    final categoryNames = {
      for (final category in dashboard.categories) category.id: category.name,
    };
    final zoneNames = {
      for (final zone in dashboard.zones) zone.value: zone.label,
    };

    final shops = await Future.wait<DashboardShop>(
      pageRows.map((row) async {
        final image = await _signedShopImage(row['image_url']);
        return DashboardShop(
          id: row['id'] as String,
          name: (row['shop_name'] as String?) ?? 'Unnamed shop',
          owner: (row['owner_name'] as String?) ?? '—',
          category: categoryNames[row['category_id']?.toString()] ??
              (row['category_id'] == null ? 'Uncategorized' : 'Unknown category'),
          zone: zoneNames[row['zone_id']?.toString()] ?? '—',
          registeredOn: _formatDate(row['created_at']),
          status: ShopStatus.fromDatabase(row['approval_status']),
          isActive: row['is_active'] == true,
          imageUrl: image,
        );
      }),
    );

    return DashboardShopPage(shops: shops, hasMore: rows.length > pageSize);
  }

  /// shop-images is private. Store object paths in shops.image_url; generate
  /// a temporary URL using the user's authenticated storage permissions.
  Future<String?> _signedShopImage(Object? value) async {
    if (value is! String || value.trim().isEmpty) return null;

    var path = value.trim();
    final uri = Uri.tryParse(path);
    if (uri != null && uri.hasScheme) {
      // Accept legacy Supabase object URLs only if they contain the same
      // bucket path. Never load arbitrary external URLs as shop assets.
      final segments = uri.pathSegments;
      final bucketIndex = segments.indexOf('shop-images');
      if (bucketIndex < 0 || bucketIndex == segments.length - 1) return null;
      path = segments.skip(bucketIndex + 1).join('/');
    } else if (path.startsWith('shop-images/')) {
      path = path.substring('shop-images/'.length);
    }
    if (path.startsWith('/') || path.contains('..') || !path.contains('/')) return null;

    try {
      return await _client.storage.from('shop-images').createSignedUrl(path, 3600);
    } catch (_) {
      // A missing file or denied object should not block the dashboard.
      return null;
    }
  }

  static String _formatDate(Object? raw) {
    final date = DateTime.tryParse(raw?.toString() ?? '')?.toLocal();
    if (date == null) return '—';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour < 12 ? 'AM' : 'PM';
    return '${date.day} ${months[date.month - 1]} ${date.year}, $hour:$minute $period';
  }
}
