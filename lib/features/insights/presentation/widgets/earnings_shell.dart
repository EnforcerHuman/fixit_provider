import 'package:fixit_provider/common/color_extension.dart';
import 'package:fixit_provider/features/insights/presentation/widgets/earnings_segment.dart';
import 'package:flutter/material.dart';

/// The Earnings screen's frame: a title, the Earnings/Insights segment, and
/// whichever side is selected. Shared by the screen and by the render tests,
/// so the screenshot is the real composition.
class EarningsShell extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final Widget child;

  const EarningsShell({
    super.key,
    required this.selectedIndex,
    required this.onChanged,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tcolor.lightGray,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
              child: Text(
                selectedIndex == 1 ? 'Insights' : 'Earnings',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                  color: Tcolor.black,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: EarningsSegment(
                selectedIndex: selectedIndex,
                onChanged: onChanged,
              ),
            ),
            const SizedBox(height: 12),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}
