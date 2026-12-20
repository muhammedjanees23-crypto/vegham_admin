import 'package:flutter/material.dart';

import 'widgets/admin_header.dart';
import 'widgets/admin_sidebar.dart';
import 'widgets/admin_visuals.dart';

/// Reusable shell for admin features. Future shop and product pages use
/// this shell with their own title, navigation handlers and protected route.
class AdminLayout extends StatelessWidget {
  const AdminLayout({
    super.key,
    required this.title,
    required this.subtitle,
    required this.email,
    required this.selected,
    required this.pendingCount,
    required this.onDestination,
    required this.onSearch,
    required this.onLogout,
    required this.body,
    this.searchHint = 'Search shops...',
  });

  final String title;
  final String subtitle;
  final String email;
  final AdminDestination selected;
  final int pendingCount;
  final ValueChanged<AdminDestination> onDestination;
  final ValueChanged<String> onSearch;
  final VoidCallback onLogout;
  final Widget body;
  final String searchHint;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final mobile = constraints.maxWidth < 768;
        final collapsed = !mobile && constraints.maxWidth < 1024;
        Widget sidebar({required bool compact, required ValueChanged<AdminDestination> select,
          required VoidCallback logout}) =>
            AdminSidebar(
              width: compact ? 88 : 260,
              collapsed: compact,
              selected: selected,
              pendingCount: pendingCount,
              onSelect: select,
              onLogout: logout,
            );

        return Scaffold(
          backgroundColor: AdminVisuals.page,
          drawer: mobile
              ? Drawer(
                  width: 260,
                  child: Builder(
                    builder: (context) => sidebar(
                      compact: false,
                      select: (destination) {
                        Navigator.of(context).pop();
                        onDestination(destination);
                      },
                      logout: () {
                        Navigator.of(context).pop();
                        onLogout();
                      },
                    ),
                  ),
                )
              : null,
          body: SafeArea(
            child: Builder(
              builder: (context) => Row(
                children: [
                  if (!mobile)
                    sidebar(
                      compact: collapsed,
                      select: onDestination,
                      logout: onLogout,
                    ),
                  Expanded(
                    child: Column(
                      children: [
                        AdminHeader(
                          title: title,
                          subtitle: subtitle,
                          email: email,
                          pendingCount: pendingCount,
                          onSearch: onSearch,
                          searchHint: searchHint,
                          onApprovals: () => onDestination(AdminDestination.approvals),
                          onLogout: onLogout,
                          onOpenMenu: mobile ? () => Scaffold.of(context).openDrawer() : null,
                        ),
                        Expanded(child: body),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
