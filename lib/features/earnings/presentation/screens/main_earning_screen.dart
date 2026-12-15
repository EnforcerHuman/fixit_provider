import 'package:fixit_provider/features/booking/presentation/bloc/top_nav_bar_bloc/top_nav_bar_bloc.dart';
import 'package:fixit_provider/features/earnings/presentation/screens/earings_main_screen.dart';
import 'package:fixit_provider/features/earnings/presentation/screens/earning_history_screen.dart';
import 'package:fixit_provider/features/earnings/presentation/widgets/upper_nav_bar.dart';
import 'package:fixit_provider/features/insights/presentation/screens/insights_screen.dart';
import 'package:fixit_provider/features/insights/presentation/widgets/earnings_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Earnings, with Insights as its second half behind a two-item segment.
///
/// No fifth tab: the bar at phone width is already full, and the cost of
/// squeezing it lands on Messages. Earnings and Insights answer the same
/// question in the same visit, so they share one door.
class MainEarningScreen extends StatefulWidget {
  const MainEarningScreen({super.key});

  @override
  State<MainEarningScreen> createState() => _MainEarningScreenState();
}

class _MainEarningScreenState extends State<MainEarningScreen> {
  int _selected = 0;
  bool _insightsOpened = false;

  @override
  Widget build(BuildContext context) {
    if (_selected == 1) {
      _insightsOpened = true;
    }
    return EarningsShell(
      selectedIndex: _selected,
      onChanged: (int index) => setState(() => _selected = index),
      child: IndexedStack(
        index: _selected,
        children: <Widget>[
          const _EarningsTab(),
          // Built on first visit only, so opening Earnings starts no stream.
          if (_insightsOpened) const InsightsScreen() else const SizedBox.shrink(),
        ],
      ),
    );
  }
}

/// The Earnings side, unchanged: the monthly history and the daily view behind
/// their own Monthly/Daily switch.
class _EarningsTab extends StatelessWidget {
  const _EarningsTab();

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = <Widget>[
      EarningHistoryScreen(),
      const EarningsMainScreen(),
    ];
    return BlocProvider<TopNavBarBloc>(
      create: (BuildContext context) => TopNavBarBloc(),
      child: BlocBuilder<TopNavBarBloc, TopNavState>(
        builder: (BuildContext context, TopNavState state) {
          return Column(
            children: <Widget>[
              UpperNavBar(
                selectedIndex: state.selectedIndex,
                onItemTapped: (int index) {
                  context.read<TopNavBarBloc>().add(NavigateToIndex(index));
                },
              ),
              Expanded(child: pages[state.selectedIndex]),
            ],
          );
        },
      ),
    );
  }
}
