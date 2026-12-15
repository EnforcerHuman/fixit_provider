import 'package:fixit_provider/features/booking/data/model/booking_model.dart';
import 'package:fixit_provider/features/earnings/presentation/widgets/monthly_booking_card.dart';
import 'package:fixit_provider/features/insights/presentation/widgets/insights_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/insights_samples.dart';

Widget wrap(List<BookingModel> bookings) {
  return MaterialApp(
    home: Scaffold(
      body: InsightsView(completedBookings: bookings),
    ),
  );
}

/// Tall enough that every card is laid out: a ListView only builds what is
/// visible.
Future<void> pumpTall(WidgetTester tester, List<BookingModel> bookings) async {
  tester.view.physicalSize = const Size(390, 1400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(wrap(bookings));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the populated screen shows the figures the bookings support',
      (WidgetTester tester) async {
    await pumpTall(tester, fullBookings());

    expect(find.text('6 jobs'), findsOneWidget);
    expect(find.text('₹7,050'), findsOneWidget);
    expect(find.text('WHAT YOU GET BOOKED FOR'), findsOneWidget);
    expect(find.text('DAYS YOU WORK'), findsOneWidget);
    expect(find.text('CUSTOMERS'), findsOneWidget);
    expect(find.textContaining('Your average is ₹1,175 a job'), findsOneWidget);
  });

  testWidgets('a job with no amount is stated, never silently dropped',
      (WidgetTester tester) async {
    await pumpTall(tester, fullBookingsWithMissingAmount());

    expect(find.text('5 of 6 jobs have an amount'), findsOneWidget);
  });

  testWidgets('three jobs get the early state, not a grid of zeros',
      (WidgetTester tester) async {
    await pumpTall(tester, earlyBookings());

    expect(find.text('3 jobs · ₹1,600'), findsOneWidget);
    expect(find.text('YOUR THREE JOBS'), findsOneWidget);
    expect(find.text('Days and customers unlock at 5 jobs'), findsOneWidget);
    expect(find.text('See your jobs'), findsOneWidget);
    expect(find.text('DAYS YOU WORK'), findsNothing);
  });

  testWidgets('no bookings at all names the first step and nothing else',
      (WidgetTester tester) async {
    await pumpTall(tester, const <BookingModel>[]);

    expect(find.text('NO JOBS YET'), findsOneWidget);
    expect(find.text('CUSTOMERS'), findsNothing);
  });

  testWidgets('the earnings side prints rupees the same way insights does',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: MonthlyBookingCard(
            monthYear: 'December 2024',
            totalBookings: 5,
            totalEarnings: 5850,
          ),
        ),
      ),
    );

    expect(find.text('₹5,850'), findsOneWidget);
    expect(find.text('₹5850.00'), findsNothing);
  });
}
