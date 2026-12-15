import 'dart:math' as math;

import 'package:fixit_provider/common/utils/money.dart';
import 'package:fixit_provider/features/booking/data/model/booking_model.dart';

export 'package:fixit_provider/common/utils/money.dart' show rupees;

/// The ranges the Insights screen offers.
///
/// `This month` is deliberately absent: every booking in the project today is
/// from 2024, so the range would be empty for every pro. It goes in when there
/// is a month worth counting.
enum InsightsRange { allTime, last3Months }

extension InsightsRangeCopy on InsightsRange {
  String get label => switch (this) {
        InsightsRange.allTime => 'All time',
        InsightsRange.last3Months => 'Last 3 months',
      };

  String get caption => switch (this) {
        InsightsRange.allTime => 'all time',
        InsightsRange.last3Months => 'in the last 3 months',
      };
}

/// One row of the service mix.
class ServiceShare {
  final String name;
  final int jobs;

  const ServiceShare(this.name, this.jobs);
}

const List<String> _numberWords = <String>[
  'zero',
  'one',
  'two',
  'three',
  'four',
  'five',
  'six',
  'seven',
  'eight',
  'nine',
  'ten',
];

/// A small count as a word, so a sentence reads like a sentence.
String countWord(int value, {bool capital = true}) {
  final String word =
      (value >= 0 && value < _numberWords.length) ? _numberWords[value] : '$value';
  if (word.isEmpty || !capital) {
    return word;
  }
  return word[0].toUpperCase() + word.substring(1);
}

/// The booking date, which is stored as a string in more than one shape.
DateTime? parseBookingDate(String raw) {
  final String trimmed = raw.trim();
  if (trimmed.isEmpty) {
    return null;
  }
  return DateTime.tryParse(trimmed);
}

/// The amount on a booking, or null when it was never written.
///
/// `totalPayment` is an empty string on most of the live bookings, and an
/// empty string is not zero rupees: a job with no amount is left out of every
/// total rather than counted as free.
double? parseAmount(String raw) {
  final String cleaned = raw.trim().replaceAll(',', '');
  if (cleaned.isEmpty) {
    return null;
  }
  final double? value = double.tryParse(cleaned);
  if (value == null || value.isNaN || value.isInfinite || value < 0) {
    return null;
  }
  return value;
}

/// Everything the Insights screens show, folded out of the bookings the app
/// already streams. Every field is a count or a sum over the list handed in,
/// so the module costs no extra Firestore reads.
class InsightsMetrics {
  /// The completed jobs inside the selected range, in the order they arrived.
  final List<BookingModel> jobs;

  final InsightsRange range;

  /// Distinct customers by `userId`. Empty ids are not people.
  final int customers;

  /// Customers with two or more jobs.
  final int regulars;

  /// Jobs that carry a customer id.
  final int jobsWithCustomer;

  final int jobsWithAmount;
  final double earned;

  /// Monday-first counts, so index 0 is Monday.
  final List<int> weekdayCounts;

  /// Jobs that carried a date we could read.
  final int weekdayJobs;

  final List<ServiceShare> services;

  const InsightsMetrics._({
    required this.jobs,
    required this.range,
    required this.customers,
    required this.regulars,
    required this.jobsWithCustomer,
    required this.jobsWithAmount,
    required this.earned,
    required this.weekdayCounts,
    required this.weekdayJobs,
    required this.services,
  });

  factory InsightsMetrics.fold(
    List<BookingModel> bookings, {
    InsightsRange range = InsightsRange.allTime,
    DateTime? now,
  }) {
    final DateTime today = now ?? DateTime.now();
    final DateTime cutoff = DateTime(today.year, today.month - 3, today.day);

    final List<BookingModel> inRange = <BookingModel>[];
    for (final BookingModel booking in bookings) {
      if (booking.status != 'Completed') {
        continue;
      }
      if (range == InsightsRange.last3Months) {
        final DateTime? date = parseBookingDate(booking.bookingDateTime);
        // A booking we cannot date cannot be placed in a window.
        if (date == null || date.isBefore(cutoff)) {
          continue;
        }
      }
      inRange.add(booking);
    }

    double earned = 0;
    int jobsWithAmount = 0;
    final List<int> weekdayCounts = List<int>.filled(7, 0);
    int weekdayJobs = 0;
    final Map<String, int> serviceCounts = <String, int>{};
    final Map<String, int> customerCounts = <String, int>{};
    int jobsWithCustomer = 0;

    for (final BookingModel booking in inRange) {
      final double? amount = parseAmount(booking.totalPayment);
      if (amount != null) {
        earned += amount;
        jobsWithAmount++;
      }

      final DateTime? date = parseBookingDate(booking.bookingDateTime);
      if (date != null) {
        weekdayCounts[date.weekday - 1]++;
        weekdayJobs++;
      }

      final String service = booking.serviceName.trim();
      final String serviceName = service.isEmpty ? 'Other' : service;
      serviceCounts[serviceName] = (serviceCounts[serviceName] ?? 0) + 1;

      final String customer = booking.userId.trim();
      if (customer.isNotEmpty) {
        jobsWithCustomer++;
        customerCounts[customer] = (customerCounts[customer] ?? 0) + 1;
      }
    }

    final List<ServiceShare> services = serviceCounts.entries
        .map((MapEntry<String, int> entry) =>
            ServiceShare(entry.key, entry.value))
        .toList()
      ..sort((ServiceShare a, ServiceShare b) {
        final int byJobs = b.jobs.compareTo(a.jobs);
        return byJobs != 0 ? byJobs : a.name.compareTo(b.name);
      });

    return InsightsMetrics._(
      jobs: inRange,
      range: range,
      customers: customerCounts.length,
      regulars: customerCounts.values.where((int count) => count >= 2).length,
      jobsWithCustomer: jobsWithCustomer,
      jobsWithAmount: jobsWithAmount,
      earned: earned,
      weekdayCounts: weekdayCounts,
      weekdayJobs: weekdayJobs,
      services: services,
    );
  }

  static const List<String> weekdayNames = <String>[
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const int unlockAt = 5;

  int get completedJobs => jobs.length;

  /// Jobs left out of every total because no amount was written.
  int get jobsWithoutAmount => completedJobs - jobsWithAmount;

  double? get averagePerJob =>
      jobsWithAmount == 0 ? null : earned / jobsWithAmount;

  bool get isEarly => completedJobs < unlockAt;

  String get completedLabel =>
      '$completedJobs ${completedJobs == 1 ? 'job' : 'jobs'}';

  String get earnedLabel => jobsWithAmount == 0 ? '—' : rupees(earned);

  /// Where a total leaves jobs out, say so in words a pro can act on.
  /// Never names the field: which field a number came from is our business.
  String? get amountCoverageLine {
    if (completedJobs == 0 || jobsWithAmount == completedJobs) {
      return null;
    }
    if (jobsWithAmount == 0) {
      return completedJobs == 1
          ? 'Your completed job has no amount yet.'
          : 'None of your $completedJobs completed jobs has an amount yet.';
    }
    return '$jobsWithAmount of $completedJobs jobs have an amount';
  }

  String? get averageActionLine {
    final double? average = averagePerJob;
    if (average == null) {
      return null;
    }
    final int perMonth = (average * 4).round();
    return 'Your average is ${rupees(average)} a job. '
        'One more job a week is about ${rupees(perMonth)} a month.';
  }

  int get busiestWeekdayCount =>
      weekdayCounts.fold(0, (int a, int b) => math.max(a, b));

  /// Monday-first indexes of the weekdays with the most jobs.
  List<int> get busiestWeekdays {
    final int best = busiestWeekdayCount;
    if (best == 0) {
      return const <int>[];
    }
    return <int>[
      for (int i = 0; i < weekdayCounts.length; i++)
        if (weekdayCounts[i] == best) i,
    ];
  }

  /// Weekdays that carry at least one job.
  List<int> get workedWeekdays {
    return <int>[
      for (int i = 0; i < weekdayCounts.length; i++)
        if (weekdayCounts[i] > 0) i,
    ];
  }

  String? get weekdayActionLine {
    final List<int> best = busiestWeekdays;
    if (best.length == 1) {
      final String day = weekdayNames[best.first];
      return '$day is your best day. Take the $day requests first.';
    }
    if (best.length == 2) {
      final String first = weekdayNames[best[0]];
      final String second = weekdayNames[best[1]];
      return '$first and $second are your best days. '
          'Take those requests first.';
    }
    // Three or more days tie: there is no single day to point at, and a line
    // invented to fill the space is worse than no line.
    return null;
  }

  /// When every job landed on one day, say it instead of drawing six empty
  /// columns.
  String? get weekdaySummary {
    final List<int> worked = workedWeekdays;
    if (worked.length != 1) {
      return null;
    }
    final String day = weekdayNames[worked.first];
    return completedJobs == 1
        ? 'Your only completed job was on a $day.'
        : 'All $completedJobs jobs so far landed on a $day.';
  }

  String get weekdayCaption => 'Jobs per weekday, ${range.caption}';

  /// How many jobs the weekday chart could not place.
  String? get undatedLine {
    final int missing = completedJobs - weekdayJobs;
    if (missing <= 0) {
      return null;
    }
    return missing == 1
        ? '1 job had no date and is not in this chart.'
        : '$missing jobs had no date and are not in this chart.';
  }

  String get customersNumber => '$customers';

  String get customersDetail {
    if (customers == 0) {
      return 'No customer is attached to your completed jobs yet';
    }
    final String noun = customers == 1 ? 'customer' : 'customers';
    if (jobsWithCustomer == completedJobs) {
      if (completedJobs == 1) {
        return '$noun, on your only job';
      }
      return '$noun, and all $completedJobs jobs came from them';
    }
    return '$noun across $completedJobs jobs';
  }

  String? get customersActionLine {
    if (customers == 0 || regulars == 0) {
      return null;
    }
    final String noun = regulars == 1 ? 'regular' : 'regulars';
    final String verb = regulars == 1 ? 'is' : 'are';
    if (regulars == customers && jobsWithCustomer == completedJobs) {
      return '${countWord(regulars)} $noun $verb your whole book. '
          'Message them when a month goes quiet.';
    }
    return '${countWord(regulars)} of your $customers customers came back for '
        'more. Message them when a month goes quiet.';
  }

  /// One sentence derived from the rows underneath it, never written alongside
  /// them.
  String get earlySubtitle {
    if (completedJobs == 0) {
      return '';
    }
    final List<String> order = <String>[];
    final Map<String, int> counts = <String, int>{};
    final Map<String, String> serviceByKey = <String, String>{};
    final Map<String, String> placeByKey = <String, String>{};

    for (final BookingModel booking in jobs) {
      final String service = booking.serviceName.trim();
      final String place = booking.serviceLocation.trim();
      final String key = '$service\u0000$place';
      if (!counts.containsKey(key)) {
        order.add(key);
        serviceByKey[key] = service.isEmpty ? 'service' : service;
        placeByKey[key] = place;
      }
      counts[key] = (counts[key] ?? 0) + 1;
    }

    final List<String> parts = <String>[];
    for (final String key in order) {
      final int count = counts[key]!;
      final String service = serviceByKey[key]!;
      final String place = placeByKey[key]!;
      final String subject = count == 1
          ? '${countWord(count, capital: false)} $service job'
          : '${countWord(count)} $service visits';
      parts.add(place.isEmpty ? subject : '$subject in $place');
    }

    final String joined = _joinSentenceParts(parts);
    if (joined.isEmpty) {
      return '';
    }
    return '${joined[0].toUpperCase()}${joined.substring(1)}.';
  }

  String get earlyJobsTitle =>
      'YOUR ${countWord(completedJobs).toUpperCase()} '
      '${completedJobs == 1 ? 'JOB' : 'JOBS'}';

  int get jobsToUnlock => math.max(0, unlockAt - completedJobs);

  String get unlockTitle => 'Days and customers unlock at $unlockAt jobs';

  String get unlockBody {
    final int left = jobsToUnlock;
    final String jobs = left == 1 ? 'job' : 'jobs';
    return '${countWord(left)} more completed $jobs and you will see which '
        'days you work and who comes back.';
  }

  static String _joinSentenceParts(List<String> parts) {
    if (parts.isEmpty) {
      return '';
    }
    if (parts.length == 1) {
      return parts.first;
    }
    if (parts.length == 2) {
      return '${parts[0]} and ${parts[1]}';
    }
    final List<String> head = parts.sublist(0, parts.length - 1);
    return '${head.join(', ')} and ${parts.last}';
  }
}
