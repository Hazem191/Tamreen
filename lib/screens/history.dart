import 'package:flutter/material.dart';

import '../i18n.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../util.dart';
import '../widgets/common.dart';

Future<void> openSession(BuildContext context, Session session) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => SessionDetailScreen(sessionId: session.id)),
  );
}

class SessionTile extends StatelessWidget {
  const SessionTile({super.key, required this.session, required this.unit});

  final Session session;
  final String unit;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: () => openSession(context, session),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Row(
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: C.orange.withOpacity(0.12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(Icons.fitness_center_rounded,
                color: C.orange, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        session.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      relativeDay(session.date),
                      style: TextStyle(fontSize: 10.5, color: dimColor(context)),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${session.doneSets} ${I18n.t('مجموعة', 'sets')} · ${volumeText(session.volume, unit)} · ${fmtDuration(session.durationSec)}',
                  style: TextStyle(fontSize: 11.5, color: dimColor(context)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(Icons.chevron_right_rounded, size: 20, color: dimColor(context)),
        ],
      ),
    );
  }
}

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppStore store = StoreScope.of(context);
    final List<Session> list = store.sessionsDesc;
    final Map<String, List<Session>> byMonth = <String, List<Session>>{};
    for (final Session s in list) {
      final String key = fmtMonthYear(s.date);
      byMonth.putIfAbsent(key, () => <Session>[]).add(s);
    }

    return Scaffold(
      appBar: AppBar(title: Text(I18n.t('سجل الحصص', 'Session history'))),
      body: list.isEmpty
          ? EmptyState(
              icon: Icons.history_rounded,
              title: I18n.t('لسه مفيش حصص', 'No sessions yet'),
              text: I18n.t('أول ما تخلص تمرين، هتلاقي كل تفاصيله هنا.',
                  'Your first workout will show up here with every detail.'),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
              children: <Widget>[
                ...byMonth.entries.map((MapEntry<String, List<Session>> e) {
                  final double vol = e.value
                      .fold(0, (double a, Session s) => a + s.volume);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(2, 16, 2, 8),
                        child: Row(
                          children: <Widget>[
                            Text(
                              e.key,
                              style: const TextStyle(
                                  fontSize: 14, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${e.value.length} ${I18n.t('حصة', 'sessions')} · ${volumeText(vol, store.settings.unit)}',
                              style: TextStyle(
                                  fontSize: 11, color: dimColor(context)),
                            ),
                          ],
                        ),
                      ),
                      ...e.value.map((Session s) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: SessionTile(
                                session: s, unit: store.settings.unit),
                          )),
                    ],
                  );
                }),
              ],
            ),
    );
  }
}

class SessionDetailScreen extends StatelessWidget {
  const SessionDetailScreen({super.key, required this.sessionId});

  final String sessionId;

  @override
  Widget build(BuildContext context) {
    final AppStore store = StoreScope.of(context);
    final String unit = store.settings.unit;
    final bool ar = I18n.isAr;
    Session? session;
    for (final Session s in store.sessions) {
      if (s.id == sessionId) session = s;
    }
    if (session == null) {
      return Scaffold(appBar: AppBar(), body: const SizedBox.shrink());
    }
    final Session s = session;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.name),
        actions: <Widget>[
          IconButton(
            onPressed: () async {
              final bool? del = await showDialog<bool>(
                context: context,
                builder: (BuildContext c) => AlertDialog(
                  title: Text(I18n.t('حذف الحصة؟', 'Delete session?')),
                  content: Text(I18n.t('مش هينفع نرجّعها بعد الحذف.',
                      "It can't be restored.")),
                  actions: <Widget>[
                    TextButton(
                      onPressed: () => Navigator.of(c).pop(false),
                      child: Text(I18n.t('إلغاء', 'Cancel')),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.of(c).pop(true),
                      child: Text(I18n.t('حذف', 'Delete')),
                    ),
                  ],
                ),
              );
              if (del == true) {
                store.deleteSession(s.id);
                if (context.mounted) Navigator.of(context).pop();
              }
            },
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: <Widget>[
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        '${weekday(s.date)} · ${fmtDate(s.date)}',
                        style: const TextStyle(
                            fontSize: 14.5, fontWeight: FontWeight.w600),
                      ),
                    ),
                    Pill(
                      fmtDuration(s.durationSec),
                      color: C.violet,
                      background: C.violet.withOpacity(0.12),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _stat(context, '${s.doneSets}',
                          I18n.t('مجموعات', 'sets'), C.orange),
                    ),
                    Expanded(
                      child: _stat(context, '${s.totalReps}',
                          I18n.t('عدّات', 'reps'), C.blue),
                    ),
                    Expanded(
                      child: _stat(context, volumeText(s.volume, unit),
                          I18n.t('حجم', 'volume'), C.green),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SectionTitle(I18n.t('التمارين', 'Exercises')),
          ...s.entries.map((SessionEntry e) {
            final Exercise? ex = store.exercise(e.exerciseId);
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
                            ex == null ? e.exerciseId : ex.name(ar),
                            style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w600),
                          ),
                        ),
                        if (ex != null) GroupChip(ex.group, compact: true),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ...e.sets.asMap().entries.map((MapEntry<int, SetLog> x) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Row(
                          children: <Widget>[
                            SizedBox(
                              width: 26,
                              child: Text(
                                '${x.key + 1}',
                                style: TextStyle(
                                    fontSize: 11.5, color: dimColor(context)),
                              ),
                            ),
                            Text(
                              '${num1(fromKg(x.value.weight, unit))} ${I18n.unit(unit)}',
                              style: const TextStyle(
                                  fontSize: 12.5, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '× ${x.value.reps}',
                              style: TextStyle(
                                  fontSize: 12.5, color: dimColor(context)),
                            ),
                            const Spacer(),
                            Icon(
                              x.value.done
                                  ? Icons.check_circle_rounded
                                  : Icons.circle_outlined,
                              size: 15,
                              color: x.value.done ? C.green : dimColor(context),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            );
          }),
          if (s.note.isNotEmpty) ...<Widget>[
            SectionTitle(I18n.t('ملاحظات', 'Notes')),
            AppCard(
              child: Text(
                s.note,
                style: TextStyle(
                    fontSize: 13, height: 1.7, color: dimColor(context)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _stat(BuildContext c, String value, String label, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          value,
          style: TextStyle(
              fontSize: 16, fontWeight: FontWeight.w700, color: color),
        ),
        Text(label, style: TextStyle(fontSize: 11, color: dimColor(c))),
      ],
    );
  }
}
