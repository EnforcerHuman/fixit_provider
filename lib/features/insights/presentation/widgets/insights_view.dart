import 'package:fixit_provider/features/booking/data/model/booking_model.dart';
import 'package:fixit_provider/features/booking/presentation/screens/completed_bookings_screen.dart';
import 'package:fixit_provider/features/insights/domain/insights_metrics.dart';
import 'package:fixit_provider/features/insights/presentation/widgets/insights_charts.dart';
import 'package:flutter/material.dart';

const Color _ink = Color(0xFF1D1617);
const Color _ink2 = Color(0xFF5B6472);
const Color _cardBorder = Color(0xFFE8EDF5);
const Color _brand = Color(0xFF045EA7);

const TextStyle _labelStyle = TextStyle(
  fontSize: 11.5,
  fontWeight: FontWeight.w700,
  letterSpacing: 0.9,
  color: _ink2,
);

const TextStyle _heroStyle = TextStyle(
  fontSize: 29,
  fontWeight: FontWeight.w800,
  color: _ink,
  height: 1.1,
);

const TextStyle _actionStyle = TextStyle(
  fontSize: 14.5,
  fontWeight: FontWeight.w600,
  color: _brand,
  height: 1.35,
);

const TextStyle _bodyStyle = TextStyle(
  fontSize: 14.5,
  color: _ink2,
  height: 1.35,
);

const TextStyle _captionStyle = TextStyle(
  fontSize: 12.5,
  color: _ink2,
  height: 1.35,
);

/// The Insights side of Earnings. Everything on it is a fold over the bookings
/// the app already streams, so the screen costs no extra reads.
class InsightsView extends StatefulWidget {
  final List<BookingModel> completedBookings;

  const InsightsView({super.key, required this.completedBookings});

  @override
  State<InsightsView> createState() => _InsightsViewState();
}

class _InsightsViewState extends State<InsightsView> {
  InsightsRange _range = InsightsRange.allTime;

  @override
  Widget build(BuildContext context) {
    final InsightsMetrics metrics =
        InsightsMetrics.fold(widget.completedBookings, range: _range);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: <Widget>[
        if (!metrics.isEarly) _buildRangeRow(),
        if (widget.completedBookings.isEmpty)
          const _EmptyCard()
        else if (metrics.completedJobs == 0)
          _NoJobsInRangeCard(
            onShowAllTime: () => setState(() => _range = InsightsRange.allTime),
          )
        else if (metrics.isEarly)
          ..._buildEarly(metrics)
        else
          ..._buildFull(metrics),
      ],
    );
  }

  Widget _buildRangeRow() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: <Widget>[
          _rangeChip(InsightsRange.allTime),
          const SizedBox(width: 4),
          _rangeChip(InsightsRange.last3Months),
        ],
      ),
    );
  }

  Widget _rangeChip(InsightsRange range) {
    final bool selected = _range == range;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _range = range),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFE3EEFD) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          range.label,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            color: selected ? _brand : _ink2,
          ),
        ),
      ),
    );
  }

  List<Widget> _buildFull(InsightsMetrics metrics) {
    return <Widget>[
      _CompletedAndEarnedCard(metrics: metrics),
      _ServiceMixCard(metrics: metrics),
      _WeekdayCard(metrics: metrics),
      _CustomersCard(metrics: metrics),
    ];
  }

  List<Widget> _buildEarly(InsightsMetrics metrics) {
    return <Widget>[
      _EarlySummaryCard(metrics: metrics),
      _EarlyJobsCard(metrics: metrics),
      _UnlockCard(metrics: metrics),
    ];
  }
}

class _Card extends StatelessWidget {
  final Widget child;

  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _cardBorder),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x0F12213A),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _CompletedAndEarnedCard extends StatelessWidget {
  final InsightsMetrics metrics;

  const _CompletedAndEarnedCard({required this.metrics});

  @override
  Widget build(BuildContext context) {
    final String? coverage = metrics.amountCoverageLine;
    final String? action = metrics.averageActionLine;
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text('COMPLETED', style: _labelStyle),
                    const SizedBox(height: 8),
                    Text(metrics.completedLabel, style: _heroStyle),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text('EARNED', style: _labelStyle),
                    const SizedBox(height: 8),
                    Text(metrics.earnedLabel, style: _heroStyle),
                  ],
                ),
              ),
            ],
          ),
          if (coverage != null) ...<Widget>[
            const SizedBox(height: 10),
            Text(coverage, style: _captionStyle),
          ],
          if (action != null) ...<Widget>[
            const SizedBox(height: 12),
            Text(action, style: _actionStyle),
          ],
        ],
      ),
    );
  }
}

class _ServiceMixCard extends StatelessWidget {
  final InsightsMetrics metrics;

  const _ServiceMixCard({required this.metrics});

  @override
  Widget build(BuildContext context) {
    final List<ServiceShare> services = metrics.services;
    if (services.length <= 1) {
      // One service is a sentence, not a chart of one bar.
      final String only = services.isEmpty ? 'a service' : services.first.name;
      return _Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text('WHAT YOU GET BOOKED FOR', style: _labelStyle),
            const SizedBox(height: 12),
            Text(
              'Every completed job so far was $only.',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: _ink,
                height: 1.35,
              ),
            ),
          ],
        ),
      );
    }

    final int busiest = services.first.jobs;
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text('WHAT YOU GET BOOKED FOR', style: _labelStyle),
          const SizedBox(height: 14),
          for (final ServiceShare service in services)
            ShareBar(
              label: service.name,
              jobs: service.jobs,
              busiest: busiest,
            ),
        ],
      ),
    );
  }
}

class _WeekdayCard extends StatelessWidget {
  final InsightsMetrics metrics;

  const _WeekdayCard({required this.metrics});

  @override
  Widget build(BuildContext context) {
    final String? summary = metrics.weekdaySummary;
    final String? undated = metrics.undatedLine;
    final String? action = metrics.weekdayActionLine;

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text('DAYS YOU WORK', style: _labelStyle),
          const SizedBox(height: 16),
          if (summary != null)
            Text(
              summary,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: _ink,
                height: 1.35,
              ),
            )
          else
            WeekdayBars(counts: metrics.weekdayCounts),
          const SizedBox(height: 12),
          Text(metrics.weekdayCaption, style: _captionStyle),
          if (undated != null) ...<Widget>[
            const SizedBox(height: 4),
            Text(undated, style: _captionStyle),
          ],
          if (action != null) ...<Widget>[
            const SizedBox(height: 12),
            Text(action, style: _actionStyle),
          ],
        ],
      ),
    );
  }
}

class _CustomersCard extends StatelessWidget {
  final InsightsMetrics metrics;

  const _CustomersCard({required this.metrics});

  @override
  Widget build(BuildContext context) {
    final String? action = metrics.customersActionLine;
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text('CUSTOMERS', style: _labelStyle),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              Text(metrics.customersNumber, style: _heroStyle),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  metrics.customersDetail,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: _ink,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
          if (action != null) ...<Widget>[
            const SizedBox(height: 12),
            Text(action, style: _actionStyle),
          ],
        ],
      ),
    );
  }
}

class _EarlySummaryCard extends StatelessWidget {
  final InsightsMetrics metrics;

  const _EarlySummaryCard({required this.metrics});

  @override
  Widget build(BuildContext context) {
    final String subtitle = metrics.earlySubtitle;
    final String? coverage = metrics.amountCoverageLine;
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text('SO FAR', style: _labelStyle),
          const SizedBox(height: 10),
          Text('${metrics.completedLabel} · ${metrics.earnedLabel}',
              style: _heroStyle),
          if (subtitle.isNotEmpty) ...<Widget>[
            const SizedBox(height: 10),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 15.5,
                color: _ink2,
                height: 1.4,
              ),
            ),
          ],
          if (coverage != null) ...<Widget>[
            const SizedBox(height: 8),
            Text(coverage, style: _captionStyle),
          ],
        ],
      ),
    );
  }
}

class _EarlyJobsCard extends StatelessWidget {
  final InsightsMetrics metrics;

  const _EarlyJobsCard({required this.metrics});

  @override
  Widget build(BuildContext context) {
    final List<BookingModel> jobs = metrics.jobs;
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(metrics.earlyJobsTitle, style: _labelStyle),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _cardBorder),
            ),
            child: Column(
              children: <Widget>[
                for (int i = 0; i < jobs.length; i++) ...<Widget>[
                  if (i > 0)
                    const Divider(height: 1, thickness: 1, color: _cardBorder),
                  _jobRow(jobs[i]),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _jobRow(BookingModel job) {
    final double? amount = parseAmount(job.totalPayment);
    final String service =
        job.serviceName.trim().isEmpty ? 'Service' : job.serviceName.trim();
    final String place = job.serviceLocation.trim();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      child: Row(
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF2FD),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.check, size: 18, color: _brand),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              place.isEmpty ? service : '$service · $place',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: _ink,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            amount == null ? '—' : rupees(amount),
            style: const TextStyle(fontSize: 14, color: _ink2),
          ),
        ],
      ),
    );
  }
}

class _UnlockCard extends StatelessWidget {
  final InsightsMetrics metrics;

  const _UnlockCard({required this.metrics});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: CustomPaint(
        painter: const DashedRoundedBorderPainter(color: Color(0xFFBBD3EE)),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFFF7FAFE),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE7F0FB),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(Icons.error_outline,
                        size: 20, color: _brand),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          metrics.unlockTitle,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: _ink,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(metrics.unlockBody, style: _bodyStyle),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (BuildContext context) =>
                          const CompletedBookingsScreen(),
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: _brand, width: 1.4),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'See your jobs',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: _brand,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard();

  @override
  Widget build(BuildContext context) {
    return const _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('NO JOBS YET', style: _labelStyle),
          SizedBox(height: 12),
          Text(
            'Accept a request and finish the job, and this screen starts '
            'counting.',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: _ink,
              height: 1.4,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Nothing here is estimated: every number comes from a job you '
            'completed.',
            style: _bodyStyle,
          ),
        ],
      ),
    );
  }
}

class _NoJobsInRangeCard extends StatelessWidget {
  final VoidCallback onShowAllTime;

  const _NoJobsInRangeCard({required this.onShowAllTime});

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text('NOTHING IN THIS RANGE', style: _labelStyle),
          const SizedBox(height: 12),
          const Text(
            'No job was completed in the last 3 months.',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: _ink,
            ),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: onShowAllTime,
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(0, 0),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              'Show all time',
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: _brand,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
