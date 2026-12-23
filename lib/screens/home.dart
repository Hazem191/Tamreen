import 'package:flutter/material.dart';

import '../i18n.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../util.dart';
import '../widgets/common.dart';
import 'body.dart';
import 'history.dart';
import 'programs.dart';
import 'reports.dart';
import 'workout.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onOpenTab});

  final ValueChanged<int> onOpenTab;

  @override
  Widget build(BuildContext context) {
    final AppStore store = StoreScope.of(context);
    final bool ar = I18n.isAr;
    final String unit = store.settings.unit;
    final Program? program = store.activeProgram;
    final ProgramDay? day = store.nextDay;
    final bool trained = store.trainedToday();
    final Session? todaySession = store.sessionsDesc
        .where((Session s) => dayStart(s.date) == today())
        .toList()
        .firstOrNull;

    final int planned = program?.days.length ?? 3;
    final int doneWeek = store.sessionsThisWeek;
    final List<double> vols = store.weeklyVolumes(8);
    final double weekVolume = vols.isEmpty ? 0 : vols.last;

    final List<PersonalRecord> prList = store.prs.values.toList()
      ..sort((PersonalRecord a, PersonalRecord b) => b.date.compareTo(a.date));

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        I18n.t('سجلك الرياضي', 'Your training log'),
                        style: TextStyle(fontSize: 12.5, color: dimColor(context)),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${weekday(today())} · ${fmtDateShort(today())}',
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                  decoration: BoxDecoration(
                    color: C.orange.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: <Widget>[
                      const Icon(Icons.local_fire_department_rounded,
                          color: C.orange, size: 18),
                      const SizedBox(width: 5),
                      Text(
                        I18n.t('${store.streakWeeks} أسبوع',
                            '${store.streakWeeks} wk'),
                        style: const TextStyle(
                          color: C.orange,
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (trained && todaySession != null)
              _doneHero(context, store, todaySession, unit)
            else
              _todayHero(context, store, program, day, ar),
            const SizedBox(height: 14),
            Row(
              children: <Widget>[
                Expanded(
                  child: StatTile(
                    label: I18n.t('الحصص', 'Sessions'),
                    value: I18n.t('$doneWeek من $planned', '$doneWeek of $planned'),
                    sub: I18n.t('الالتزام', 'Adherence'),
                    icon: Icons.event_available_rounded,
                    color: C.green,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatTile(
                    label: I18n.t('الحجم', 'Volume'),
                    value: volumeText(weekVolume, unit),
                    sub: I18n.t('مجموع الأوزان', 'Total lifted'),
                    icon: Icons.fitness_center_rounded,
                    color: C.blue,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatTile(
                    label: I18n.t('أرقام', 'Records'),
                    value: '${prList.length}',
                    sub: I18n.t('شخصية', 'personal'),
                    icon: Icons.emoji_events_rounded,
                    color: C.amber,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            SectionTitle(
              I18n.t('حجم التدريب', 'Training volume'),
              action: I18n.t('التقارير', 'Reports'),
              onAction: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const ReportsScreen()),
              ),
            ),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          I18n.t('آخر ٨ أسابيع', 'Last 8 weeks'),
                          style: TextStyle(fontSize: 12.5, color: dimColor(context)),
                        ),
                      ),
                      Text(
                        volumeText(weekVolume, unit),
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: C.orange,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  BarsChart(
                    values: vols,
                    height: 96,
                    labels: List<String>.generate(
                      8,
                      (int i) => i == 7 ? I18n.t('هذا', 'now') : '${8 - i}',
                    ),
                  ),
                ],
              ),
            ),
            SectionTitle(
              I18n.t('أحدث الأرقام القياسية', 'Latest records'),
              action: I18n.t('التقدم', 'Progress'),
              onAction: () => onOpenTab(3),
            ),
            if (prList.isEmpty)
              AppCard(
                child: Row(
                  children: <Widget>[
                    const Icon(Icons.emoji_events_outlined, color: C.amber, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        I18n.t('أول رقم قياسي هيظهر بعد أول حصة.',
                            'Your first record shows up after your first session.'),
                        style: TextStyle(fontSize: 13, color: dimColor(context)),
                      ),
                    ),
                  ],
                ),
              )
            else
              AppCard(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  children: prList.take(3).map((PersonalRecord pr) {
                    final Exercise? ex = store.exercise(pr.exerciseId);
                    return ListTile(
                      dense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                      leading: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: C.amber.withOpacity(0.14),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.emoji_events_rounded,
                            color: C.amber, size: 18),
                      ),
                      title: Text(
                        ex == null ? pr.exerciseId : ex.name(ar),
                        style: const TextStyle(
                            fontSize: 13.5, fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        relativeDay(pr.date),
                        style: TextStyle(fontSize: 11, color: dimColor(context)),
                      ),
                      trailing: Ltr(
                        '${num1(fromKg(pr.weight, unit))} × ${pr.reps}',
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: C.orange,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            SectionTitle(
              I18n.t('آخر الحصص', 'Recent sessions'),
              action: I18n.t('السجل', 'History'),
              onAction: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const HistoryScreen()),
              ),
            ),
            if (store.sessions.isEmpty)
              AppCard(
                child: Row(
                  children: <Widget>[
                    Icon(Icons.history_rounded, color: dimColor(context), size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        I18n.t('لسه مفيش حصص مسجلة.', 'No sessions logged yet.'),
                        style: TextStyle(fontSize: 13, color: dimColor(context)),
                      ),
                    ),
                  ],
                ),
              )
            else
              ...store.sessionsDesc.take(2).map((Session s) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: SessionTile(session: s, unit: unit),
                  )),
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const BodyScreen(),
                      ),
                    ),
                    icon: const Icon(Icons.monitor_weight_outlined, size: 18),
                    label: Text(I18n.t('سجّل وزنك', 'Log weight')),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ProgramsScreen(),
                      ),
                    ),
                    icon: const Icon(Icons.view_agenda_outlined, size: 18),
                    label: Text(I18n.t('البرامج', 'Programs')),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _todayHero(BuildContext context, AppStore store, Program? program,
      ProgramDay? day, bool ar) {
    final int exercises = day?.exercises.length ?? 0;
    final int sets =
        (day?.exercises ?? <ProgramExercise>[]).fold<int>(0, (int a, ProgramExercise e) => a + e.sets);
    final int minutes = ((sets * 150) / 60).round();
    return HeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  I18n.t('تمرين النهاردة', "Today's workout"),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(),
              if (program != null)
                Flexible(
                  child: Text(
                    program.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.85),
                      fontSize: 11.5,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            day?.name ?? I18n.t('حصة حرة', 'Free session'),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w700,
              height: 1.15,
            ),
          ),
          if (day != null && day.groups.isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: day.groups
                  .map((String g) => Container(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.16),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          I18n.group(g),
                          style: const TextStyle(color: Colors.white, fontSize: 11),
                        ),
                      ))
                  .toList(),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              _heroStat('$exercises', I18n.t('تمرين', 'exercises')),
              _heroDot(),
              _heroStat('$sets', I18n.t('مجموعة', 'sets')),
              _heroDot(),
              _heroStat('~$minutes', I18n.t('دقيقة', 'min')),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: C.orangeDeep,
                    minimumSize: const Size(0, 50),
                  ),
                  onPressed: () => openWorkout(
                    context,
                    program: program,
                    day: day,
                  ),
                  child: Text(I18n.t('ابدأ التمرين', 'Start workout')),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: IconButton(
                  onPressed: () {
                    store.startEmptySession();
                    openWorkout(context);
                  },
                  icon: const Icon(Icons.add, color: Colors.white),
                  tooltip: I18n.t('حصة حرة', 'Free session'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _doneHero(
      BuildContext context, AppStore store, Session session, String unit) {
    return HeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_rounded, color: C.orangeDeep, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  I18n.t('خلصت تمرين النهاردة', "Today's session is done"),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              _heroStat(session.name, ''),
              const Spacer(),
              _heroStat('${session.doneSets}', I18n.t('مجموعة', 'sets')),
              _heroDot(),
              _heroStat(volumeText(session.volume, unit), ''),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: C.orangeDeep,
                    minimumSize: const Size(0, 48),
                  ),
                  onPressed: () => openSession(context, session),
                  child: Text(I18n.t('عرض الحصة', 'View session')),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white54),
                    minimumSize: const Size(0, 48),
                  ),
                  onPressed: () {
                    final ProgramDay? d = store.nextDay;
                    store.startSession(program: store.activeProgram, day: d);
                    openWorkout(context);
                  },
                  child: Text(I18n.t('تمرين إضافي', 'Extra session')),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _heroStat(String value, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (label.isNotEmpty)
          Text(
            label,
            style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 10.5),
          ),
      ],
    );
  }

  Widget _heroDot() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Container(
          width: 3,
          height: 3,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.6),
            shape: BoxShape.circle,
          ),
        ),
      );
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
