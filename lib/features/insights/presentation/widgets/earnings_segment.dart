import 'package:fixit_provider/common/color_extension.dart';
import 'package:flutter/material.dart';

/// The two-item segment that puts Insights beside Earnings.
///
/// Two items, not a fifth tab: the bar at phone width is already full, and the
/// cost of squeezing it lands on Messages.
class EarningsSegment extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  const EarningsSegment({
    super.key,
    required this.selectedIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFE9EEF7),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: <Widget>[
          _buildItem(0, 'Earnings'),
          _buildItem(1, 'Insights'),
        ],
      ),
    );
  }

  Widget _buildItem(int index, String label) {
    final bool selected = selectedIndex == index;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (!selected) {
            onChanged(index);
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
            boxShadow: selected
                ? const <BoxShadow>[
                    BoxShadow(
                      color: Color(0x1A0B2A4A),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: selected ? Tcolor.primaryColor1 : Tcolor.gray,
            ),
          ),
        ),
      ),
    );
  }
}
