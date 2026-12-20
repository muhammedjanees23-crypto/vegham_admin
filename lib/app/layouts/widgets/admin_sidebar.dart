import 'package:flutter/material.dart';
import 'package:vegham_admin/core/theme/app_colors.dart';

import 'admin_visuals.dart';

enum AdminDestination { dashboard, shops, products, approvals, settings }

class AdminSidebar extends StatelessWidget {
  const AdminSidebar({
    super.key,
    required this.width,
    required this.collapsed,
    required this.selected,
    required this.pendingCount,
    required this.onSelect,
    required this.onLogout,
  });

  final double width;
  final bool collapsed;
  final AdminDestination selected;
  final int pendingCount;
  final ValueChanged<AdminDestination> onSelect;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AdminVisuals.sidebarDark, Color(0xFF075A3D)],
            begin: Alignment.topCenter,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            if (!collapsed)
              const Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 185,
                child: IgnorePointer(
                  child: CustomPaint(painter: BottomWaves(sidebar: true)),
                ),
              ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 22,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Brand(collapsed: collapsed),
                    const SizedBox(height: 35),
                    Expanded(
                      child: ListView(
                        padding: EdgeInsets.zero,
                        children: [
                          _item(
                            context,
                            AdminDestination.dashboard,
                            Icons.home_outlined,
                            'Dashboard',
                          ),
                          _item(
                            context,
                            AdminDestination.shops,
                            Icons.storefront_outlined,
                            'Shops',
                          ),
                          _item(
                            context,
                            AdminDestination.products,
                            Icons.inventory_2_outlined,
                            'Products',
                          ),
                          _item(
                            context,
                            AdminDestination.approvals,
                            Icons.assignment_turned_in_outlined,
                            'Approvals',
                            badge: pendingCount,
                          ),
                          _item(
                            context,
                            AdminDestination.settings,
                            Icons.settings_outlined,
                            'Settings',
                          ),
                        ],
                      ),
                    ),
                    // _tile(
                    //   context,
                    //   icon: Icons.logout_rounded,
                    //   label: 'Logout',
                    //   active: true,
                    //   islogOut: true,
                    //   onTap: onLogout,
                    // ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _item(
    BuildContext context,
    AdminDestination destination,
    IconData icon,
    String label, {
    int? badge,
  }) => _tile(
    context,
    icon: icon,
    label: label,
    active: selected == destination,
    badge: badge,
    onTap: () => onSelect(destination),
  );

  Widget _tile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required bool active,
    required VoidCallback onTap,
    int? badge,
    bool? islogOut,
  }) {
    final foreground = active ? AdminVisuals.sidebarDark : Colors.white;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Tooltip(
        message: collapsed ? label : '',
        child: Material(
          color: islogOut == null
              ? active
                    ? AdminVisuals.lime
                    : Colors.transparent
              : AppColors.surface.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: SizedBox(
              height: 54,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: collapsed ? 0 : 16),
                child: Row(
                  mainAxisAlignment: collapsed
                      ? MainAxisAlignment.center
                      : MainAxisAlignment.start,
                  children: [
                    Icon(icon, color: foreground, size: 25),
                    if (!collapsed) ...[
                      const SizedBox(width: 15),
                      Expanded(
                        child: Text(
                          label,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                color: foreground,
                                fontWeight: active
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                        ),
                      ),
                      if (badge != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: active ? Colors.white : AdminVisuals.lime,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '$badge',
                            style: const TextStyle(
                              color: AdminVisuals.sidebarDark,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand({required this.collapsed});
  final bool collapsed;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: collapsed
          ? MainAxisAlignment.center
          : MainAxisAlignment.start,
      children: [
        const SizedBox(
          width: 54,
          height: 56,
          child: CustomPaint(painter: _DeliveryMark()),
        ),
        if (!collapsed) ...[
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'VEGHAM\nDELIVERY',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 22,
                height: 1.03,
                letterSpacing: .35,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _DeliveryMark extends CustomPainter {
  const _DeliveryMark();
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 54;
    canvas.save();
    canvas.scale(scale);
    final paint = Paint()
      ..color = AdminVisuals.lime
      ..strokeCap = StrokeCap.round;
    final body = Path()
      ..moveTo(17, 17)
      ..lineTo(48, 17)
      ..quadraticBezierTo(51, 17, 50, 23)
      ..lineTo(44, 47)
      ..quadraticBezierTo(43, 51, 38, 51)
      ..lineTo(14, 51)
      ..quadraticBezierTo(9, 51, 11, 45)
      ..lineTo(17, 17)
      ..close();
    canvas.drawPath(body, paint);
    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6;
    canvas.drawArc(const Rect.fromLTWH(25, 3, 16, 23), 3.4, 2.7, false, paint);
    canvas.drawLine(const Offset(3, 28), const Offset(12, 28), paint);
    canvas.drawLine(const Offset(0, 35), const Offset(10, 35), paint);
    canvas.drawLine(const Offset(6, 42), const Offset(11, 42), paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DeliveryMark oldDelegate) => false;
}
