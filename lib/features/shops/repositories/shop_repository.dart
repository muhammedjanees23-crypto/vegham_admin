import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../models/shop_record.dart';

class ShopOperationException implements Exception {
  const ShopOperationException(this.message);
  final String message;
}

class ShopRepository {
  ShopRepository(this._client);
  final SupabaseClient _client;

  static const _columns = 'id,owner_id,owner_name,shop_name,mobile_number,email,'
      'category_id,zone_id,address,latitude,longitude,approval_status,is_active,'
      'image_url,created_at';

  Future<ShopLookups> lookups() async {
    final groups = await Future.wait<List<Map<String, dynamic>>>([
      _owners(),
      _client.from('shop_categories').select('id,name,is_active').order('name'),
      _client.from('delivery_zones').select('id,name,zone_number,is_active').order('zone_number'),
    ]);
    return ShopLookups(
      owners: groups[0].map((row) {
        final id = row['id'].toString();
        final name = (row['full_name'] as String?)?.trim() ?? '';
        final phone = (row['phone'] as String?)?.trim() ?? '';
        return ShopOption(
          id: id,
          label: '${name.isEmpty ? 'Shop owner' : name}${phone.isEmpty ? '' : ' · $phone'} · ${id.substring(0, 8)}',
          name: name, phone: phone,
        );
      }).toList(),
      categories: groups[1].map((row) => ShopOption(
        id: row['id'].toString(), label: row['name'].toString(),
        active: row['is_active'] == true,
      )).toList(),
      zones: groups[2].map((row) => ShopOption(
        id: row['id'].toString(),
        label: (row['name']?.toString().trim().isNotEmpty ?? false)
            ? row['name'].toString() : 'Zone ${row['zone_number']}',
        active: row['is_active'] == true,
      )).toList(),
    );
  }

  Future<List<Map<String, dynamic>>> _owners() async {
    final result = <Map<String, dynamic>>[];
    const size = 200;
    for (var start = 0; ; start += size) {
      final rows = await _client.from('profiles')
          .select('id,full_name,phone')
          .eq('role', 'shop_owner')
          .order('id')
          .range(start, start + size - 1);
      result.addAll(rows);
      if (rows.length < size) return result;
    }
  }

  Future<int> pendingCount() =>
      _client.from('shops').count(CountOption.exact).eq('approval_status', 'pending');

  Future<ShopPage> list({
    required ShopLookups lookups,
    required String search,
    required String categoryId,
    required String zoneId,
    required String status,
    required int page,
    int pageSize = 20,
  }) async {
    var query = _client.from('shops').select(_columns);
    if (search.trim().isNotEmpty) {
      query = query.ilike('shop_name', '%${search.trim()}%');
    }
    if (categoryId.isNotEmpty) query = query.eq('category_id', int.parse(categoryId));
    if (zoneId.isNotEmpty) query = query.eq('zone_id', int.parse(zoneId));
    if (status.isNotEmpty) query = query.eq('approval_status', ShopApproval.parse(status).name);

    final rows = await query.order('created_at', ascending: false)
        .order('id', ascending: false).range(page * pageSize, (page + 1) * pageSize);
    final records = await Future.wait(rows.take(pageSize).map((row) => _record(row, lookups)));
    return ShopPage(records, rows.length > pageSize);
  }

  Future<ShopRecord> getById(String id, ShopLookups lookups) async {
    final row = await _client.from('shops').select(_columns).eq('id', id).maybeSingle();
    if (row == null) throw const ShopOperationException('This shop is no longer available.');
    return _record(row, lookups);
  }

  Future<void> create(ShopDraft draft) async {
    if (draft.photo == null) throw const ShopOperationException('A shop photo is required.');
    final id = const Uuid().v4();
    // Upload first; the existing image_url column is a required object path.
    final path = await _upload(draft.ownerId, id, draft.photo!);
    try {
      final row = await _client.from('shops').insert({
        'id': id,
        'owner_id': draft.ownerId,
        ...draft.toDetails(),
        'image_url': path,
        'approval_status': 'pending',
        'is_active': false,
      }).select('id').single();
      if (row['id'] != id) throw const ShopOperationException('Shop creation was not confirmed.');
    } catch (_) {
      // A network error can be ambiguous (the insert may have completed).
      // Do not delete the image or retry automatically; preserve the object.
      throw const ShopOperationException(
        'Shop creation could not be confirmed after uploading the photo. Refresh the list before retrying; an unlinked photo may need cleanup.',
      );
    }
  }

  Future<void> edit(ShopRecord shop, ShopDraft draft) async {
    if (draft.ownerId != shop.ownerId) {
      throw const ShopOperationException('The owning account cannot be changed here.');
    }
    final values = draft.toDetails();
    if (draft.photo != null) {
      values['image_url'] = await _upload(shop.ownerId, shop.id, draft.photo!);
    }
    final row = await _client.from('shops').update(values)
        .eq('id', shop.id).eq('owner_id', shop.ownerId)
        .select('id').maybeSingle();
    if (row == null) throw const ShopOperationException('Shop update was not confirmed. Refresh and retry.');
  }

  Future<void> approve(String id) => _changeStatus(id, ShopApproval.approved);
  Future<void> reject(String id) => _changeStatus(id, ShopApproval.rejected);

  Future<void> _changeStatus(String id, ShopApproval target) async {
    // Approval and activation are separate. Update status and is_active
    // atomically to respect CHECK (NOT is_active OR status = 'approved').
    final row = await _client.from('shops').update({
      'approval_status': target.name,
      'is_active': false,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }).eq('id', id).eq('approval_status', 'pending').select('id').maybeSingle();
    if (row == null) throw const ShopOperationException('Shop is no longer pending. Refresh and retry.');
  }

  Future<void> setActive(String id, bool active) async {
    final row = await _client.from('shops').update({
      'is_active': active,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }).eq('id', id).eq('approval_status', 'approved').select('id').maybeSingle();
    if (row == null) throw const ShopOperationException('Only approved shops can be activated or deactivated.');
  }

  Future<String> _upload(String ownerId, String shopId, ShopPhoto photo) async {
    if (photo.bytes.isEmpty || photo.bytes.length > 5 * 1024 * 1024 ||
        !const ['image/jpeg','image/png','image/webp'].contains(photo.contentType)) {
      throw const ShopOperationException('Choose a JPG, PNG or WebP image under 5 MB.');
    }
    final path = '$ownerId/$shopId/${const Uuid().v4()}.${photo.extension}';
    await _client.storage.from('shop-images').uploadBinary(
      path, photo.bytes,
      fileOptions: FileOptions(contentType: photo.contentType, upsert: false),
    );
    return path;
  }

  Future<String?> _sign(String path) async {
    if (path.isEmpty) return null;
    final uri = Uri.tryParse(path);
    if (uri != null && uri.hasScheme) {
      final index = uri.pathSegments.indexOf('shop-images');
      if (index < 0 || index == uri.pathSegments.length - 1) return null;
      path = uri.pathSegments.skip(index + 1).join('/');
    } else if (path.startsWith('shop-images/')) {
      path = path.substring('shop-images/'.length);
    }
    if (path.startsWith('/') || path.contains('..') || !path.contains('/')) return null;
    try {
      return await _client.storage.from('shop-images').createSignedUrl(path, 3600);
    } catch (_) {
      return null;
    }
  }

  Future<ShopRecord> _record(Map<String, dynamic> row, ShopLookups lookups) async {
    final categoryId = row['category_id']?.toString() ?? '';
    final zoneId = row['zone_id']?.toString() ?? '';
    String label(List<ShopOption> options, String id) =>
        options.where((option) => option.id == id).map((option) => option.label)
            .firstOrNull ?? '—';
    final imagePath = row['image_url']?.toString() ?? '';
    return ShopRecord(
      id: row['id'].toString(),
      ownerId: row['owner_id'].toString(), ownerName: row['owner_name']?.toString() ?? '',
      shopName: row['shop_name']?.toString() ?? '', mobile: row['mobile_number']?.toString() ?? '',
      email: row['email']?.toString() ?? '', categoryId: categoryId, zoneId: zoneId,
      category: label(lookups.categories, categoryId), zone: label(lookups.zones, zoneId),
      address: row['address']?.toString() ?? '',
      latitude: (row['latitude'] as num).toDouble(), longitude: (row['longitude'] as num).toDouble(),
      status: ShopApproval.parse(row['approval_status']), active: row['is_active'] == true,
      createdAt: DateTime.tryParse(row['created_at']?.toString() ?? '')?.toLocal(),
      imagePath: imagePath, signedImage: await _sign(imagePath),
    );
  }
}
