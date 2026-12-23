import 'package:flutter/material.dart';

import '../i18n.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../util.dart';
import '../widgets/common.dart';
import 'body.dart';
import 'exercises.dart';
import 'workout.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  int _tab = 0;
  String _exerciseId = '';

  @override
  Widget build(BuildContext context) {
    final AppStore store = StoreScope.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(I18n.t('التقدم', 'Progress'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: <Widget>[
          SegmentedButton<int>(
            segments: <ButtonSegment<int>>[
              ButtonSegment<int>(
                value: 0,
                label: Text(I18n.t('القوة', 'Strength')),
                icon: const Icon(Icons.fitness_center_rounded, size: 16),
              ),
              ButtonSegment<int>(
                value: 1,
                label: Text(I18n.t('الوزن', 'Weight')),
                icon: const Icon(Icons.monitor_weight_outlined, size: 16),
              ),
              ButtonSegment<int>(
                value: 2,
                label: Text(I18n.t('القياسات', 'Measures')),
                icon: const Icon(Icons.straighten_rounded, size: 16),
              ),
            ],
            selected: <int>{_tab},
            showSelectedIcon: false,
            onSelectionChanged: (Set<int> v) => setState(() => _tab = v.first),
            style: ButtonStyle(
              visualDensity: VisualDensity.compact,
              textStyle: const WidgetStatePropertyAll<TextStyle>(
                TextStyle(fontFamily: 'PlexAr', fontSize: 12.5, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(height: 14),
          if (_tab == 0) ..._strength(context, store),
          if (_tab == 1) ..._weight(context, store),
          if (_tab == 2) ..._measures(context, store),
        ],
      ),
    );
  }

  List<Widget> _strength(BuildContext context, AppStore store) {
    final String unit = store.settings.unit;
    final Map<String, PersonalRecord> prs = store.prs;
    final List<String> trained = store.sessions
        .expand((Session s) => s.entries.map((SessionEntry e) => e.exerciseId))
        .toSet()
        .toList();
    if (trained.isEmpty) {
      return <Widget>[
        EmptyState(
          icon: Icons.show_chart_rounded,
          title: I18n.t('لسه مفيش بيانات', 'No data yet'),
          text: I18n.t('سجّل حصة واحدة على الأقل علشان تشوف تطور القوة.',
              'Log at least one session to see strength progress.'),
        ),
      ];
    }
    final String selected =
        _exerciseId.isEmpty || !trained.contains(_exerciseId) ? trained.first : _exerciseId;
    final List<StrengthPoint> series = store.strengthSeries(selected);
    final Exercise? ex = store.exercise(selected);
    final PersonalRecord? pr = prs[selected];

    return <Widget>[
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        ex == null ? selected : ex.name(I18n.isAr),
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        I18n.t('${series.length} حصص مسجلة',
                            '${series.length} logged sessions'),
                        style: TextStyle(fontSize: 11, color: dimColor(context)),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (String v) => setState(() => _exerciseId = v),
                  itemBuilder: (BuildContext c) => trained
                      .map((String id) => PopupMenuItem<String>(
                            value: id,
                            child: Text(
                              store.exercise(id)?.name(I18n.isAr) ?? id,
                              style: const TextStyle(fontSize: 13),
                            ),
                          ))
                      .toList(),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(
                      color: deepColor(context),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: <Widget>[
                        Text(I18n.t('غيّر', 'Change'),
                            style: const TextStyle(fontSize: 11.5)),
                        const Icon(Icons.expand_more_rounded, size: 16),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            LineChart(
              values: series.map((StrengthPoint p) => fromKg(p.top, unit)).toList(),
              height: 150,
              valueFormat: (double v) => '${num1(v)} ${I18n.unit(unit)}',
            ),
            const SizedBox(height: 6),
            Row(
              children: <Widget>[
                Text(
                  fmtDateShort(series.first.date),
                  style: TextStyle(fontSize: 10, color: dimColor(context)),
                ),
                const Spacer(),
                Text(
                  fmtDateShort(series.last.date),
                  style: TextStyle(fontSize: 10, color: dimColor(context)),
                ),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 10),
      Row(
        children: <Widget>[
          Expanded(
            child: StatTile(
              label: I18n.t('أفضل وزن', 'Best weight'),
              value: pr == null
                  ? '—'
                  : '${num1(fromKg(pr.weight, unit))} ${I18n.unit(unit)}',
              sub: pr == null ? null : '× ${pr.reps}',
              icon: Icons.emoji_events_rounded,
              color: C.amber,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: StatTile(
              label: I18n.t('أقصى قوة تقديرية', 'Est. max'),
              value: pr == null
                  ? '—'
                  : '${num1(fromKg(pr.oneRm, unit))} ${I18n.unit(unit)}',
              sub: I18n.t('تقديري', 'estimated'),
              icon: Icons.bolt_rounded,
              color: C.green,
            ),
          ),
        ],
      ),
      const SizedBox(height: 10),
      AppCard(
        child: Row(
          children: <Widget>[
            RingProgress(
              value: _progressRatio(series),
              size: 64,
              stroke: 8,
              child: Ltr(
                '+${num1(fromKg(_gain(series), unit))}',
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w700, color: C.orange),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    I18n.t('الفرق من أول حصة', 'Change since first session'),
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Ltr(
                    '${num1(fromKg(series.first.top, unit))} → ${num1(fromKg(series.last.top, unit))} ${I18n.unit(unit)}',
                    style: TextStyle(fontSize: 12, color: dimColor(context)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      SectionTitle(I18n.t('كل الأرقام القياسية', 'All personal records')),
      ...(prs.values.toList()
            ..sort((PersonalRecord a, PersonalRecord b) => b.date.compareTo(a.date)))
          .map((PersonalRecord pr) {
        final Exercise? e = store.exercise(pr.exerciseId);
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ExerciseDetailScreen(exerciseId: pr.exerciseId),
              ),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: C.groupColor(e?.group ?? 'chest').withOpacity(0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(iconForGroup(e?.group ?? 'chest'),
                      size: 17, color: C.groupColor(e?.group ?? 'chest')),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        e == null ? pr.exerciseId : e.name(I18n.isAr),
                        style: const TextStyle(
                            fontSize: 13.5, fontWeight: FontWeight.w600),
                      ),
                      Row(
                        children: <Widget>[
                          Text(
                            '${relativeDay(pr.date)} · ${I18n.t('أقصى تقديري ', 'est. max ')}',
                            style: TextStyle(
                                fontSize: 10.5, color: dimColor(context)),
                          ),
                          Ltr(
                            num1(fromKg(pr.oneRm, unit)),
                            style: TextStyle(
                                fontSize: 10.5, color: dimColor(context)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Ltr(
                  '${num1(fromKg(pr.weight, unit))} × ${pr.reps}',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: C.orange,
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    ];
  }

  double _gain(List<StrengthPoint> s) {
    if (s.length < 2) return 0;
    return s.last.top - s.first.top;
  }

  double _progressRatio(List<StrengthPoint> s) {
    if (s.length < 2 || s.first.top <= 0) return 0;
    return ((s.last.top - s.first.top) / s.first.top).clamp(0.0, 1.0);
  }

  List<Widget> _weight(BuildContext context, AppStore store) {
    final String unit = store.settings.unit;
    final List<BodyLog> logs = store.bodyDesc.reversed.toList();
    final List<BodyLog> withWeight =
        logs.where((BodyLog b) => b.weightKg > 0).toList();
    if (withWeight.isEmpty) {
      return <Widget>[
        EmptyState(
          icon: Icons.monitor_weight_outlined,
          title: I18n.t('مسجلش وزنك', 'No weight logged'),
          text: I18n.t('ابدأ بتسجيل وزنك مرة كل أسبوع لمتابعة التغير.',
              'Log your weight once a week to track the change.'),
          action: FilledButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const BodyScreen()),
            ),
            child: Text(I18n.t('سجّل وزنك', 'Log weight')),
          ),
        ),
      ];
    }
    final double first = withWeight.first.weightKg;
    final double last = withWeight.last.weightKg;
    final double diff = last - first;
    return <Widget>[
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Text(
                  I18n.t('وزن الجسم', 'Body weight'),
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                Text(
                  '${num1(fromKg(last, unit))} ${I18n.unit(unit)}',
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: C.orange),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LineChart(
              values: withWeight
                  .map((BodyLog b) => fromKg(b.weightKg, unit))
                  .toList(),
              height: 140,
              color: C.blue,
              valueFormat: (double v) => num1(v),
            ),
          ],
        ),
      ),
      const SizedBox(height: 10),
      Row(
        children: <Widget>[
          Expanded(
            child: StatTile(
              label: I18n.t('من البداية', 'Since start'),
              value: '${diff >= 0 ? '+' : ''}${num1(fromKg(diff.abs(), unit) * (diff >= 0 ? 1 : -1))} ${I18n.unit(unit)}',
              sub: I18n.t('${withWeight.length} قياس', '${withWeight.length} entries'),
              icon: diff >= 0 ? Icons.trending_up_rounded : Icons.trending_down_rounded,
              color: diff >= 0 ? C.amber : C.green,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: StatTile(
              label: I18n.t('آخر قياس', 'Last entry'),
              value: relativeDay(withWeight.last.date),
              sub: fmtDate(withWeight.last.date),
              icon: Icons.event_rounded,
              color: C.violet,
            ),
          ),
        ],
      ),
    ];
  }

  List<Widget> _measures(BuildContext context, AppStore store) {
    final List<BodyLog> logs = store.bodyDesc;
    final Map<String, List<BodyLog>> byKey = <String, List<BodyLog>>{};
    for (final BodyLog b in logs) {
      b.measures.forEach((String k, double v) {
        if (v > 0) byKey.putIfAbsent(k, () => <BodyLog>[]).add(b);
      });
    }
    if (byKey.isEmpty) {
      return <Widget>[
        EmptyState(
          icon: Icons.straighten_rounded,
          title: I18n.t('مفيش قياسات', 'No measurements'),
          text: I18n.t('سجّل مقاسات الصدر والوسط والذراع لمتابعة الشكل.',
              'Log chest, waist and arm sizes to follow your shape.'),
        ),
      ];
    }
    return <Widget>[
      ...byKey.entries.map((MapEntry<String, List<BodyLog>> e) {
        final List<BodyLog> list = e.value.reversed.toList();
        final double last = list.last.measures[e.key] ?? 0;
        final double first = list.first.measures[e.key] ?? 0;
        final double d = last - first;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        measureLabel(e.key),
                        style: const TextStyle(
                            fontSize: 13.5, fontWeight: FontWeight.w600),
                      ),
                    ),
                    Text(
                      '${num1(last)} ${I18n.t('سم', 'cm')}',
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(width: 8),
                    if (d != 0)
                      Pill(
                        '${d > 0 ? '+' : ''}${num1(d)}',
                        color: d > 0 ? C.amber : C.green,
                      ),
                  ],
                ),
                if (list.length > 1) ...<Widget>[
                  const SizedBox(height: 10),
                  LineChart(
                    values: list.map((BodyLog b) => b.measures[e.key] ?? 0).toList(),
                    height: 74,
                    color: C.violet,
                    showDots: false,
                  ),
                ],
              ],
            ),
          ),
        );
      }),
    ];
  }
}
