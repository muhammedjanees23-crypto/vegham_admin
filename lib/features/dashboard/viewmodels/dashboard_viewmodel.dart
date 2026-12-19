import 'package:get/get.dart';

import '../models/dashboard_data.dart';
import '../repositories/dashboard_repository.dart';

enum DashboardSection { overview, shops, approvals }

class DashboardViewModel extends GetxController {
  DashboardViewModel(this._repository);

  final DashboardRepository _repository;
  late final DashboardData data;
  final shops = <ShopPreview>[].obs;
  final section = DashboardSection.overview.obs;

  final search = ''.obs;
  final categoryDraft = 'All Categories'.obs;
  final zoneDraft = 'All Zones'.obs;
  final statusDraft = 'All Status'.obs;
  final categoryFilter = 'All Categories'.obs;
  final zoneFilter = 'All Zones'.obs;
  final statusFilter = 'All Status'.obs;

  @override
  void onInit() {
    super.onInit();
    data = _repository.getPreview();
    shops.assignAll(data.recentShops);
  }

  List<String> get categories =>
      ['All Categories', ...data.categories.map((category) => category.name)];
  List<String> get zones => [
        'All Zones',
        ...List.generate(6, (index) => 'Zone ${index + 1}'),
      ];
  List<String> get statuses => [
        'All Status',
        ...ShopStatus.values.map((status) => status.label),
      ];

  int get pendingCount =>
      data.pendingShops +
      shops.where((shop) => shop.status == ShopStatus.pending).length -
      data.recentShops.where((shop) => shop.status == ShopStatus.pending).length;

  int get activeCount =>
      data.activeShops +
      shops.where((shop) => shop.isActive).length -
      data.recentShops.where((shop) => shop.isActive).length;

  int get rejectedCount =>
      data.rejectedShops +
      shops.where((shop) => shop.status == ShopStatus.rejected).length -
      data.recentShops.where((shop) => shop.status == ShopStatus.rejected).length;

  List<ShopPreview> get visibleShops {
    final value = search.value.trim().toLowerCase();
    final category = categoryFilter.value;
    final zone = zoneFilter.value;
    final status = statusFilter.value;
    final pendingOnly = section.value == DashboardSection.approvals;

    return shops.where((shop) {
      final matchesSearch = value.isEmpty ||
          '${shop.name} ${shop.owner} ${shop.category} ${shop.zone} ${shop.status.label}'
              .toLowerCase()
              .contains(value);
      return matchesSearch &&
          (!pendingOnly || shop.status == ShopStatus.pending) &&
          (category == 'All Categories' || shop.category == category) &&
          (zone == 'All Zones' || shop.zone == zone) &&
          (status == 'All Status' || shop.status.label == status);
    }).toList(growable: false);
  }

  void setSearch(String value) => search.value = value;

  void applyFilters() {
    categoryFilter.value = categoryDraft.value;
    zoneFilter.value = zoneDraft.value;
    statusFilter.value = statusDraft.value;
  }

  void navigate(DashboardSection value) {
    section.value = value;
    if (value == DashboardSection.approvals) {
      statusDraft.value = 'Pending';
      statusFilter.value = 'Pending';
    } else {
      statusDraft.value = 'All Status';
      statusFilter.value = 'All Status';
    }
  }

  // Local display-only changes; never write to Supabase in Step 8.
  void updateStatus(String id, ShopStatus status) {
    final index = shops.indexWhere((shop) => shop.id == id);
    if (index < 0) return;
    shops[index] = shops[index].copyWith(status: status, isActive: false);
  }

  void setActive(String id, bool active) {
    final index = shops.indexWhere((shop) => shop.id == id);
    if (index < 0 || shops[index].status != ShopStatus.approved) return;
    shops[index] = shops[index].copyWith(isActive: active);
  }

  void renameShop(String id, String name) {
    final index = shops.indexWhere((shop) => shop.id == id);
    if (index < 0 || name.trim().isEmpty) return;
    shops[index] = shops[index].copyWith(name: name.trim());
  }
}
