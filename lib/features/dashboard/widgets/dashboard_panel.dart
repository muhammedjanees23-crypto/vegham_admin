import 'package:flutter/material.dart';

import '../../../app/layouts/widgets/admin_visuals.dart';

class DashboardPanel extends StatelessWidget {
  const DashboardPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
        clipBehavior: Clip.antiAlias,
        padding: padding,
        decoration: BoxDecoration(
          color: AdminVisuals.surface,
          border: Border.all(color: AdminVisuals.border),
          borderRadius: BorderRadius.circular(15),
        ),
        child: child,
      );
}
