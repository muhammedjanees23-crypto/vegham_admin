import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/layouts/widgets/admin_visuals.dart';
import '../models/dashboard_data.dart';
import 'dashboard_panel.dart';

class CategoryChart extends StatelessWidget {
  const CategoryChart({super.key, required this.categories, required this.total});
  final List<ShopCategoryCount> categories;
  final int total;

  @override
  Widget build(BuildContext context) {
    final chart = SizedBox(
      width: 148,
      height: 148,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(child: CustomPaint(painter: _DonutPainter(categories))),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('$total', style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
              const Text('Shops', style: TextStyle(fontSize: 13)),
            ],
          ),
        ],
      ),
    );
    final legend = Column(
      mainAxisSize: MainAxisSize.min,
      children: categories.map((category) {
        final percent = total == 0 ? 0 : (category.count / total * 100).round();
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: category.color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(category.name, style: const TextStyle(fontSize: 12)),
              ),
              const SizedBox(width: 4),
              Text('${category.count}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
              const SizedBox(width: 5),
              Text('($percent%)', style: const TextStyle(fontSize: 12, color: AdminVisuals.muted)),
            ],
          ),
        );
      }).toList(),
    );
    return DashboardPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Shop Categories', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) => constraints.maxWidth >= 380
                ? Row(children: [chart, const SizedBox(width: 18), Expanded(child: legend)])
                : Column(children: [chart, const SizedBox(height: 18), legend]),
          ),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter(this.categories);
  final List<ShopCategoryCount> categories;

  @override
  void paint(Canvas canvas, Size size) {
    final total = categories.fold<int>(0, (sum, item) => sum + item.count);
    final stroke = size.shortestSide * .21;
    final radius = (size.shortestSide - stroke) / 2;
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: radius);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    if (total == 0) {
      canvas.drawCircle(rect.center, radius, paint..color = AdminVisuals.border);
      return;
    }
    var start = -math.pi / 2;
    for (final item in categories) {
      final sweep = 2 * math.pi * item.count / total;
      canvas.drawArc(rect, start, sweep, false, paint..color = item.color);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.categories != categories;
}
