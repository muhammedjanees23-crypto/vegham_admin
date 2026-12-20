import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/layouts/admin_layout.dart';
import '../../../app/layouts/widgets/admin_sidebar.dart';
import '../../../app/layouts/widgets/admin_visuals.dart';
import '../../../app/routes/app_routes.dart';
import '../../../core/services/admin_realtime_refresh.dart';
import '../../auth/viewmodels/auth_viewmodel.dart';
import '../models/product_record.dart';
import '../viewmodels/product_viewmodel.dart';

class ProductView extends StatefulWidget {
  const ProductView({super.key, required this.scope});
  final String scope;

  @override
  State<ProductView> createState() => _ProductViewState();
}

class _ProductViewState extends State<ProductView> {
  late final vm = Get.find<ProductViewModel>(tag: widget.scope);
  final auth = Get.find<AuthViewModel>();

  @override
  void initState() {
    super.initState();
    vm.initialize(widget.scope == 'shop-products' ? (Get.parameters['id'] ?? 'invalid-shop') : null);
  }

  void _navigate(AdminDestination destination) {
    switch (destination) {
      case AdminDestination.dashboard:
        Get.offNamed(AppRoutes.dashboard);
        break;
      case AdminDestination.shops:
        Get.offNamed(AppRoutes.shops);
        break;
      case AdminDestination.approvals:
        Get.offNamed(AppRoutes.shops, parameters: {'status': 'pending'});
        break;
      case AdminDestination.products:
        if (vm.shopScoped) {
          Get.offNamed(AppRoutes.products);
        } else {
          vm.setShop('');
        }
        break;
      case AdminDestination.settings:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile and logout are available in the administrator menu.')),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) => Obx(() {
    final data = vm.options.value;
    final email = auth.admin.value?.email ?? '';
    final activeShop = vm.shop.value;
    final shopName = data?.shops.where((item) => item.id == activeShop).firstOrNull?.label;

    return AdminLayout(
      title: vm.shopScoped ? 'Shop Products' : 'Products',
      subtitle: vm.shopScoped ? (shopName ?? 'Shop product catalog') : 'Browse products listed by registered shops',
      email: email,
      selected: AdminDestination.products,
      pendingCount: data?.pending ?? 0,
      onDestination: _navigate,
      onSearch: vm.setSearch,
      searchHint: 'Search products...',
      onLogout: () => auth.logout(),
      body: _body(),
    );
  });

  Widget _body() => Obx(() {
    final lookups = vm.options.value;
    final loading = vm.isLoading.value;
    final error = vm.error.value;
    final status = vm.live.value;
    final rows = vm.products.toList(growable: false);
    final selectedShop = vm.shop.value;
    final selectedCategory = vm.category.value;
    final availability = vm.availability.value;
    final page = vm.page.value;
    final hasMore = vm.hasMore.value;

    if (lookups == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: loading
              ? const CircularProgressIndicator()
              : Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(error.isEmpty ? 'Unable to load product catalog.' : error, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  ElevatedButton(onPressed: vm.refresh, child: const Text('Retry')),
                ]),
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
            spacing: 12, runSpacing: 8,
            children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Product catalog', style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 4),
                Text(adminRealtimeLabel(status), style: const TextStyle(fontSize: 12, color: AdminVisuals.muted)),
              ]),
              Wrap(spacing: 8, runSpacing: 8, children: [
                if (vm.shopScoped)
                  OutlinedButton.icon(
                    onPressed: () => Get.offNamed(AppRoutes.shops),
                    icon: const Icon(Icons.arrow_back, size: 18),
                    label: const Text('Shops'),
                  ),
                OutlinedButton.icon(
                  onPressed: loading ? null : vm.refresh,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Refresh'),
                ),
              ]),
            ],
          ),
          const SizedBox(height: 16),
          _panel(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final fields = <Widget>[
                  if (!vm.shopScoped)
                    _filter('Shop', selectedShop, [
                      const ProductOption('', 'All shops'), ...lookups.shops,
                    ], vm.setShop),
                  _filter('Category', selectedCategory, [
                    const ProductOption('', 'All categories'), ...lookups.categories,
                  ], vm.setCategory),
                  _filter('Availability', availability, const [
                    ProductOption('', 'All products'),
                    ProductOption('available', 'Marked available'),
                    ProductOption('unavailable', 'Marked unavailable'),
                  ], vm.setAvailability),
                ];
                final columns = constraints.maxWidth >= 650 ? fields.length : constraints.maxWidth >= 420 ? 2 : 1;
                final width = (constraints.maxWidth - (columns - 1) * 12) / columns - .01;
                return Wrap(spacing: 12, runSpacing: 12, children: [
                  for (final field in fields) SizedBox(width: width, child: field),
                ]);
              },
            ),
          ),
          const SizedBox(height: 16),
          _panel(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (loading)
                const Padding(padding: EdgeInsets.all(28), child: Center(child: CircularProgressIndicator()))
              else if (error.isNotEmpty)
                Padding(padding: const EdgeInsets.all(18), child: Column(children: [
                  Text(error, textAlign: TextAlign.center),
                  TextButton(onPressed: vm.refresh, child: const Text('Retry')),
                ]))
              else if (rows.isEmpty)
                const Padding(padding: EdgeInsets.all(25), child: Center(child: Text('No products match these filters.')))
              else
                LayoutBuilder(builder: (context, constraints) {
                  if (constraints.maxWidth < 650) {
                    return Column(children: [
                      for (final row in rows) _mobileRow(row),
                    ]);
                  }
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minWidth: constraints.maxWidth),
                      child: DataTable(
                        headingRowColor: const WidgetStatePropertyAll(Color(0xFFF1F3F2)),
                        horizontalMargin: 12, columnSpacing: 18,
                        columns: const [
                          DataColumn(label: Text('Product')),
                          DataColumn(label: Text('Shop')),
                          DataColumn(label: Text('Category')),
                          DataColumn(label: Text('Selling price')),
                          DataColumn(label: Text('Offer price')),
                          DataColumn(label: Text('Quantity / unit')),
                          DataColumn(label: Text('Stock status')),
                          DataColumn(label: Text('Details')),
                        ],
                        rows: rows.map(_tableRow).toList(),
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 10),
              Wrap(alignment: WrapAlignment.end, crossAxisAlignment: WrapCrossAlignment.center, children: [
                Text(rows.isEmpty ? '0 results' : 'Showing ${page * 20 + 1}–${page * 20 + rows.length}'),
                IconButton(tooltip: 'Previous page', onPressed: loading || page == 0 ? null : vm.previousPage,
                    icon: const Icon(Icons.chevron_left)),
                IconButton(tooltip: 'Next page', onPressed: loading || !hasMore ? null : vm.nextPage,
                    icon: const Icon(Icons.chevron_right)),
              ]),
            ]),
          ),
        ],
      ),
    );
  });

  Widget _panel({required Widget child}) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white, borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AdminVisuals.border),
    ),
    child: child,
  );

  Widget _filter(String label, String value, List<ProductOption> options, ValueChanged<String> onChanged) =>
      InputDecorator(
        decoration: InputDecoration(labelText: label, contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6)),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            isExpanded: true, value: options.any((option) => option.id == value) ? value : '',
            items: options.map((option) => DropdownMenuItem(
              value: option.id, child: Text(option.label, overflow: TextOverflow.ellipsis),
            )).toList(),
            onChanged: (value) { if (value != null) onChanged(value); },
          ),
        ),
      );

  String _price(double? value) => value == null ? '—' : '₹${value.toStringAsFixed(2)}';
  String _quantity(double value) => value == value.roundToDouble()
      ? value.toInt().toString() : value.toString();

  Widget _image(ProductRecord product, {double size = 45}) => ClipRRect(
    borderRadius: BorderRadius.circular(8),
    child: SizedBox(
      width: size, height: size,
      child: product.signedImage == null
          ? const ColoredBox(color: AdminVisuals.paleGreen,
              child: Icon(Icons.inventory_2_outlined, color: AdminVisuals.green))
          : Image.network(product.signedImage!, fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const Icon(Icons.inventory_2_outlined)),
    ),
  );

  Widget _stock(ProductRecord product) {
    final label = !product.inStock ? 'Out of stock' : product.available ? 'Available' : 'Unavailable';
    final color = product.inStock && product.available ? AdminVisuals.green : const Color(0xFFB92635);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(color: color.withValues(alpha: .1), borderRadius: BorderRadius.circular(7)),
      child: Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }

  DataRow _tableRow(ProductRecord product) => DataRow(cells: [
    DataCell(SizedBox(width: 180, child: Row(children: [
      _image(product), const SizedBox(width: 10),
      Expanded(child: Text(product.name, maxLines: 2, overflow: TextOverflow.ellipsis)),
    ]))),
    DataCell(Text(product.shopName)),
    DataCell(Text(product.categoryName)),
    DataCell(Text(_price(product.sellingPrice))),
    DataCell(Text(_price(product.offerPrice))),
    DataCell(Text('${_quantity(product.quantity)} ${product.unit}')),
    DataCell(_stock(product)),
    DataCell(IconButton(tooltip: 'View product details', onPressed: () => _details(product),
        icon: const Icon(Icons.visibility_outlined))),
  ]);

  Widget _mobileRow(ProductRecord product) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => _details(product),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _image(product, size: 58),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(product.name, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text('${product.shopName} · ${product.categoryName}',
                style: const TextStyle(color: AdminVisuals.muted, fontSize: 12)),
            const SizedBox(height: 6),
            Wrap(spacing: 8, runSpacing: 6, children: [
              Text(_price(product.sellingPrice), style: const TextStyle(fontWeight: FontWeight.w600)),
              if (product.offerPrice != null) Text('Offer ${_price(product.offerPrice)}'),
              Text('${_quantity(product.quantity)} ${product.unit}'),
              _stock(product),
            ]),
          ])),
          const Icon(Icons.chevron_right, size: 18),
        ]),
      ),
    ),
  );

  void _details(ProductRecord product) {
    final fields = <String, String>{
      'Shop': product.shopName, 'Category': product.categoryName,
      'Selling price': _price(product.sellingPrice), 'Offer price': _price(product.offerPrice),
      'Quantity': '${_quantity(product.quantity)} ${product.unit}',
      'Marked available': product.available ? 'Yes' : 'No',
      'Description': product.description.isEmpty ? '—' : product.description,
    };
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(product.name),
        content: SizedBox(width: 420, child: SingleChildScrollView(child: Column(
          mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: _image(product, size: 150)),
            const SizedBox(height: 14),
            for (final entry in fields.entries)
              Padding(padding: const EdgeInsets.symmetric(vertical: 5), child: Row(
                crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(child: Text(entry.key, style: const TextStyle(color: AdminVisuals.muted))),
                  const SizedBox(width: 12),
                  Expanded(flex: 2, child: SelectableText(entry.value)),
                ],
              )),
          ],
        ))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }
}
