import 'package:fixit_provider/common/color_extension.dart';
import 'package:fixit_provider/features/booking/data/model/booking_model.dart';
import 'package:fixit_provider/features/booking/presentation/bloc/completed_bookings_bloc/completed_bookings_bloc.dart';
import 'package:fixit_provider/features/insights/presentation/widgets/insights_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Insights reads the completed bookings the app already streams. It starts
/// that one existing stream only if nothing else in the app has, so opening
/// Earnings adds no listener and no read of its own.
class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final CompletedBookingsBloc bloc = context.read<CompletedBookingsBloc>();
      if (bloc.state is CompletedBookingsInitial) {
        bloc.add(GetCompletedBooking());
      }
    });
  }

  void _retry() {
    context.read<CompletedBookingsBloc>().add(GetCompletedBooking());
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CompletedBookingsBloc, CompletedBookingsState>(
      builder: (BuildContext context, CompletedBookingsState state) {
        if (state is CompletedBookinsLoaded) {
          return InsightsView(completedBookings: state.completedBookings);
        }
        if (state is CompletedBookingsFailed) {
          if (state.message == 'NO BOOKINGS') {
            return const InsightsView(
              completedBookings: <BookingModel>[],
            );
          }
          return _ErrorState(onRetry: _retry);
        }
        return const Center(child: CircularProgressIndicator());
      },
    );
  }
}

class _ErrorState extends StatelessWidget {
  final VoidCallback onRetry;

  const _ErrorState({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.cloud_off, size: 40, color: Tcolor.gray),
            const SizedBox(height: 12),
            Text(
              'Your jobs did not load.',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Tcolor.black,
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: onRetry,
              child: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}
