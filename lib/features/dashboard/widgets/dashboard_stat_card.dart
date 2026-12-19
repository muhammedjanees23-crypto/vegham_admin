import 'package:flutter/material.dart';

import '../../../app/layouts/widgets/admin_visuals.dart';

class DashboardStatCard extends StatelessWidget {
  const DashboardStatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.watermark,
    required this.background,
    required this.foreground,
  });

  final String label;
  final String value;
  final IconData icon;
  final IconData watermark;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 180;
        return ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: ColoredBox(
            color: background,
            child: SizedBox(
              height: compact ? 144 : 166,
              child: Stack(
                children: [
                  if (!compact)
                    Positioned(
                      bottom: 17,
                      right: 14,
                      child: Icon(
                        watermark,
                        size: 65,
                        color: foreground.withValues(alpha: .13),
                      ),
                    ),
                  Padding(
                    padding: EdgeInsets.all(compact ? 11 : 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(icon, color: foreground, size: compact ? 26 : 34),
                        const SizedBox(height: 8),
                        Text(
                          label,
                          maxLines: compact ? 3 : 2,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodyMedium?.copyWith(
                            color: AdminVisuals.ink,
                            fontSize: compact ? 12 : 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            value,
                            style: text.headlineLarge?.copyWith(
                              fontSize: compact ? 25 : 31,
                              height: 1.05,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -.7,
                            ),
                          ),
                        ),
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
