import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/layouts/widgets/admin_visuals.dart';
import '../models/dashboard_data.dart';
import '../viewmodels/dashboard_viewmodel.dart';
import 'dashboard_panel.dart';

class RecentShopsTable extends GetView<DashboardViewModel> {
  const RecentShopsTable({
    super.key,
    required this.title,
    required this.onViewAll,
  });
  final String title;
  final VoidCallback onViewAll;

  static const _headings = [
    '#', 'Shop Name', 'Category', 'Delivery Zone', 'Owner',
    'Registered On', 'Status', 'Actions'
  ];

  @override
  Widget build(BuildContext context) {
    return DashboardPanel(
      padding: const EdgeInsets.fromLTRB(14, 15, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              ),
              TextButton.icon(
                onPressed: onViewAll,
                label: const Text('View All Shops', style: TextStyle(fontSize: 12)),
                icon: const Icon(Icons.arrow_forward, size: 16),
                iconAlignment: IconAlignment.end,
                style: TextButton.styleFrom(foregroundColor: AdminVisuals.green),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Obx(() {
            final rows = controller.shops.toList(growable: false);
            final loading = controller.isRowsLoading.value;
            final error = controller.rowsError.value;
            final page = controller.page.value;
            final hasMore = controller.hasMore.value;
            final pageSize = controller.pageSize;
            if (loading) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 34),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (error.isNotEmpty) {
              return Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Text(error, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    OutlinedButton(onPressed: controller.loadShops, child: const Text('Retry')),
                  ],
                ),
              );
            }
            if (rows.isEmpty) {
              return Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.all(28),
                    child: Center(child: Text('No shops match these filters.')),
                  ),
                  if (page > 0)
                    TextButton(onPressed: controller.previousPage, child: const Text('Previous page')),
                ],
              );
            }

            return Column(
              children: [
                LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: constraints.maxWidth < 1090 ? 1090 : constraints.maxWidth,
                  child: Table(
                    defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                    columnWidths: const {
                      0: FixedColumnWidth(46),
                      1: FlexColumnWidth(2.05),
                      2: FlexColumnWidth(1.65),
                      3: FlexColumnWidth(1.05),
                      4: FlexColumnWidth(1.20),
                      5: FlexColumnWidth(1.65),
                      6: FlexColumnWidth(1.15),
                      7: FixedColumnWidth(140),
                    },
                    children: [
                      TableRow(
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F3F2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        children: [
                          for (final label in _headings)
                            _cell(
                              Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                              vertical: 12,
                            ),
                        ],
                      ),
                      for (var index = 0; index < rows.length; index++)
                        _row(context, page * pageSize + index, rows[index]),
                    ],
                  ),
                ),
              ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  alignment: WrapAlignment.end,
                  children: [
                    Text(
                      'Showing ${page * pageSize + 1}–${page * pageSize + rows.length}',
                      style: const TextStyle(fontSize: 12, color: AdminVisuals.muted),
                    ),
                    IconButton(
                      tooltip: 'Previous page',
                      onPressed: page > 0 ? controller.previousPage : null,
                      icon: const Icon(Icons.chevron_left),
                    ),
                    IconButton(
                      tooltip: 'Next page',
                      onPressed: hasMore ? controller.nextPage : null,
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  TableRow _row(BuildContext context, int index, DashboardShop shop) {
    return TableRow(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AdminVisuals.border, width: .6)),
      ),
      children: [
        _cell(Text('${index + 1}', style: const TextStyle(fontSize: 12))),
        _cell(
          Row(
            children: [
              _thumbnail(shop),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  shop.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
        _cell(Align(
          alignment: Alignment.centerLeft,
          child: _chip(shop.category, _categoryIcon(shop.category),
              _categoryColor(shop.category), _categoryBackground(shop.category)),
        )),
        _cell(Align(
          alignment: Alignment.centerLeft,
          child: _chip(shop.zone, null, const Color(0xFF47534D), const Color(0xFFF0F2F1)),
        )),
        _cell(Text(shop.owner, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12))),
        _cell(Text(shop.registeredOn, maxLines: 2, style: const TextStyle(fontSize: 12))),
        _cell(Align(
          alignment: Alignment.centerLeft,
          child: _statusChip(shop.status),
        )),
        _cell(_actions(context, shop)),
      ],
    );
  }

  Widget _cell(Widget child, {double vertical = 8}) =>
      Padding(padding: EdgeInsets.symmetric(horizontal: 8, vertical: vertical), child: child);

  Widget _thumbnail(DashboardShop shop) {
    final placeholder = ColoredBox(
      color: _categoryBackground(shop.category),
      child: Icon(_categoryIcon(shop.category), size: 19, color: _categoryColor(shop.category)),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(5),
      child: SizedBox(
        width: 39,
        height: 34,
        child: shop.imageUrl == null || shop.imageUrl!.isEmpty
            ? placeholder
            : Image.network(
                shop.imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stack) => placeholder,
              ),
      ),
    );
  }

  Widget _actions(BuildContext context, DashboardShop shop) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (shop.status == ShopStatus.pending) ...[
            _action(
              label: 'Approve shop — Step 10',
              icon: Icons.check,
              color: Colors.white,
              background: AdminVisuals.green,
              onTap: null,
            ),
            const SizedBox(width: 5),
            _action(
              label: 'Reject shop — Step 10',
              icon: Icons.close,
              color: const Color(0xFFB92635),
              background: const Color(0xFFFFF4F4),
              border: const Color(0xFFE8A2A9),
              onTap: null,
            ),
          ] else ...[
            _action(
              label: 'Edit shop — Step 10',
              icon: Icons.edit_outlined,
              color: AdminVisuals.ink,
              background: const Color(0xFFEEF1F0),
              onTap: null,
            ),
            if (shop.status == ShopStatus.approved) ...[
              const SizedBox(width: 3),
              Tooltip(
                message: shop.isActive ? 'Active — editing enabled in Step 10' : 'Inactive — editing enabled in Step 10',
                child: SizedBox(
                  width: 33,
                  height: 28,
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: Switch(
                      value: shop.isActive,
                      activeThumbColor: Colors.white,
                      activeTrackColor: AdminVisuals.green,
                      onChanged: null,
                    ),
                  ),
                ),
              ),
            ],
          ],
          const SizedBox(width: 5),
          _action(
            label: 'View shop details',
            icon: Icons.visibility_outlined,
            color: AdminVisuals.ink,
            background: const Color(0xFFEEF1F0),
            onTap: () => _view(context, shop),
          ),
        ],
      );

  Widget _action({
    required String label,
    required IconData icon,
    required Color color,
    required Color background,
    required VoidCallback? onTap,
    Color? border,
  }) =>
      Tooltip(
        message: label,
        child: Material(
          color: onTap == null ? background.withValues(alpha: .45) : background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(7),
            side: border == null ? BorderSide.none : BorderSide(color: border),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(7),
            onTap: onTap,
            child: SizedBox(width: 31, height: 30, child: Icon(icon, size: 17, color: onTap == null ? color.withValues(alpha: .45) : color)),
          ),
        ),
      );

  void _view(BuildContext context, DashboardShop shop) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(shop.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Category: ${shop.category}'),
            const SizedBox(height: 8),
            Text('Delivery zone: ${shop.zone}'),
            const SizedBox(height: 8),
            Text('Owner: ${shop.owner}'),
            const SizedBox(height: 8),
            Text('Status: ${shop.status.label}'),
            const SizedBox(height: 12),
            Text('Active: ${shop.isActive ? 'Yes' : 'No'}'),
            const SizedBox(height: 8),
            Text('Registered: ${shop.registeredOn}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _statusChip(ShopStatus status) => switch (status) {
        ShopStatus.pending => _chip(
            status.label, Icons.access_time, const Color(0xFF926600), const Color(0xFFFFF3C9)),
        ShopStatus.approved => _chip(
            status.label, Icons.check_circle_outline, AdminVisuals.green, const Color(0xFFDCF6E2)),
        ShopStatus.rejected => _chip(
            status.label, Icons.close, const Color(0xFFB92635), const Color(0xFFFFE4E7)),
      };

  Widget _chip(String label, IconData? icon, Color color, Color background) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(7)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[Icon(icon, size: 15, color: color), const SizedBox(width: 4)],
            Flexible(
              child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      );

  IconData _categoryIcon(String category) => switch (category) {
        'Food & Restaurant' => Icons.restaurant,
        'Groceries' => Icons.shopping_cart_outlined,
        'Vegetables & Fruits' => Icons.eco_outlined,
        'Bakery' => Icons.bakery_dining_outlined,
        'Medicines' => Icons.medical_services_outlined,
        'Stationery' => Icons.edit_note,
        _ => Icons.storefront_outlined,
      };

  Color _categoryColor(String category) => switch (category) {
        'Bakery' => const Color(0xFF9E6014),
        'Medicines' => const Color(0xFF1973A5),
        _ => AdminVisuals.green,
      };

  Color _categoryBackground(String category) => switch (category) {
        'Bakery' => const Color(0xFFFFF0D9),
        'Medicines' => const Color(0xFFE2F4FC),
        _ => const Color(0xFFE7F8DF),
      };
}
