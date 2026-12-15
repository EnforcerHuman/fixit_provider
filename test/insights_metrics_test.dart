import 'package:fixit_provider/features/booking/data/model/booking_model.dart';
import 'package:fixit_provider/features/insights/domain/insights_metrics.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/insights_samples.dart';

void main() {
  group('completed and earned', () {
    test('counts jobs and sums the amounts on them', () {
      final InsightsMetrics m = InsightsMetrics.fold(fullBookings());

      expect(m.completedJobs, 6);
      expect(m.jobsWithAmount, 6);
      expect(m.earned, 7050);
      expect(m.averagePerJob, 1175);
      expect(m.completedLabel, '6 jobs');
      expect(m.earnedLabel, '₹7,050');
    });

    test('the action line is arithmetic off the average on screen', () {
      final InsightsMetrics m = InsightsMetrics.fold(fullBookings());

      expect(
        m.averageActionLine,
        'Your average is ₹1,175 a job. One more job a week is about ₹4,700 '
        'a month.',
      );
    });

    test('a booking with no amount is left out of the total, not counted as '
        'zero', () {
      final InsightsMetrics m =
          InsightsMetrics.fold(fullBookingsWithMissingAmount());

      expect(m.completedJobs, 6);
      expect(m.jobsWithAmount, 5);
      expect(m.earned, 5850);
      expect(m.averagePerJob, 1170);
      expect(m.amountCoverageLine, '5 of 6 jobs have an amount');
    });

    test('with no amounts at all it says so and offers no average', () {
      final List<BookingModel> bookings = fullBookings()
          .map((BookingModel b) => buildBooking(id: b.id, totalPayment: ''))
          .toList();

      final InsightsMetrics m = InsightsMetrics.fold(bookings);

      expect(m.earnedLabel, '—');
      expect(m.averageActionLine, isNull);
      expect(m.amountCoverageLine,
          'None of your 6 completed jobs has an amount yet.');
    });

    test('nothing is said when every job has an amount', () {
      expect(InsightsMetrics.fold(fullBookings()).amountCoverageLine, isNull);
    });

    test('only completed jobs count', () {
      final List<BookingModel> bookings = <BookingModel>[
        ...fullBookings(),
        buildBooking(id: 'r1', status: 'Requested'),
        buildBooking(id: 'a1', status: 'Accepted'),
        buildBooking(id: 'c1', status: 'Cancelled'),
      ];

      final InsightsMetrics m = InsightsMetrics.fold(bookings);

      expect(m.completedJobs, 6);
      expect(m.earned, 7050);
    });

    test('a booking dated outside the last three months is out of that range '
        'but in all time', () {
      final List<BookingModel> bookings = <BookingModel>[
        ...fullBookings(),
        buildBooking(id: 'old', bookingDateTime: '2024-08-26T13:59:20.683797'),
      ];

      expect(InsightsMetrics.fold(bookings).completedJobs, 7);
      expect(
        InsightsMetrics.fold(bookings, range: InsightsRange.last3Months)
            .completedJobs,
        6,
      );
    });
  });

  group('service mix', () {
    test('groups by service, busiest first', () {
      final InsightsMetrics m = InsightsMetrics.fold(fullBookings());

      expect(m.services.length, 3);
      expect(m.services[0].name, 'Gardener');
      expect(m.services[0].jobs, 4);
      expect(m.services.map((ServiceShare s) => s.jobs).reduce((int a, int b) => a + b), 6);
    });

    test('an empty service name is not a service called nothing', () {
      final InsightsMetrics m = InsightsMetrics.fold(<BookingModel>[
        buildBooking(id: 'x1', serviceName: ''),
      ]);

      expect(m.services.single.name, 'Other');
    });
  });

  group('days you work', () {
    test('counts jobs per weekday, Monday first', () {
      final InsightsMetrics m = InsightsMetrics.fold(fullBookings());

      expect(m.weekdayCounts, <int>[0, 0, 0, 1, 2, 3, 0]);
      expect(m.weekdayJobs, 6);
      expect(m.weekdaySummary, isNull);
    });

    test('the best day is named from the counts', () {
      final InsightsMetrics m = InsightsMetrics.fold(fullBookings());

      expect(m.busiestWeekdays, <int>[5]);
      expect(m.weekdayActionLine,
          'Saturday is your best day. Take the Saturday requests first.');
      expect(m.weekdayCaption, 'Jobs per weekday, all time');
    });

    test('two days tied for the most are both named', () {
      final InsightsMetrics m = InsightsMetrics.fold(<BookingModel>[
        buildBooking(id: 't1', bookingDateTime: '2026-12-03'),
        buildBooking(id: 't2', bookingDateTime: '2026-12-04'),
      ]);

      expect(m.weekdayActionLine,
          'Thursday and Friday are your best days. Take those requests first.');
    });

    test('three days tied get no action line rather than a made-up one', () {
      final InsightsMetrics m = InsightsMetrics.fold(<BookingModel>[
        buildBooking(id: 't1', bookingDateTime: '2026-12-03'),
        buildBooking(id: 't2', bookingDateTime: '2026-12-04'),
        buildBooking(id: 't3', bookingDateTime: '2026-12-05'),
      ]);

      expect(m.weekdayActionLine, isNull);
    });

    test('one weekday only is said in words, not drawn as empty columns', () {
      final InsightsMetrics m = InsightsMetrics.fold(<BookingModel>[
        buildBooking(id: 'w1', bookingDateTime: '2026-12-05'),
        buildBooking(id: 'w2', bookingDateTime: '2026-12-12'),
      ]);

      expect(m.weekdaySummary, 'All 2 jobs so far landed on a Saturday.');
    });

    test('a date we cannot read is dropped and the card says how many', () {
      final InsightsMetrics m = InsightsMetrics.fold(<BookingModel>[
        ...fullBookings(),
        buildBooking(id: 'bad', bookingDateTime: 'not a date'),
      ]);

      expect(m.completedJobs, 7);
      expect(m.weekdayJobs, 6);
      expect(m.undatedLine, '1 job had no date and is not in this chart.');
    });
  });

  group('customers', () {
    test('counts distinct customers by id, not by name', () {
      final InsightsMetrics m = InsightsMetrics.fold(fullBookings());

      expect(m.customers, 2);
      expect(m.regulars, 2);
      expect(m.customersNumber, '2');
      expect(m.customersDetail, 'customers, and all 6 jobs came from them');
      expect(m.customersActionLine,
          'Two regulars are your whole book. Message them when a month goes '
          'quiet.');
    });

    test('an empty user id is not a customer', () {
      final InsightsMetrics m = InsightsMetrics.fold(<BookingModel>[
        buildBooking(id: 'n1', userId: ''),
        buildBooking(id: 'n2', userId: 'user-1'),
        buildBooking(id: 'n3', userId: 'user-1'),
      ]);

      expect(m.customers, 1);
      expect(m.regulars, 1);
      expect(m.jobsWithCustomer, 2);
      expect(m.customersDetail, 'customer across 3 jobs');
    });

    test('customers who booked once get no message-them line', () {
      final InsightsMetrics m = InsightsMetrics.fold(<BookingModel>[
        buildBooking(id: 'o1', userId: 'user-1'),
        buildBooking(id: 'o2', userId: 'user-2'),
      ]);

      expect(m.customers, 2);
      expect(m.regulars, 0);
      expect(m.customersActionLine, isNull);
    });
  });

  group('early state', () {
    test('three jobs is early, five is not', () {
      expect(InsightsMetrics.fold(earlyBookings()).isEarly, isTrue);
      expect(InsightsMetrics.fold(fullBookings()).isEarly, isFalse);
    });

    test('the subtitle is derived from the rows underneath it', () {
      final InsightsMetrics m = InsightsMetrics.fold(earlyBookings());

      expect(
        m.earlySubtitle,
        'Two Gardener visits in Kakkanad and one Cleaning job in Edappally.',
      );
      expect(m.completedLabel, '3 jobs');
      expect(m.earnedLabel, '₹1,600');
    });

    test('the unlock names how many jobs are left', () {
      final InsightsMetrics m = InsightsMetrics.fold(earlyBookings());

      expect(m.unlockTitle, 'Days and customers unlock at 5 jobs');
      expect(
        m.unlockBody,
        'Two more completed jobs and you will see which days you work and who '
        'comes back.',
      );
      expect(m.earlyJobsTitle, 'YOUR THREE JOBS');
    });

    test('one job left reads as one job', () {
      final List<BookingModel> four = <BookingModel>[
        buildBooking(id: 'u1'),
        buildBooking(id: 'u2'),
        buildBooking(id: 'u3'),
        buildBooking(id: 'u4'),
      ];

      expect(
        InsightsMetrics.fold(four).unlockBody,
        'One more completed job and you will see which days you work and who '
        'comes back.',
      );
      expect(
        InsightsMetrics.fold(four.sublist(0, 3)).unlockBody,
        'Two more completed jobs and you will see which days you work and who '
        'comes back.',
      );
    });
  });

  group('formatting', () {
    test('rupees are grouped and rounded the way a pro reads them', () {
      expect(rupees(7050), '₹7,050');
      expect(rupees(1175), '₹1,175');
      expect(rupees(4700.4), '₹4,700');
    });

    test('counts under eleven read as words', () {
      expect(countWord(2), 'Two');
      expect(countWord(1, capital: false), 'one');
      expect(countWord(12), '12');
    });

    test('an empty amount is not zero', () {
      expect(parseAmount(''), isNull);
      expect(parseAmount('   '), isNull);
      expect(parseAmount('abc'), isNull);
      expect(parseAmount('1,200'), 1200);
    });
  });
}
