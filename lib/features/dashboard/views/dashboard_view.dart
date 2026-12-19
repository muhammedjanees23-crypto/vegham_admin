import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/layouts/admin_layout.dart';
import '../../../app/layouts/widgets/admin_sidebar.dart';
import '../../../app/layouts/widgets/admin_visuals.dart';
import '../../auth/viewmodels/auth_viewmodel.dart';
import '../viewmodels/dashboard_viewmodel.dart';
import '../widgets/category_chart.dart';
import '../widgets/dashboard_stat_card.dart';
import '../widgets/recent_shops_table.dart';
import '../widgets/shop_filter_panel.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  final dashboard = Get.find<DashboardViewModel>();
  final auth = Get.find<AuthViewModel>();
  final tableKey = GlobalKey();
  final scrollController = ScrollController();

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  AdminDestination _selected(DashboardSection section) => switch (section) {
        DashboardSection.overview => AdminDestination.dashboard,
        DashboardSection.shops => AdminDestination.shops,
        DashboardSection.approvals => AdminDestination.approvals,
      };

  void _scrollToTable() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || tableKey.currentContext == null) return;
      Scrollable.ensureVisible(
        tableKey.currentContext!,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
        alignment: .04,
      );
    });
  }

  void _select(AdminDestination destination) {
    switch (destination) {
      case AdminDestination.dashboard:
        dashboard.navigate(DashboardSection.overview);
        if (scrollController.hasClients) {
          scrollController.animateTo(0, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
        }
        break;
      case AdminDestination.shops:
        dashboard.navigate(DashboardSection.shops);
        _scrollToTable();
        break;
      case AdminDestination.approvals:
        dashboard.navigate(DashboardSection.approvals);
        _scrollToTable();
        break;
      case AdminDestination.products:
        _showUpcoming('Product listing', 'Products will be connected to each shop in Step 11.');
        break;
      case AdminDestination.settings:
        _showUpcoming('Settings', 'Profile and logout are available in the administrator menu. Extra settings are outside the core assessment.');
        break;
    }
  }

  void _showUpcoming(String title, String message) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  String _format(int number) => number.toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (_) => ',',
      );

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final section = dashboard.section.value;
      final selected = _selected(section);
      final pendingCount = dashboard.pendingCount;
      final email = auth.admin.value?.email ?? '';
      final title = switch (selected) {
        AdminDestination.shops => 'Shops',
        AdminDestination.approvals => 'Approvals',
        _ => 'Dashboard',
      };
      return AdminLayout(
        title: title,
        subtitle: 'Overview of shops, approvals and products',
        email: email,
        selected: selected,
        pendingCount: pendingCount,
        onDestination: _select,
        onSearch: dashboard.setSearch,
        onLogout: () => auth.logout(),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final padding = constraints.maxWidth >= 1200 ? 26.0 : 16.0;
            return SingleChildScrollView(
              controller: scrollController,
              padding: EdgeInsets.all(padding),
              child: LayoutBuilder(
                builder: (context, bodyConstraints) {
                  final width = bodyConstraints.maxWidth;
                  final tableTitle = switch (section) {
                    DashboardSection.shops => 'Registered Shops',
                    DashboardSection.approvals => 'Pending Shop Approvals',
                    DashboardSection.overview => 'Recent Shop Approvals',
                  };
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Preview data — no live database changes',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AdminVisuals.muted,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _statistics(width),
                      const SizedBox(height: 20),
                      _chartAndFilter(width),
                      const SizedBox(height: 20),
                      RecentShopsTable(
                        key: tableKey,
                        title: tableTitle,
                        onViewAll: () => _select(AdminDestination.shops),
                      ),
                    ],
                  );
                },
              ),
            );
          },
        ),
      );
    });
  }

  Widget _statistics(double width) {
    final columns = width >= 1150 ? 5 : width >= 760 ? 3 : width >= 480 ? 2 : 1;
    const gap = 16.0;
    final itemWidth = (width - (columns - 1) * gap) / columns;

    return Obx(() {
      final metrics = [
        DashboardStatCard(
          label: 'Total Registered Shops',
          value: _format(dashboard.data.totalShops),
          icon: Icons.storefront_outlined,
          watermark: Icons.storefront,
          background: const Color(0xFFE6F8EA),
          foreground: const Color(0xFF08852D),
          trend: '+12%',
        ),
        DashboardStatCard(
          label: 'Active Shops',
          value: _format(dashboard.activeCount),
          icon: Icons.check_circle,
          watermark: Icons.storefront,
          background: const Color(0xFFE0F8EC),
          foreground: const Color(0xFF07872E),
          trend: '+8%',
        ),
        DashboardStatCard(
          label: 'Pending Approvals',
          value: _format(dashboard.pendingCount),
          icon: Icons.access_time_rounded,
          watermark: Icons.assignment_outlined,
          background: const Color(0xFFFFF8E9),
          foreground: const Color(0xFFD79C06),
          trend: '+18%',
        ),
        DashboardStatCard(
          label: 'Rejected Shops',
          value: _format(dashboard.rejectedCount),
          icon: Icons.cancel_rounded,
          watermark: Icons.assignment_late_outlined,
          background: const Color(0xFFFCECEF),
          foreground: const Color(0xFFBD3846),
          trend: '-5%',
          negative: true,
        ),
        DashboardStatCard(
          label: 'Total Products',
          value: _format(dashboard.data.totalProducts),
          icon: Icons.inventory_2_outlined,
          watermark: Icons.inventory_2,
          background: const Color(0xFFE1F8EC),
          foreground: const Color(0xFF087D31),
          trend: '+15%',
        ),
      ];
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final card in metrics) SizedBox(width: itemWidth, child: card),
        ],
      );
    });
  }

  Widget _chartAndFilter(double width) {
    final chart = CategoryChart(
      categories: dashboard.data.categories,
      total: dashboard.data.totalShops,
    );
    final filter = ShopFilterPanel(onApply: _scrollToTable);
    if (width >= 1160) {
      // LayoutBuilder children cannot calculate intrinsic dimensions.
      // Use equal minimum heights so each panel may grow when needed.
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 40,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 232),
              child: chart,
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            flex: 60,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 232),
              child: filter,
            ),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [chart, const SizedBox(height: 16), filter],
    );
  }
}
