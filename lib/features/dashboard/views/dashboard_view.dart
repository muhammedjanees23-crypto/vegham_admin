import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/layouts/admin_layout.dart';
import '../../../app/routes/app_routes.dart';
import '../../../app/layouts/widgets/admin_sidebar.dart';
import '../../../app/layouts/widgets/admin_visuals.dart';
import '../../../core/services/admin_realtime_refresh.dart';
import '../../auth/viewmodels/auth_viewmodel.dart';
import '../models/dashboard_data.dart';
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
        Get.offNamed(AppRoutes.shops);
        break;
      case AdminDestination.approvals:
        Get.offNamed(AppRoutes.shops, parameters: {'status': 'pending'});
        break;
      case AdminDestination.products:
        Get.offNamed(AppRoutes.products);
        break;
      case AdminDestination.settings:
        _showUpcoming('Settings', 'Profile and logout are available in the administrator menu.');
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
      final snapshot = dashboard.data.value;
      final error = dashboard.errorMessage.value;
      final loading = dashboard.isLoading.value;
      final live = dashboard.live.value;
      final updated = dashboard.lastUpdated.value;
      final email = auth.admin.value?.email ?? '';
      final title = switch (selected) {
        AdminDestination.shops => 'Shops',
        AdminDestination.approvals => 'Approvals',
        _ => 'Dashboard',
      };

      Widget body;
      if (loading && snapshot == null) {
        body = const Center(child: CircularProgressIndicator());
      } else if (error.isNotEmpty || snapshot == null) {
        body = Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_outlined, size: 38, color: AdminVisuals.muted),
                const SizedBox(height: 12),
                Text(error.isEmpty ? 'Could not load dashboard.' : error,
                    textAlign: TextAlign.center),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: loading ? null : dashboard.refreshDashboard,
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        );
      } else {
        body = _content(snapshot, section, loading, updated, live);
      }
      return AdminLayout(
        title: title,
        subtitle: 'Overview of shops, approvals and products',
        email: email,
        selected: selected,
        pendingCount: snapshot?.pendingShops ?? 0,
        onDestination: _select,
        onSearch: dashboard.setSearch,
        onLogout: () => auth.logout(),
        body: body,
      );
    });
  }

  Widget _content(
    DashboardData snapshot,
    DashboardSection section,
    bool loading,
    DateTime? updated,
    AdminRealtimeStatus live,
  ) {
    return LayoutBuilder(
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
                          updated == null ? adminRealtimeLabel(live) :
                              '${adminRealtimeLabel(live)} · Updated ${TimeOfDay.fromDateTime(updated).format(context)}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AdminVisuals.muted,
                              ),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: loading ? null : dashboard.refreshDashboard,
                        icon: const Icon(Icons.refresh, size: 18),
                        label: Text(loading ? 'Refreshing…' : 'Refresh'),
                      ),
                    ],
                  ),
                  if (loading) const LinearProgressIndicator(),
                  const SizedBox(height: 8),
                  _statistics(width, snapshot),
                  const SizedBox(height: 20),
                  _chartAndFilter(width, snapshot),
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
    );
  }

  Widget _statistics(double width, DashboardData snapshot) {
    // User requirement: two cards per row on mobile.
    final columns = width >= 1150 ? 5 : width >= 760 ? 3 : 2;
    final gap = width < 480 ? 12.0 : 16.0;
    // Small rounding allowance prevents a trailing card wrapping on Web.
    final itemWidth = (width - (columns - 1) * gap) / columns - 0.01;

    final metrics = [
      DashboardStatCard(
        label: 'Total Registered Shops',
        value: _format(snapshot.totalShops),
        icon: Icons.storefront_outlined,
        watermark: Icons.storefront,
        background: const Color(0xFFE6F8EA),
        foreground: const Color(0xFF08852D),
      ),
      DashboardStatCard(
        label: 'Active Shops',
        value: _format(snapshot.activeShops),
        icon: Icons.check_circle,
        watermark: Icons.storefront,
        background: const Color(0xFFE0F8EC),
        foreground: const Color(0xFF07872E),
      ),
      DashboardStatCard(
        label: 'Pending Approvals',
        value: _format(snapshot.pendingShops),
        icon: Icons.access_time_rounded,
        watermark: Icons.assignment_outlined,
        background: const Color(0xFFFFF8E9),
        foreground: const Color(0xFFD79C06),
      ),
      DashboardStatCard(
        label: 'Rejected Shops',
        value: _format(snapshot.rejectedShops),
        icon: Icons.cancel_rounded,
        watermark: Icons.assignment_late_outlined,
        background: const Color(0xFFFCECEF),
        foreground: const Color(0xFFBD3846),
      ),
      DashboardStatCard(
        label: 'Total Products',
        value: _format(snapshot.totalProducts),
        icon: Icons.inventory_2_outlined,
        watermark: Icons.inventory_2,
        background: const Color(0xFFE1F8EC),
        foreground: const Color(0xFF087D31),
      ),
    ];
    return Wrap(
      spacing: gap,
      runSpacing: gap,
      children: [
        for (final card in metrics) SizedBox(width: itemWidth, child: card),
      ],
    );
  }

  Widget _chartAndFilter(double width, DashboardData snapshot) {
    final chart = CategoryChart(
      categories: snapshot.categories,
      // Separate exact count queries can complete at slightly different
      // instants. The donut denominator is the sum of its own segments.
      total: snapshot.categorizedShopCount,
    );
    final filter = ShopFilterPanel(onApply: _scrollToTable);
    if (width >= 1160) {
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
