import 'package:fixit_provider/common/color_extension.dart';
import 'package:flutter/material.dart';

/// The Monthly / Daily switch on the Earnings side.
///
/// It used to be the screen's app bar. Now that Earnings carries the
/// Earnings/Insights segment, it is a compact switch underneath that segment
/// rather than a second bar: same two views, same behaviour, less chrome.
class UpperNavBar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemTapped;

  const UpperNavBar({
    super.key,
    required this.selectedIndex,
    required this.onItemTapped,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
      child: Row(
        children: <Widget>[
          _buildItem('Monthly', 0),
          const SizedBox(width: 8),
          _buildItem('Daily', 1),
        ],
      ),
    );
  }

  Widget _buildItem(String title, int index) {
    final bool selected = selectedIndex == index;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onItemTapped(index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? Tcolor.primaryColor1 : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? Tcolor.primaryColor1 : const Color(0xFFD7DFEA),
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : Tcolor.gray,
          ),
        ),
      ),
    );
  }
}
