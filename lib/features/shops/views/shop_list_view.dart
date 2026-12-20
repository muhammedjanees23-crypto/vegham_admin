import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/layouts/admin_layout.dart';
import '../../../app/layouts/widgets/admin_sidebar.dart';
import '../../../app/layouts/widgets/admin_visuals.dart';
import '../../../app/routes/app_routes.dart';
import '../../../core/services/admin_realtime_refresh.dart';
import '../../auth/viewmodels/auth_viewmodel.dart';
import '../models/shop_record.dart';
import '../viewmodels/shop_viewmodel.dart';
import '../widgets/shop_details_dialog.dart';
import '../widgets/shop_form_dialog.dart';

class ShopListView extends StatefulWidget {
  const ShopListView({super.key});

  @override
  State<ShopListView> createState() => _ShopListViewState();
}

class _ShopListViewState extends State<ShopListView> {
  final vm = Get.find<ShopViewModel>();
  final auth = Get.find<AuthViewModel>();

  @override
  void initState() {
    super.initState();
    final requestedId = Get.parameters['shopId'];
    final action = Get.parameters['action'];
    if (requestedId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await vm.ready;
        if (!mounted || vm.lookups.value == null) return;
        try {
          final shop = await vm.getShop(requestedId);
          if (!mounted) return;
          switch (action) {
            case 'edit':
              await _form(shop);
              break;
            case 'approve':
              if (shop.status == ShopApproval.pending) {
                await _confirmStatus(shop, true);
              } else {
                _notify('Shop is no longer pending.');
              }
              break;
            case 'reject':
              if (shop.status == ShopApproval.pending) {
                await _confirmStatus(shop, false);
              } else {
                _notify('Shop is no longer pending.');
              }
              break;
            case 'activate':
              await _confirmActive(shop, true);
              break;
            case 'deactivate':
              await _confirmActive(shop, false);
              break;
            default:
              await _details(shop);
          }
        } catch (e) {
          if (mounted) _notify(vm.message(e));
        }
      });
    }
  }

  void _notify(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _form([ShopRecord? shop]) async {
    final options = vm.lookups.value;
    if (options == null || vm.isSaving.value) return;
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ShopFormDialog(controller: vm, options: options, shop: shop),
    );
    if (result == true && mounted) {
      _notify(shop == null ? 'Shop created. Awaiting approval.' : 'Shop details saved.');
    }
  }

  Future<void> _details(ShopRecord shop) async {
    final action = await showDialog<String>(
      context: context,
      builder: (context) => ShopDetailsDialog(
        shop: shop,
        onEdit: () => Navigator.pop(context, 'edit'),
        onProducts: () => Navigator.pop(context, 'products'),
      ),
    );
    if (!mounted) return;
    if (action == 'edit') await _form(shop);
    if (action == 'products') _products(shop);
  }

  void _products([ShopRecord? shop]) {
    Get.offNamed(shop == null ? AppRoutes.products : AppRoutes.productsForShop(shop.id));
  }

  Future<void> _confirmStatus(ShopRecord shop, bool approve) async {
    if (shop.status != ShopApproval.pending || vm.isSaving.value) return;
    final verb = approve ? 'Approve' : 'Reject';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$verb ${shop.shopName}?'),
        content: Text(approve
            ? 'The shop will be approved and remain inactive until you activate it.'
            : 'The registration will be rejected and the shop will remain inactive.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: Text(verb)),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    await _run(approve ? () => vm.approve(shop.id) : () => vm.reject(shop.id),
        approve ? 'Shop approved.' : 'Shop rejected.');
  }

  Future<void> _confirmActive(ShopRecord shop, bool active) async {
    if (shop.status != ShopApproval.approved) {
      _notify('Approve the shop before changing its active status.');
      return;
    }
    if (shop.active == active || vm.isSaving.value) return;
    final verb = active ? 'Activate' : 'Deactivate';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$verb ${shop.shopName}?'),
        content: Text(active ? 'The approved shop will be active.' : 'The shop will be marked inactive.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: Text(verb)),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    await _run(() => vm.setActive(shop.id, active), active ? 'Shop activated.' : 'Shop deactivated.');
  }

  Future<void> _run(Future<void> Function() operation, String success) async {
    try {
      await operation();
      if (mounted) _notify(success);
    } catch (error) {
      if (mounted) _notify(vm.message(error));
    }
  }

  void _navigate(AdminDestination destination) {
    switch (destination) {
      case AdminDestination.dashboard:
        Get.offNamed(AppRoutes.dashboard);
        break;
      case AdminDestination.shops:
        vm.setStatus('');
        break;
      case AdminDestination.approvals:
        vm.setStatus('pending');
        break;
      case AdminDestination.products:
        _products();
        break;
      case AdminDestination.settings:
        _notify('Profile and logout are available in the administrator menu.');
        break;
    }
  }

  @override
  Widget build(BuildContext context) => Obx(() {
    final pendingOnly = vm.status.value == 'pending';
    final count = vm.pending.value;
    final email = auth.admin.value?.email ?? '';
    return AdminLayout(
      title: pendingOnly ? 'Approvals' : 'Shop Management',
      subtitle: pendingOnly ? 'Review pending shop registrations' : 'Manage shop registrations, details and active status',
      email: email,
      selected: pendingOnly ? AdminDestination.approvals : AdminDestination.shops,
      pendingCount: count,
      onDestination: _navigate,
      onSearch: vm.setSearch,
      onLogout: () => auth.logout(),
      body: _body(),
    );
  });

  Widget _body() => Obx(() {
    final options = vm.lookups.value;
    final loading = vm.isLoading.value;
    final saving = vm.isSaving.value;
    final error = vm.error.value;
    final rows = vm.shops.toList(growable: false);
    final currentPage = vm.page.value;
    final hasMore = vm.hasMore.value;
    final category = vm.category.value;
    final zone = vm.zone.value;
    final status = vm.status.value;
    final live = vm.live.value;

    if (options == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: loading
              ? const CircularProgressIndicator()
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(error.isEmpty ? 'Unable to load shops.' : error, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    ElevatedButton(onPressed: vm.refreshAll, child: const Text('Retry')),
                  ],
                ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 12, spacing: 12,
            children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Registered shops', style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 4),
                Text(adminRealtimeLabel(live),
                    style: const TextStyle(fontSize: 12, color: AdminVisuals.muted)),
              ]),
              Wrap(
                spacing: 10, runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: loading || saving ? null : vm.refreshAll,
                    icon: const Icon(Icons.refresh, size: 18), label: const Text('Refresh'),
                  ),
                  ElevatedButton.icon(
                    onPressed: saving || options.owners.isEmpty ? null : () => _form(),
                    icon: const Icon(Icons.add, size: 19), label: const Text('Add shop'),
                  ),
                ],
              ),
            ],
          ),
          if (options.owners.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text('Add Shop requires an existing shop-owner account.'),
            ),
          const SizedBox(height: 18),
          _panel(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final cols = constraints.maxWidth >= 650 ? 3 : constraints.maxWidth >= 420 ? 2 : 1;
                final width = (constraints.maxWidth - (cols - 1) * 12) / cols - .01;
                return Wrap(
                  spacing: 12, runSpacing: 12,
                  children: [
                    SizedBox(width: width, child: _filter(
                      'Shop category', category, [
                        const ShopOption(id: '', label: 'All categories'), ...options.categories,
                      ], vm.setCategory)),
                    SizedBox(width: width, child: _filter(
                      'Delivery zone', zone, [
                        const ShopOption(id: '', label: 'All zones'), ...options.zones,
                      ], vm.setZone)),
                    SizedBox(width: width, child: _filter(
                      'Status', status, [
                        const ShopOption(id: '', label: 'All statuses'),
                        for (final value in ShopApproval.values)
                          ShopOption(id: value.name, label: value.label),
                      ], vm.setStatus)),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 18),
          _panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (loading || saving) const LinearProgressIndicator(),
                if (error.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(children: [
                      Text(error, textAlign: TextAlign.center),
                      TextButton(onPressed: vm.load, child: const Text('Retry')),
                    ]),
                  )
                else if (loading)
                  const Padding(padding: EdgeInsets.all(28), child: Center(child: CircularProgressIndicator()))
                else if (rows.isEmpty)
                  const Padding(padding: EdgeInsets.all(28), child: Center(child: Text('No shops found.')))
                else
                  LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minWidth: constraints.maxWidth),
                        child: DataTable(
                          headingRowColor: const WidgetStatePropertyAll(Color(0xFFF1F3F2)),
                          horizontalMargin: 12,
                          columnSpacing: 18,
                          columns: const [
                            DataColumn(label: Text('Shop name')),
                            DataColumn(label: Text('Category')),
                            DataColumn(label: Text('Delivery zone')),
                            DataColumn(label: Text('Owner')),
                            DataColumn(label: Text('Status')),
                            DataColumn(label: Text('Active')),
                            DataColumn(label: Text('Actions')),
                          ],
                          rows: rows.map((shop) => _row(shop, saving)).toList(),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 10),
                Wrap(
                  alignment: WrapAlignment.end,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(rows.isEmpty ? '0 results' : 'Showing ${currentPage * 20 + 1}–${currentPage * 20 + rows.length}'),
                    IconButton(
                      tooltip: 'Previous page',
                      onPressed: loading || saving || currentPage == 0 ? null : vm.previousPage,
                      icon: const Icon(Icons.chevron_left),
                    ),
                    IconButton(
                      tooltip: 'Next page',
                      onPressed: loading || saving || !hasMore ? null : vm.nextPage,
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  });

  Widget _panel({required Widget child}) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white, border: Border.all(color: AdminVisuals.border),
      borderRadius: BorderRadius.circular(14),
    ),
    child: child,
  );

  Widget _filter(String label, String value, List<ShopOption> options, ValueChanged<String> callback) =>
      InputDecorator(
        decoration: InputDecoration(labelText: label, contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6)),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            isExpanded: true, value: value,
            items: options.map((option) => DropdownMenuItem(value: option.id,
              child: Text(option.label, overflow: TextOverflow.ellipsis))).toList(),
            onChanged: (value) { if (value != null) callback(value); },
          ),
        ),
      );

  DataRow _row(ShopRecord shop, bool saving) => DataRow(cells: [
    DataCell(SizedBox(
      width: 195,
      child: Row(children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: SizedBox(width: 42, height: 38,
            child: shop.signedImage == null
                ? const ColoredBox(color: AdminVisuals.paleGreen,
                    child: Icon(Icons.storefront, size: 20, color: AdminVisuals.green))
                : Image.network(shop.signedImage!, fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const Icon(Icons.storefront))),
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(shop.shopName, maxLines: 2, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600))),
      ]),
    )),
    DataCell(Text(shop.category)),
    DataCell(Text(shop.zone)),
    DataCell(Text(shop.ownerName)),
    DataCell(_status(shop.status)),
    DataCell(Switch(
      value: shop.active,
      activeThumbColor: Colors.white,
      activeTrackColor: AdminVisuals.green,
      onChanged: saving || shop.status != ShopApproval.approved ? null : (value) => _confirmActive(shop, value),
    )),
    DataCell(Row(mainAxisSize: MainAxisSize.min, children: [
      if (shop.status == ShopApproval.pending) ...[
        IconButton(tooltip: 'Approve', color: AdminVisuals.green, icon: const Icon(Icons.check_circle_outline),
          onPressed: saving ? null : () => _confirmStatus(shop, true)),
        IconButton(tooltip: 'Reject', color: const Color(0xFFBE3545), icon: const Icon(Icons.cancel_outlined),
          onPressed: saving ? null : () => _confirmStatus(shop, false)),
      ],
      IconButton(tooltip: 'Edit shop', icon: const Icon(Icons.edit_outlined),
          onPressed: saving ? null : () => _form(shop)),
      IconButton(tooltip: 'View products', icon: const Icon(Icons.inventory_2_outlined),
          onPressed: saving ? null : () => _products(shop)),
      IconButton(tooltip: 'View shop', icon: const Icon(Icons.visibility_outlined),
          onPressed: saving ? null : () => _details(shop)),
    ])),
  ]);

  Widget _status(ShopApproval status) {
    final color = switch (status) {
      ShopApproval.pending => const Color(0xFF986A00),
      ShopApproval.approved => AdminVisuals.green,
      ShopApproval.rejected => const Color(0xFFB92635),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: color.withValues(alpha: .10), borderRadius: BorderRadius.circular(8)),
      child: Text(status.label, style: TextStyle(fontWeight: FontWeight.w600, color: color)),
    );
  }
}
