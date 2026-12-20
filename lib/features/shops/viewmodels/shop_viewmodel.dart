import 'dart:async';

import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/services/admin_realtime_refresh.dart';
import '../models/shop_record.dart';
import '../repositories/shop_repository.dart';

class ShopViewModel extends GetxController {
  ShopViewModel(this._repository, this._client);
  final ShopRepository _repository;
  final SupabaseClient _client;
  final live = AdminRealtimeStatus.connecting.obs;
  AdminRealtimeRefresh? _realtime;

  final lookups = Rxn<ShopLookups>();
  final shops = <ShopRecord>[].obs;
  final isLoading = false.obs;
  final isSaving = false.obs;
  final error = ''.obs;
  final pending = 0.obs;
  final category = ''.obs;
  final zone = ''.obs;
  final status = ''.obs;
  final search = ''.obs;
  final page = 0.obs;
  final hasMore = false.obs;
  late final Future<void> ready;
  Timer? _debounce;
  int _requestId = 0;
  bool _closed = false;

  @override
  void onInit() {
    super.onInit();
    if (Get.parameters['status'] == 'pending') status.value = 'pending';
    ready = refreshAll();
    _realtime = AdminRealtimeRefresh(
      client: _client,
      name: 'shops',
      tables: const ['shops'],
      canRefresh: () => !isLoading.value && !isSaving.value && !(_debounce?.isActive ?? false),
      onRefresh: () => lookups.value == null ? refreshAll() : load(),
      onStatus: (status) {
        if (!_closed) live.value = status;
      },
    )..start();
  }

  Future<void> refreshAll() async {
    if (_closed) return;
    _debounce?.cancel();
    final token = ++_requestId;
    isLoading.value = true;
    error.value = '';
    try {
      final options = await _repository.lookups();
      if (_closed || token != _requestId) return;
      lookups.value = options;
      if (!options.categories.any((item) => item.id == category.value)) category.value = '';
      if (!options.zones.any((item) => item.id == zone.value)) zone.value = '';
      page.value = 0;
      await load();
    } catch (e) {
      if (!_closed && token == _requestId) error.value = message(e);
    } finally {
      if (!_closed && token == _requestId) isLoading.value = false;
    }
  }

  Future<void> load() async {
    final options = lookups.value;
    if (_closed || options == null) return;
    _debounce?.cancel();
    final token = ++_requestId;
    isLoading.value = true;
    error.value = '';
    try {
      final results = await Future.wait<Object>([
        _repository.list(
          lookups: options, search: search.value, categoryId: category.value,
          zoneId: zone.value, status: status.value, page: page.value,
        ),
        _repository.pendingCount(),
      ]);
      if (_closed || token != _requestId) return;
      final result = results[0] as ShopPage;
      shops.assignAll(result.rows);
      hasMore.value = result.hasMore;
      pending.value = results[1] as int;
    } catch (e) {
      if (!_closed && token == _requestId) {
        shops.clear();
        hasMore.value = false;
        error.value = message(e);
      }
    } finally {
      if (!_closed && token == _requestId) isLoading.value = false;
    }
  }

  void setSearch(String value) {
    search.value = value;
    page.value = 0;
    _debounce?.cancel();
    if (lookups.value == null) return;
    _requestId++;
    isLoading.value = true;
    _debounce = Timer(const Duration(milliseconds: 350), () => unawaited(load()));
  }

  void setCategory(String value) { category.value = value; _reloadFirst(); }
  void setZone(String value) { zone.value = value; _reloadFirst(); }
  void setStatus(String value) { status.value = value; _reloadFirst(); }
  void _reloadFirst() { page.value = 0; unawaited(load()); }

  void nextPage() {
    if (hasMore.value && !isLoading.value) {
      page.value++;
      unawaited(load());
    }
  }
  void previousPage() {
    if (page.value > 0 && !isLoading.value) {
      page.value--;
      unawaited(load());
    }
  }

  Future<ShopRecord> getShop(String id) async {
    final options = lookups.value;
    if (options == null) throw const ShopOperationException('Shop data is not ready.');
    return _repository.getById(id, options);
  }

  Future<void> create(ShopDraft draft) => _save(() => _repository.create(draft));
  Future<void> edit(ShopRecord shop, ShopDraft draft) => _save(() => _repository.edit(shop, draft));
  Future<void> approve(String id) => _save(() => _repository.approve(id));
  Future<void> reject(String id) => _save(() => _repository.reject(id));
  Future<void> setActive(String id, bool value) => _save(() => _repository.setActive(id, value));

  Future<void> _save(Future<void> Function() operation) async {
    if (isSaving.value) throw const ShopOperationException('Another operation is in progress.');
    isSaving.value = true;
    try {
      await operation();
      if (!_closed) {
        page.value = 0;
        await load();
      }
    } finally {
      if (!_closed) isSaving.value = false;
    }
  }

  String message(Object e) {
    if (e is ShopOperationException) return e.message;
    if (e is PostgrestException) {
      return 'Database request failed (${e.code ?? 'unknown'}). Check permissions or data and retry.';
    }
    if (e is StorageException) return 'Photo storage request failed. Check file limits and storage permissions.';
    return 'The operation could not be completed. Check your connection and refresh.';
  }

  @override
  void onClose() {
    _closed = true;
    _debounce?.cancel();
    _requestId++;
    final realtime = _realtime;
    if (realtime != null) unawaited(realtime.close());
    super.onClose();
  }
}
