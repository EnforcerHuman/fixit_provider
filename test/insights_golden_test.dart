// Renders the Insights screens with real Flutter layout at phone width, so the
// screenshots show what the app draws rather than what a mockup draws.
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fixit_provider/features/booking/data/data_source/booking_remote_data_source.dart';
import 'package:fixit_provider/features/booking/data/model/booking_model.dart';
import 'package:fixit_provider/features/earnings/data/earnings_booking_data_source.dart';
import 'package:fixit_provider/features/earnings/domain/usecases/montly_income.dart';
import 'package:fixit_provider/features/earnings/presentation/bloc/montly_income_bloc/monthly_income_bloc.dart';
import 'package:fixit_provider/features/earnings/presentation/screens/main_earning_screen.dart';
import 'package:fixit_provider/features/insights/presentation/widgets/earnings_shell.dart';
import 'package:fixit_provider/features/insights/presentation/widgets/insights_view.dart';
import 'package:fixit_provider/features/profile/domain/usecases/count_of_bookings.dart';
import 'package:fixit_provider/features/profile/presentation/bloc/booking_summary_bloc/booking_summary_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/insights_samples.dart';

/// The real Monthly and Daily earnings screens behind the segment need the
/// data they stream; these stand in for it so the segment can be rendered
/// without a network.
class _FakeEarningsSource implements EarningsBookingDataSource {
  @override
  FirebaseFirestore get firebaseFirestore =>
      throw UnimplementedError('no Firestore in a render test');

  @override
  Stream<List<BookingModel>> getBookings(String providerId) =>
      Stream<List<BookingModel>>.value(fullBookings());

  @override
  Stream<List<BookingModel>> getMonthlyBookings(
      String providerId, int month, int year) async* {
    final List<BookingModel> all = fullBookings();
    if (month == 12) {
      yield all.sublist(0, 5);
    } else if (month == 11) {
      yield all.sublist(5);
    } else {
      yield const <BookingModel>[];
    }
  }

  @override
  Stream<List<BookingModel>> getYearlyBookings(String providerId, int year) =>
      Stream<List<BookingModel>>.value(fullBookings());

  @override
  Stream<List<BookingModel>> getAllBookings(String providerId) =>
      Stream<List<BookingModel>>.value(fullBookings());

  @override
  Stream<List<BookingModel>> getDailyBookings(String providerId) =>
      Stream<List<BookingModel>>.value(fullBookings());
}

class _FakeBookingRemote implements BookingRemotedataSource {
  @override
  Stream<List<BookingModel>> getBookings(String providerId) =>
      Stream<List<BookingModel>>.value(fullBookings());

  @override
  Future<void> updateBookingStatus(String id, String status, String date) async {}

  @override
  Future<void> updatePaymentRequest(String id, String amount) async {}
}

String _materialFontsDir() {
  final List<String> candidates = <String>[];
  final String? root = Platform.environment['FLUTTER_ROOT'];
  if (root != null && root.isNotEmpty) {
    candidates.add('$root/bin/cache/artifacts/material_fonts');
  }
  Directory dir = File(Platform.resolvedExecutable).parent;
  for (int i = 0; i < 6; i++) {
    candidates.add('${dir.path}/bin/cache/artifacts/material_fonts');
    dir = dir.parent;
  }
  for (final String candidate in candidates) {
    if (Directory(candidate).existsSync()) {
      return candidate;
    }
  }
  throw StateError('Could not find the Flutter material fonts. Tried $candidates');
}

Future<void> _loadFont(String family, List<String> paths) async {
  final FontLoader loader = FontLoader(family);
  for (final String path in paths) {
    final Uint8List bytes = await File(path).readAsBytes();
    loader.addFont(Future<ByteData>.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

ThemeData _theme() {
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Roboto',
    colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
  );
}

Future<void> _capture(
  WidgetTester tester,
  Widget home, {
  required Size size,
  required String file,
}) async {
  // Tests draw shadows as hard black outlines by default, which would make the
  // screenshots lie about the app's cards.
  debugDisableShadows = false;
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: _theme(),
      home: home,
    ),
  );
  // The existing Earnings views animate in, so let every frame run before the
  // capture; two fixed pumps leave them part-way through their fade.
  await tester.pump();
  await tester.pumpAndSettle(const Duration(milliseconds: 100));
  await expectLater(find.byType(MaterialApp), matchesGoldenFile(file));
  debugDisableShadows = true;
}

Widget _insights(List<BookingModel> bookings) {
  return EarningsShell(
    selectedIndex: 1,
    onChanged: (int _) {},
    child: InsightsView(completedBookings: bookings),
  );
}

void main() {
  setUpAll(() async {
    final String dir = _materialFontsDir();
    await _loadFont('Roboto', <String>[
      '$dir/Roboto-Regular.ttf',
      '$dir/Roboto-Medium.ttf',
      '$dir/Roboto-Bold.ttf',
      '$dir/Roboto-Black.ttf',
    ]);
    await _loadFont('MaterialIcons', <String>['$dir/MaterialIcons-Regular.otf']);
  });

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{'userId': 'provider-1'});
  });

  testWidgets('insights, a pro with history', (WidgetTester tester) async {
    await _capture(
      tester,
      _insights(fullBookings()),
      size: const Size(390, 1140),
      file: 'goldens/insights_full.png',
    );
  });

  testWidgets('insights, one amount missing', (WidgetTester tester) async {
    await _capture(
      tester,
      _insights(fullBookingsWithMissingAmount()),
      size: const Size(390, 1140),
      file: 'goldens/insights_amount_missing.png',
    );
  });

  testWidgets('insights, a pro with three jobs', (WidgetTester tester) async {
    await _capture(
      tester,
      _insights(earlyBookings()),
      size: const Size(390, 844),
      file: 'goldens/insights_early.png',
    );
  });

  testWidgets('insights, no jobs at all', (WidgetTester tester) async {
    await _capture(
      tester,
      _insights(const <BookingModel>[]),
      size: const Size(390, 844),
      file: 'goldens/insights_empty.png',
    );
  });

  testWidgets('earnings carrying the segment', (WidgetTester tester) async {
    await _capture(
      tester,
      MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<MonthlyIncomeBloc>(
            create: (BuildContext context) => MonthlyIncomeBloc(
                GetMonthlyOverviewUseCase(_FakeEarningsSource())),
          ),
          BlocProvider<BookingSummaryBloc>(
            create: (BuildContext context) =>
                BookingSummaryBloc(CountOfBookings(_FakeBookingRemote())),
          ),
        ],
        child: const MainEarningScreen(),
      ),
      size: const Size(390, 844),
      file: 'goldens/earnings_with_segment.png',
    );
  });
}
