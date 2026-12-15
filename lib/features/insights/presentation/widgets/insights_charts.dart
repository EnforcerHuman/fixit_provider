import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:fixit_provider/common/color_extension.dart';
import 'package:flutter/material.dart';

/// Bars and counts only. No line, no donut: at these volumes a line implies a
/// trend the data cannot carry.
class WeekdayBars extends StatelessWidget {
  /// Monday-first job counts.
  final List<int> counts;

  const WeekdayBars({super.key, required this.counts});

  static const double _maxBarHeight = 118;
  static const List<String> _shortNames = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  @override
  Widget build(BuildContext context) {
    final int busiest = counts.fold(0, (int a, int b) => math.max(a, b));
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        for (int i = 0; i < counts.length; i++)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  SizedBox(
                    height: _maxBarHeight,
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        height: _barHeight(counts[i], busiest),
                        decoration: BoxDecoration(
                          color: _barColor(counts[i], busiest),
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(6),
                            bottom: Radius.circular(2),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _shortNames[i],
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Tcolor.gray,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  double _barHeight(int count, int busiest) {
    if (count == 0 || busiest == 0) {
      return 3;
    }
    return 12 + (count / busiest) * (_maxBarHeight - 12);
  }

  Color _barColor(int count, int busiest) {
    if (count == 0) {
      return const Color(0xFFE7ECF4);
    }
    return count == busiest ? Tcolor.primaryColor1 : const Color(0xFFCFE0F5);
  }
}

/// A single labelled bar, used by the service mix.
class ShareBar extends StatelessWidget {
  final String label;
  final int jobs;
  final int busiest;

  const ShareBar({
    super.key,
    required this.label,
    required this.jobs,
    required this.busiest,
  });

  @override
  Widget build(BuildContext context) {
    final double fraction = busiest == 0 ? 0 : jobs / busiest;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Tcolor.black,
                  ),
                ),
              ),
              Text(
                '$jobs',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Tcolor.black,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              return Stack(
                children: <Widget>[
                  Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE7ECF4),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  Container(
                    height: 8,
                    width: constraints.maxWidth * fraction,
                    decoration: BoxDecoration(
                      color: Tcolor.primaryColor1,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// A dashed rounded border, used by the unlock card so it reads as something
/// waiting to be filled rather than a broken card.
class DashedRoundedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;
  final double dash;
  final double gap;

  const DashedRoundedBorderPainter({
    required this.color,
    this.radius = 18,
    this.dash = 5,
    this.gap = 4,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    final Path path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0.7, 0.7, size.width - 1.4, size.height - 1.4),
          Radius.circular(radius),
        ),
      );

    for (final PathMetric metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final double next = math.min(distance + dash, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance = next + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant DashedRoundedBorderPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.radius != radius ||
      oldDelegate.dash != dash ||
      oldDelegate.gap != gap;
}
