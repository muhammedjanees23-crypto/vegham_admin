import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/layouts/widgets/admin_visuals.dart';
import '../viewmodels/dashboard_viewmodel.dart';
import '../models/dashboard_data.dart';
import 'dashboard_panel.dart';

class ShopFilterPanel extends GetView<DashboardViewModel> {
  const ShopFilterPanel({super.key, required this.onApply});
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    return DashboardPanel(
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 74,
            child: IgnorePointer(child: CustomPaint(painter: BottomWaves(sidebar: false))),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
            child: Obx(() {
              final fields = [
                _field(context, 'Shop Category', controller.categories,
                    controller.categoryDraft.value, (value) => controller.categoryDraft.value = value),
                _field(context, 'Delivery Zone', controller.zones,
                    controller.zoneDraft.value, (value) => controller.zoneDraft.value = value),
                _field(context, 'Status', controller.statuses,
                    controller.statusDraft.value, (value) => controller.statusDraft.value = value,
                    enabled: controller.section.value != DashboardSection.approvals),
              ];
              final button = ElevatedButton.icon(
                onPressed: () {
                  controller.applyFilters();
                  onApply();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminVisuals.green,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(0, 45),
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                ),
                icon: const Icon(Icons.filter_alt_outlined, size: 19),
                label: const Text('Apply Filter'),
              );
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Filter Shops', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 27),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth >= 620) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(child: fields[0]),
                            const SizedBox(width: 16),
                            Expanded(child: fields[1]),
                            const SizedBox(width: 16),
                            Expanded(child: fields[2]),
                            const SizedBox(width: 16),
                            button,
                          ],
                        );
                      }

                      return Wrap(
                        spacing: 12,
                        runSpacing: 14,
                        crossAxisAlignment: WrapCrossAlignment.end,
                        children: [
                          for (final field in fields)
                            SizedBox(
                              width: constraints.maxWidth >= 410
                                  ? (constraints.maxWidth - 12) / 2
                                  : constraints.maxWidth,
                              child: field,
                            ),
                          SizedBox(
                            width: constraints.maxWidth >= 410
                                ? (constraints.maxWidth - 12) / 2
                                : constraints.maxWidth,
                            child: button,
                          ),
                        ],
                      );
                    },
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _field(
    BuildContext context,
    String label,
    List<DashboardFilterOption> values,
    String value,
    ValueChanged<String> onChanged, {
    bool enabled = true,
  }) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelMedium?.copyWith(fontSize: 13)),
          const SizedBox(height: 7),
          Container(
            height: 45,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: AdminVisuals.border),
              borderRadius: BorderRadius.circular(9),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: value,
                icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 19),
                items: values.map((item) => DropdownMenuItem(
                  value: item.value,
                  child: Text(item.label, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)),
                )).toList(),
                onChanged: enabled ? (item) {
                  if (item != null) onChanged(item);
                } : null,
              ),
            ),
          ),
        ],
      );
}
