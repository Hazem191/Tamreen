import 'package:flutter/material.dart';

import '../i18n.dart';
import '../store.dart';
import '../theme.dart';
import '../util.dart';
import '../widgets/common.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  bool _monthly = false;

  @override
  Widget build(BuildContext context) {
    final AppStore store = StoreScope.of(context);
    final String unit = store.settings.unit;
    final int now = today();
    final int from = _monthly ? monthStart(now) : weekStart(now);
    final int span = (now - from) ~/ 86400000 + 1;
    final int prevTo = from - 86400000;
    final int prevFrom = from - span * 86400000;

    final PeriodStats cur = store.stats(from, now);
    final PeriodStats prev = store.stats(prevFrom, prevTo);
    final List<int> counts = store.weeklySessionCounts(8);

    return Scaffold(
      appBar: AppBar(title: Text(I18n.t('التقارير', 'Reports'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: <Widget>[
          SegmentedButton<bool>(
            segments: <ButtonSegment<bool>>[
              ButtonSegment<bool>(
                  value: false, label: Text(I18n.t('أسبوعي', 'Weekly'))),
              ButtonSegment<bool>(
                  value: true, label: Text(I18n.t('شهري', 'Monthly'))),
            ],
            selected: <bool>{_monthly},
            showSelectedIcon: false,
            onSelectionChanged: (Set<bool> v) => setState(() => _monthly = v.first),
            style: ButtonStyle(
              visualDensity: VisualDensity.compact,
              textStyle: const WidgetStatePropertyAll<TextStyle>(
                TextStyle(
                    fontFamily: 'PlexAr',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            child: Row(
              children: <Widget>[
                RingProgress(
                  value: cur.adherence,
                  size: 92,
                  stroke: 10,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        percent(cur.sessions, cur.planned),
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: C.orange),
                      ),
                      Text(
                        I18n.t('التزام', 'adherence'),
                        style: TextStyle(
                            fontSize: 9, color: dimColor(context)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        I18n.t(
                          '${cur.sessions} من ${cur.planned} حصة',
                          '${cur.sessions} of ${cur.planned} sessions',
                        ),
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _monthly
                            ? I18n.t('الشهر الحالي حتى اليوم',
                                'This month so far')
                            : I18n.t('الأسبوع الحالي حتى اليوم',
                                'This week so far'),
                        style:
                            TextStyle(fontSize: 11.5, color: dimColor(context)),
                      ),
                      const SizedBox(height: 10),
                      _delta(context, cur.sessions, prev.sessions,
                          I18n.t('حصة', 'sessions')),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: StatTile(
                  label: I18n.t('الحجم', 'Volume'),
                  value: volumeText(cur.volume, unit),
                  sub: _deltaText(cur.volume, prev.volume),
                  icon: Icons.fitness_center_rounded,
                  color: C.blue,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatTile(
                  label: I18n.t('الوقت', 'Time'),
                  value: fmtDuration(cur.duration),
                  sub: _deltaText(cur.duration.toDouble(), prev.duration.toDouble()),
                  icon: Icons.timer_outlined,
                  color: C.violet,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatTile(
                  label: I18n.t('مجموعات', 'Sets'),
                  value: '${cur.sets}',
                  sub: _deltaText(cur.sets.toDouble(), prev.sets.toDouble()),
                  icon: Icons.repeat_rounded,
                  color: C.green,
                ),
              ),
            ],
          ),
          SectionTitle(I18n.t('توزيع المجموعات', 'Sets by muscle group')),
          AppCard(
            child: cur.groupSets.isEmpty
                ? Text(
                    I18n.t('مفيش مجموعات مسجلة في الفترة دي.',
                        'No sets logged in this period.'),
                    style: TextStyle(fontSize: 13, color: dimColor(context)),
                  )
                : Column(
                    children: () {
                      final List<MapEntry<String, int>> list =
                          cur.groupSets.entries.toList()
                            ..sort((MapEntry<String, int> a,
                                    MapEntry<String, int> b) =>
                                b.value.compareTo(a.value));
                      final int max = list.first.value;
                      return list
                          .map((MapEntry<String, int> e) => DistRow(
                                label: I18n.group(e.key),
                                value: e.value,
                                max: max,
                                color: C.groupColor(e.key),
                              ))
                          .toList();
                    }(),
                  ),
          ),
          SectionTitle(I18n.t('الحصص أسبوع بأسبوع', 'Sessions week by week')),
          AppCard(
            child: BarsChart(
              values: counts.map((int c) => c.toDouble()).toList(),
              height: 104,
              labels: List<String>.generate(
                8,
                (int i) => i == 7 ? I18n.t('هذا', 'now') : '${8 - i}',
              ),
            ),
          ),
          const SizedBox(height: 10),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  I18n.t('متوسط الحصة', 'Average session'),
                  style: TextStyle(fontSize: 12, color: dimColor(context)),
                ),
                const SizedBox(height: 6),
                Row(
                  children: <Widget>[
                    Text(
                      cur.sessions == 0
                          ? '—'
                          : fmtDuration((cur.duration / cur.sessions).round()),
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      cur.sessions == 0
                          ? ''
                          : '${(cur.sets / cur.sessions).round()} ${I18n.t('مجموعة', 'sets')} · ${volumeText(cur.volume / cur.sessions, unit)}',
                      style:
                          TextStyle(fontSize: 12, color: dimColor(context)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _delta(BuildContext c, int cur, int prev, String label) {
    final int d = cur - prev;
    if (d == 0) {
      return Text(
        I18n.t('زي الفترة اللي فاتت', 'Same as last period'),
        style: TextStyle(fontSize: 11, color: dimColor(c)),
      );
    }
    final bool up = d > 0;
    return Row(
      children: <Widget>[
        Icon(up ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
            size: 14, color: up ? C.green : C.amber),
        const SizedBox(width: 3),
        Text(
          I18n.t('${d.abs()} $label عن الفترة اللي فاتت',
              '${d.abs()} $label vs last period'),
          style: TextStyle(fontSize: 11, color: dimColor(c)),
        ),
      ],
    );
  }

  String _deltaText(double cur, double prev) {
    if (prev <= 0) return I18n.t('أول فترة', 'first period');
    final double d = ((cur - prev) / prev) * 100;
    if (d.abs() < 1) return I18n.t('زي الفترة اللي فاتت', 'flat');
    return '${d > 0 ? '+' : ''}${d.round()}% ${I18n.t('عن السابق', 'vs prev')}';
  }
}

/// Small helper used by the reports header for a compact program name.
String programName(AppStore store) => store.activeProgram?.name ?? '—';
