import 'package:flutter/material.dart';

enum ShopStatus {
  pending,
  approved,
  rejected;

  static ShopStatus fromDatabase(Object? value) => switch (value) {
        'pending' => ShopStatus.pending,
        'approved' => ShopStatus.approved,
        'rejected' => ShopStatus.rejected,
        _ => throw const FormatException('Unexpected approval status'),
      };

  String get label => switch (this) {
        ShopStatus.pending => 'Pending',
        ShopStatus.approved => 'Approved',
        ShopStatus.rejected => 'Rejected',
      };
}

class DashboardShop {
  const DashboardShop({
    required this.id,
    required this.name,
    required this.category,
    required this.zone,
    required this.owner,
    required this.registeredOn,
    required this.status,
    required this.isActive,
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
}

class DashboardFilterOption {
  const DashboardFilterOption(this.value, this.label);

  final String value;
  final String label;
}

class ShopCategoryCount {
  const ShopCategoryCount({
    required this.id,
    required this.name,
    required this.count,
    required this.color,
  });

  final String id;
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
    required this.zones,
  });

  final int totalShops;
  final int activeShops;
  final int pendingShops;
  final int rejectedShops;
  final int totalProducts;
  final List<ShopCategoryCount> categories;
  final List<DashboardFilterOption> zones;

  int get categorizedShopCount =>
      categories.fold(0, (sum, category) => sum + category.count);
}

class DashboardShopPage {
  const DashboardShopPage({
    required this.shops,
    required this.hasMore,
  });

  final List<DashboardShop> shops;
  final bool hasMore;
}
