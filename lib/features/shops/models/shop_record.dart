import 'dart:typed_data';

class ShopOption {
  const ShopOption({
    required this.id,
    required this.label,
    this.active = true,
    this.name,
    this.phone,
  });
  final String id;
  final String label;
  final bool active;
  final String? name;
  final String? phone;
}

class ShopLookups {
  const ShopLookups({
    required this.owners,
    required this.categories,
    required this.zones,
  });
  final List<ShopOption> owners;
  final List<ShopOption> categories;
  final List<ShopOption> zones;
}

enum ShopApproval {
  pending, approved, rejected;

  String get label => switch (this) {
    ShopApproval.pending => 'Pending',
    ShopApproval.approved => 'Approved',
    ShopApproval.rejected => 'Rejected',
  };

  static ShopApproval parse(Object? value) => switch (value) {
    'pending' => ShopApproval.pending,
    'approved' => ShopApproval.approved,
    'rejected' => ShopApproval.rejected,
    _ => throw const FormatException('Unknown shop approval status'),
  };
}

class ShopRecord {
  const ShopRecord({
    required this.id, required this.ownerId, required this.ownerName,
    required this.shopName, required this.mobile, required this.email,
    required this.categoryId, required this.zoneId, required this.category,
    required this.zone, required this.address, required this.latitude,
    required this.longitude, required this.status, required this.active,
    required this.createdAt, required this.imagePath, this.signedImage,
  });

  final String id, ownerId, ownerName, shopName, mobile, email;
  final String categoryId, zoneId, category, zone, address, imagePath;
  final double latitude, longitude;
  final ShopApproval status;
  final bool active;
  final DateTime? createdAt;
  final String? signedImage;
}

class ShopPhoto {
  const ShopPhoto({required this.bytes, required this.extension, required this.contentType});
  final Uint8List bytes;
  final String extension;
  final String contentType;
}

class ShopDraft {
  const ShopDraft({
    required this.ownerId, required this.ownerName, required this.shopName,
    required this.mobile, required this.email, required this.categoryId,
    required this.zoneId, required this.address, required this.latitude,
    required this.longitude, this.photo,
  });

  final String ownerId, ownerName, shopName, mobile, email, categoryId, zoneId, address;
  final double latitude, longitude;
  final ShopPhoto? photo;

  Map<String, dynamic> toDetails() => {
    'owner_name': ownerName.trim(),
    'shop_name': shopName.trim(),
    'mobile_number': mobile.trim(),
    'email': email.trim(),
    'category_id': int.parse(categoryId),
    'zone_id': int.parse(zoneId),
    'address': address.trim(),
    'latitude': latitude,
    'longitude': longitude,
    'updated_at': DateTime.now().toUtc().toIso8601String(),
  };
}

class ShopPage {
  const ShopPage(this.rows, this.hasMore);
  final List<ShopRecord> rows;
  final bool hasMore;
}
