import 'package:flutter/material.dart';

import 'admin_visuals.dart';

class AdminHeader extends StatelessWidget {
  const AdminHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.email,
    required this.pendingCount,
    required this.onSearch,
    required this.onApprovals,
    required this.onLogout,
    this.onOpenMenu,
    this.searchHint = 'Search shops...',
  });

  final String title;
  final String subtitle;
  final String email;
  final int pendingCount;
  final ValueChanged<String> onSearch;
  final VoidCallback onApprovals;
  final VoidCallback onLogout;
  final VoidCallback? onOpenMenu;
  final String searchHint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
      decoration: const BoxDecoration(
        color: AdminVisuals.surface,
        border: Border(bottom: BorderSide(color: AdminVisuals.border)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 740;
          final titleBlock = Row(
            children: [
              if (onOpenMenu != null)
                IconButton(
                  tooltip: 'Open menu',
                  onPressed: onOpenMenu,
                  icon: const Icon(Icons.menu_rounded),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.headlineLarge?.copyWith(
                        fontSize: 29,
                        letterSpacing: -.9,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(color: AdminVisuals.muted),
                    ),
                  ],
                ),
              ),
            ],
          );

          final profile = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PopupMenuButton<String>(
                tooltip: 'Pending approvals',
                onSelected: (_) => onApprovals(),
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'approvals',
                    child: Text('$pendingCount pending approvals · View'),
                  ),
                ],
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Icon(Icons.notifications_none_rounded, size: 25),
                    if (pendingCount > 0)
                      Positioned(
                        top: -2,
                        right: -3,
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AdminVisuals.lime,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              PopupMenuButton<String>(
                tooltip: 'Admin profile',
                onSelected: (value) {
                  if (value == 'logout') onLogout();
                },
                itemBuilder: (_) => [
                  if (email.isNotEmpty)
                    PopupMenuItem(
                      enabled: false,
                      child: Text(email, overflow: TextOverflow.ellipsis),
                    ),
                  const PopupMenuItem(
                    value: 'logout',
                    child: Row(
                      children: [
                        Icon(Icons.logout, size: 19),
                        SizedBox(width: 10),
                        Text('Logout'),
                      ],
                    ),
                  ),
                ],
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircleAvatar(
                      radius: 22,
                      backgroundColor: Color(0xFFD8F7B5),
                      child: Text(
                        'AD',
                        style: TextStyle(
                          color: AdminVisuals.sidebarDark,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (wide) ...[
                      const SizedBox(width: 10),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Admin', style: TextStyle(fontWeight: FontWeight.w700)),
                          Text('Administrator', style: TextStyle(fontSize: 12)),
                        ],
                      ),
                      const SizedBox(width: 10),
                      const Icon(Icons.keyboard_arrow_down_rounded),
                    ],
                  ],
                ),
              ),
            ],
          );

          final search = TextField(
            onChanged: onSearch,
            decoration: InputDecoration(
              isDense: true,
              hintText: searchHint,
              prefixIcon: const Icon(Icons.search, size: 22),
              filled: true,
              fillColor: AdminVisuals.page,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(color: AdminVisuals.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(color: AdminVisuals.green),
              ),
            ),
          );

          if (wide) {
            return Row(
              children: [
                Expanded(child: titleBlock),
                const SizedBox(width: 20),
                SizedBox(width: constraints.maxWidth * .28, child: search),
                const SizedBox(width: 22),
                profile,
              ],
            );
          }

          return Column(
            children: [
              Row(children: [Expanded(child: titleBlock), profile]),
              const SizedBox(height: 12),
              search,
            ],
          );
        },
      ),
    );
  }
}
