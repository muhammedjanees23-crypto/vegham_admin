import 'dart:async';

import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/services/admin_realtime_refresh.dart';
import '../models/dashboard_data.dart';
import '../repositories/dashboard_repository.dart';

enum DashboardSection { overview, shops, approvals }

class DashboardViewModel extends GetxController {
  DashboardViewModel(this._repository, this._client);

  final DashboardRepository _repository;
  final SupabaseClient _client;
  final live = AdminRealtimeStatus.connecting.obs;
  AdminRealtimeRefresh? _realtime;

  final data = Rxn<DashboardData>();
  final shops = <DashboardShop>[].obs;
  final section = DashboardSection.overview.obs;

  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final isRowsLoading = false.obs;
  final rowsError = ''.obs;
  final lastUpdated = Rxn<DateTime>();

  final search = ''.obs;
  final categoryDraft = ''.obs;
  final zoneDraft = ''.obs;
  final statusDraft = ''.obs;
  final categoryFilter = ''.obs;
  final zoneFilter = ''.obs;
  final statusFilter = ''.obs;
  final page = 0.obs;
  final hasMore = false.obs;

  Timer? _searchDebounce;
  int _rowRequestId = 0;
  bool _disposed = false;

  @override
  void onInit() {
    super.onInit();
    unawaited(refreshDashboard());
    _realtime = AdminRealtimeRefresh(
      client: _client,
      name: 'dashboard',
      tables: const ['shops', 'products'],
      canRefresh: () => !isLoading.value && !isRowsLoading.value &&
          !(_searchDebounce?.isActive ?? false),
      onRefresh: () => refreshDashboard(preservePage: true),
      onStatus: (status) {
        if (!_disposed) live.value = status;
      },
    )..start();
  }

  List<DashboardFilterOption> get categories => [
        const DashboardFilterOption('', 'All Categories'),
        for (final category in data.value?.categories ?? const <ShopCategoryCount>[])
          DashboardFilterOption(category.id, category.name),
      ];

  List<DashboardFilterOption> get zones => [
        const DashboardFilterOption('', 'All Zones'),
        ...?data.value?.zones,
      ];

  List<DashboardFilterOption> get statuses => [
        const DashboardFilterOption('', 'All Status'),
        for (final status in ShopStatus.values)
          DashboardFilterOption(status.name, status.label),
      ];

  int get pageSize => section.value == DashboardSection.overview ? 5 : 20;

  Future<void> refreshDashboard({bool preservePage = false}) async {
    if (_disposed || isLoading.value) return;
    _searchDebounce?.cancel();
    _rowRequestId++;
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final result = await _repository.fetchDashboard();
      if (_disposed) return;

      data.value = result;
      lastUpdated.value = DateTime.now();
      _normalizeFilters();
      if (!preservePage) page.value = 0;
      await loadShops();
    } catch (error) {
      if (!_disposed) {
        errorMessage.value = _message(error, 'Could not load dashboard statistics.');
        isRowsLoading.value = false;
      }
    } finally {
      if (!_disposed) isLoading.value = false;
    }
  }

  void _normalizeFilters() {
    final categoryValues = categories.map((option) => option.value).toSet();
    final zoneValues = zones.map((option) => option.value).toSet();
    if (!categoryValues.contains(categoryDraft.value)) categoryDraft.value = '';
    if (!categoryValues.contains(categoryFilter.value)) categoryFilter.value = '';
    if (!zoneValues.contains(zoneDraft.value)) zoneDraft.value = '';
    if (!zoneValues.contains(zoneFilter.value)) zoneFilter.value = '';
  }

  void setSearch(String value) {
    search.value = value;
    page.value = 0;
    _searchDebounce?.cancel();
    _rowRequestId++; // Ignore an older response while the user is typing.
    if (data.value == null) return;
    isRowsLoading.value = true;
    _searchDebounce = Timer(
      const Duration(milliseconds: 350),
      () => unawaited(loadShops()),
    );
  }

  void applyFilters() {
    categoryFilter.value = categoryDraft.value;
    zoneFilter.value = zoneDraft.value;
    statusFilter.value = statusDraft.value;
    if (section.value == DashboardSection.approvals) {
      statusDraft.value = ShopStatus.pending.name;
      statusFilter.value = ShopStatus.pending.name;
    }
    page.value = 0;
    unawaited(loadShops());
  }

  void navigate(DashboardSection value) {
    section.value = value;
    page.value = 0;
    final status = value == DashboardSection.approvals ? ShopStatus.pending.name : '';
    statusDraft.value = status;
    statusFilter.value = status;
    unawaited(loadShops());
  }

  void nextPage() {
    if (!hasMore.value || isRowsLoading.value) return;
    page.value++;
    unawaited(loadShops());
  }

  void previousPage() {
    if (page.value == 0 || isRowsLoading.value) return;
    page.value--;
    unawaited(loadShops());
  }

  Future<void> loadShops() async {
    final snapshot = data.value;
    if (_disposed || snapshot == null) return;
    _searchDebounce?.cancel();
    final requestId = ++_rowRequestId;
    isRowsLoading.value = true;
    rowsError.value = '';
    try {
      final result = await _repository.fetchShops(
        dashboard: snapshot,
        categoryId: categoryFilter.value,
        zoneId: zoneFilter.value,
        status: section.value == DashboardSection.approvals
            ? ShopStatus.pending.name
            : statusFilter.value,
        search: search.value,
        page: page.value,
        pageSize: pageSize,
      );
      if (_disposed || requestId != _rowRequestId) return;
      shops.assignAll(result.shops);
      hasMore.value = result.hasMore;
    } catch (error) {
      if (_disposed || requestId != _rowRequestId) return;
      shops.clear();
      hasMore.value = false;
      rowsError.value = _message(error, 'Could not load the shop list.');
    } finally {
      if (!_disposed && requestId == _rowRequestId) isRowsLoading.value = false;
    }
  }

  String _message(Object error, String prefix) {
    if (error is PostgrestException) {
      final code = error.code;
      return code == null ? '$prefix Please retry.' : '$prefix Database error: $code.';
    }
    return '$prefix Check your connection and retry.';
  }

  @override
  void onClose() {
    _disposed = true;
    _searchDebounce?.cancel();
    _rowRequestId++;
    final realtime = _realtime;
    if (realtime != null) unawaited(realtime.close());
    super.onClose();
  }
}
