import 'dart:async';

import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/services/admin_realtime_refresh.dart';
import '../models/product_record.dart';
import '../repositories/product_repository.dart';

class ProductViewModel extends GetxController {
  ProductViewModel(this._repository, this._client, this.scope);
  final ProductRepository _repository;
  final SupabaseClient _client;
  final String scope;

  final options = Rxn<ProductLookups>();
  final products = <ProductRecord>[].obs;
  final isLoading = false.obs;
  final error = ''.obs;
  final shop = ''.obs;
  final category = ''.obs;
  final availability = ''.obs;
  final search = ''.obs;
  final page = 0.obs;
  final hasMore = false.obs;
  final live = AdminRealtimeStatus.connecting.obs;
  String? _fixedShop;
  Timer? _debounce;
  AdminRealtimeRefresh? _realtime;
  bool _started = false, _closed = false;
  int _requestId = 0;

  bool get shopScoped => _fixedShop != null;

  void initialize(String? fixedShop) {
    if (_started) return;
    _started = true;
    _fixedShop = fixedShop;
    shop.value = fixedShop ?? '';
    unawaited(refresh());
    _realtime = AdminRealtimeRefresh(
      client: _client,
      name: scope,
      tables: const ['shops', 'products'],
      canRefresh: () => !isLoading.value && !(_debounce?.isActive ?? false),
      onRefresh: () => refresh(preservePage: true),
      onStatus: (status) { if (!_closed) live.value = status; },
    )..start();
  }

  Future<void> refresh({bool preservePage = false}) async {
    if (_closed) return;
    _debounce?.cancel();
    final token = ++_requestId;
    isLoading.value = true;
    error.value = '';
    try {
      final result = await _repository.lookups();
      if (_closed || token != _requestId) return;
      options.value = result;
      if (_fixedShop != null && !result.shops.any((item) => item.id == _fixedShop)) {
        products.clear();
        hasMore.value = false;
        error.value = 'This shop is unavailable or you do not have access.';
        return;
      }
      if (_fixedShop == null && !result.shops.any((item) => item.id == shop.value)) {
        shop.value = '';
      }
      if (!result.categories.any((item) => item.id == category.value)) category.value = '';
      if (!preservePage) page.value = 0;
      await load();
    } catch (e) {
      if (!_closed && token == _requestId) error.value = _message(e);
    } finally {
      if (!_closed && token == _requestId) isLoading.value = false;
    }
  }

  Future<void> load() async {
    final data = options.value;
    if (_closed || data == null) return;
    if (_fixedShop != null && !data.shops.any((item) => item.id == _fixedShop)) return;
    _debounce?.cancel();
    final token = ++_requestId;
    isLoading.value = true;
    error.value = '';
    try {
      final result = await _repository.list(
        options: data, shopId: _fixedShop ?? shop.value,
        category: category.value, availability: availability.value,
        search: search.value, page: page.value,
      );
      if (_closed || token != _requestId) return;
      products.assignAll(result.rows);
      hasMore.value = result.hasMore;
    } catch (e) {
      if (!_closed && token == _requestId) {
        products.clear();
        hasMore.value = false;
        error.value = _message(e);
      }
    } finally {
      if (!_closed && token == _requestId) isLoading.value = false;
    }
  }

  void setShop(String id) {
    if (shopScoped) return;
    shop.value = id;
    _firstPage();
  }

  void setCategory(String id) { category.value = id; _firstPage(); }
  void setAvailability(String value) { availability.value = value; _firstPage(); }
  void _firstPage() { page.value = 0; unawaited(load()); }

  void setSearch(String value) {
    search.value = value;
    page.value = 0;
    _debounce?.cancel();
    if (options.value == null) return;
    if (_fixedShop != null && !options.value!.shops.any((item) => item.id == _fixedShop)) return;
    _requestId++;
    isLoading.value = true;
    _debounce = Timer(const Duration(milliseconds: 350), () => unawaited(load()));
  }

  void nextPage() {
    if (!isLoading.value && hasMore.value) { page.value++; unawaited(load()); }
  }

  void previousPage() {
    if (!isLoading.value && page.value > 0) { page.value--; unawaited(load()); }
  }

  String _message(Object e) => e is PostgrestException
      ? 'Could not load products (database error: ${e.code ?? 'unknown'}).'
      : 'Could not load products. Check your connection and refresh.';

  @override
  void onClose() {
    _closed = true;
    _requestId++;
    _debounce?.cancel();
    final realtime = _realtime;
    if (realtime != null) unawaited(realtime.close());
    super.onClose();
  }
}
