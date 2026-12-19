import 'package:flutter/material.dart';

enum ShopStatus { pending, approved, rejected }

extension ShopStatusLabel on ShopStatus {
  String get label => switch (this) {
        ShopStatus.pending => 'Pending',
        ShopStatus.approved => 'Approved',
        ShopStatus.rejected => 'Rejected',
      };
}

class ShopPreview {
  const ShopPreview({
    required this.id,
    required this.name,
    required this.category,
    required this.zone,
    required this.owner,
    required this.registeredOn,
    required this.status,
    this.isActive = false,
    this.imageUrl,
  });

  final String id;
  final String name;
  final String category;
  final String zone;
  final String owner;
  final String registeredOn;
  final ShopStatus status;
  final bool isActive;
  final String? imageUrl;

  ShopPreview copyWith({
    String? name,
    ShopStatus? status,
    bool? isActive,
  }) =>
      ShopPreview(
        id: id,
        name: name ?? this.name,
        category: category,
        zone: zone,
        owner: owner,
        registeredOn: registeredOn,
        status: status ?? this.status,
        isActive: isActive ?? this.isActive,
        imageUrl: imageUrl,
      );
}

class ShopCategoryCount {
  const ShopCategoryCount(this.name, this.count, this.color);
  final String name;
  final int count;
  final Color color;
}

class DashboardData {
  const DashboardData({
    required this.totalShops,
    required this.activeShops,
    required this.pendingShops,
    required this.rejectedShops,
    required this.totalProducts,
    required this.categories,
    required this.recentShops,
  });

  final int totalShops;
  final int activeShops;
  final int pendingShops;
  final int rejectedShops;
  final int totalProducts;
  final List<ShopCategoryCount> categories;
  final List<ShopPreview> recentShops;
}
