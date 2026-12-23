import 'package:flutter/material.dart';

import '../i18n.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../util.dart';
import '../widgets/common.dart';
import 'workout.dart';

class ExercisesScreen extends StatefulWidget {
  const ExercisesScreen({super.key});

  @override
  State<ExercisesScreen> createState() => _ExercisesScreenState();
}

class _ExercisesScreenState extends State<ExercisesScreen> {
  String _query = '';
  String _group = '';

  @override
  Widget build(BuildContext context) {
    final AppStore store = StoreScope.of(context);
    final bool ar = I18n.isAr;
    final List<Exercise> list = store.exercises.where((Exercise e) {
      final bool g = _group.isEmpty || e.group == _group;
      final bool q = _query.isEmpty ||
          e.nameAr.contains(_query) ||
          e.nameEn.toLowerCase().contains(_query.toLowerCase());
      return g && q;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(I18n.t('مكتبة التمارين', 'Exercise library')),
        actions: <Widget>[
          IconButton(
            onPressed: () => _newExercise(context),
            icon: const Icon(Icons.add_rounded),
            tooltip: I18n.t('تمرين جديد', 'New exercise'),
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: TextField(
              onChanged: (String v) => setState(() => _query = v.trim()),
              decoration: InputDecoration(
                hintText: I18n.t('ابحث عن تمرين…', 'Search exercises…'),
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
              ),
            ),
          ),
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              children: <Widget>[
                _chip('', I18n.t('الكل', 'All')),
                ...I18n.groupKeys.map((String g) => _chip(g, I18n.group(g))),
              ],
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? EmptyState(
                    icon: Icons.search_off_rounded,
                    title: I18n.t('مفيش نتائج', 'No matches'),
                    text: I18n.t('جرّب اسم تاني أو أضف تمرين جديد.',
                        'Try another name or add a new exercise.'),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                    itemCount: list.length,
                    itemBuilder: (BuildContext c, int i) {
                      final Exercise e = list[i];
                      final PersonalRecord? pr = store.pr(e.id);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: AppCard(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ExerciseDetailScreen(exerciseId: e.id),
                            ),
                          ),
                          child: Row(
                            children: <Widget>[
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: C.groupColor(e.group).withOpacity(0.14),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(iconForGroup(e.group),
                                    size: 20, color: C.groupColor(e.group)),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      e.name(ar),
                                      style: const TextStyle(
                                          fontSize: 14, fontWeight: FontWeight.w600),
                                    ),
                                    const SizedBox(height: 3),
                                    Row(
                                      children: <Widget>[
                                        GroupChip(e.group, compact: true),
                                        const SizedBox(width: 6),
                                        Text(
                                          I18n.equipment(e.equipment),
                                          style: TextStyle(
                                              fontSize: 11,
                                              color: dimColor(context)),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              if (pr != null)
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: <Widget>[
                                    Text(
                                      num1(fromKg(pr.weight, store.settings.unit)),
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: C.orange,
                                      ),
                                    ),
                                    Text(
                                      I18n.t('أفضل وزن', 'best'),
                                      style: TextStyle(
                                          fontSize: 10,
                                          color: dimColor(context)),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String key, String label) {
    final bool sel = _group == key;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Text(label),
        selected: sel,
        onSelected: (_) => setState(() => _group = key),
        labelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: sel ? Colors.white : null,
        ),
        selectedColor: C.orange,
        showCheckmark: false,
      ),
    );
  }

  Future<void> _newExercise(BuildContext context) async {
    final AppStore store = StoreScope.of(context);
    final TextEditingController nameAr = TextEditingController();
    final TextEditingController nameEn = TextEditingController();
    final TextEditingController how = TextEditingController();
    String group = 'chest';
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext c) => StatefulBuilder(
        builder: (BuildContext c, StateSetter setSheet) => AlertDialog(
          title: Text(I18n.t('تمرين جديد', 'New exercise')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const FieldLabel('الاسم بالعربي / Name (Arabic)'),
                TextField(controller: nameAr),
                const FieldLabel('Name (English)'),
                TextField(controller: nameEn),
                const FieldLabel('المجموعة العضلية / Muscle group'),
                DropdownButtonFormField<String>(
                  value: group,
                  items: I18n.groupKeys
                      .map((String g) => DropdownMenuItem<String>(
                            value: g,
                            child: Text(I18n.group(g)),
                          ))
                      .toList(),
                  onChanged: (String? v) => setSheet(() => group = v ?? group),
                ),
                const FieldLabel('طريقة الأداء / How to perform'),
                TextField(controller: how, maxLines: 3),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(c).pop(false),
              child: Text(I18n.t('إلغاء', 'Cancel')),
            ),
            FilledButton(
              onPressed: () => Navigator.of(c).pop(true),
              child: Text(I18n.t('حفظ', 'Save')),
            ),
          ],
        ),
      ),
    );
    if (ok == true && nameAr.text.trim().isNotEmpty) {
      store.addCustomExercise(Exercise(
        id: 'c_${id()}',
        nameAr: nameAr.text.trim(),
        nameEn: nameEn.text.trim().isEmpty ? nameAr.text.trim() : nameEn.text.trim(),
        group: group,
        howAr: how.text.trim(),
        howEn: how.text.trim(),
        custom: true,
        equipment: 'other',
      ));
    }
  }
}

class ExerciseDetailScreen extends StatelessWidget {
  const ExerciseDetailScreen({super.key, required this.exerciseId});

  final String exerciseId;

  @override
  Widget build(BuildContext context) {
    final AppStore store = StoreScope.of(context);
    final bool ar = I18n.isAr;
    final String unit = store.settings.unit;
    final Exercise? ex = store.exercise(exerciseId);
    if (ex == null) {
      return Scaffold(appBar: AppBar(), body: const SizedBox.shrink());
    }
    final PersonalRecord? pr = store.pr(exerciseId);
    final List<StrengthPoint> series = store.strengthSeries(exerciseId);
    final List<Session> history = store.historyOf(exerciseId);

    return Scaffold(
      appBar: AppBar(
        title: Text(ex.name(ar)),
        actions: <Widget>[
          if (ex.custom)
            IconButton(
              onPressed: () async {
                final bool? del = await showDialog<bool>(
                  context: context,
                  builder: (BuildContext c) => AlertDialog(
                    title: Text(I18n.t('حذف التمرين؟', 'Delete exercise?')),
                    content: Text(I18n.t(
                        'هيتشال من المكتبة، لكن سجلاته القديمة تفضل زي ما هي.',
                        'It leaves the library; past logs stay as they are.')),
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
                  store.deleteCustomExercise(exerciseId);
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
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: C.groupColor(ex.group).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Icon(iconForGroup(ex.group),
                          color: C.groupColor(ex.group), size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            ex.name(ar),
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${I18n.group(ex.group)} · ${I18n.equipment(ex.equipment)}',
                            style: TextStyle(
                                fontSize: 12, color: dimColor(context)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (ex.secondary.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: <Widget>[
                      Text(
                        I18n.t('عضلات مساعدة:', 'Also works:'),
                        style:
                            TextStyle(fontSize: 11.5, color: dimColor(context)),
                      ),
                      ...ex.secondary.map((String g) => GroupChip(g, compact: true)),
                    ],
                  ),
                ],
                if (ex.how(ar).isNotEmpty) ...<Widget>[
                  const SizedBox(height: 14),
                  Divider(color: lineColor(context)),
                  const SizedBox(height: 10),
                  Text(
                    I18n.t('طريقة الأداء', 'How to perform'),
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    ex.how(ar),
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.75,
                      color: dimColor(context),
                    ),
                  ),
                ],
              ],
            ),
          ),
          SectionTitle(I18n.t('رقمك القياسي', 'Your record')),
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
                  icon: Icons.trending_up_rounded,
                  color: C.green,
                ),
              ),
            ],
          ),
          if (series.length > 1) ...<Widget>[
            SectionTitle(I18n.t('تطور الوزن', 'Weight progression')),
            AppCard(
              child: LineChart(
                values: series.map((StrengthPoint p) => fromKg(p.top, unit)).toList(),
                height: 130,
                labels: series.length > 6
                    ? <String>[fmtDateShort(series.first.date), fmtDateShort(series.last.date)]
                    : series.map((StrengthPoint p) => fmtDateShort(p.date)).toList(),
                valueFormat: (double v) => num1(v),
              ),
            ),
          ],
          SectionTitle(I18n.t('السجل', 'History')),
          if (history.isEmpty)
            AppCard(
              child: Text(
                I18n.t('لسه مسجلتش التمرين ده.', "You haven't logged this one yet."),
                style: TextStyle(fontSize: 13, color: dimColor(context)),
              ),
            )
          else
            ...history.take(8).map((Session s) {
              final SessionEntry e = s.entries
                  .firstWhere((SessionEntry x) => x.exerciseId == exerciseId);
              final SetLog? best = e.bestSet;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: AppCard(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: <Widget>[
                      SizedBox(
                        width: 58,
                        child: Text(
                          fmtDateShort(s.date),
                          style: TextStyle(
                              fontSize: 11.5, color: dimColor(context)),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          I18n.t('${e.doneSets} مجموعات',
                              '${e.doneSets} sets'),
                          style: const TextStyle(fontSize: 12.5),
                        ),
                      ),
                      if (best != null)
                        Ltr(
                          '${num1(fromKg(best.weight, unit))} × ${best.reps}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: C.orange,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
