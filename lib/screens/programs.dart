import 'package:flutter/material.dart';

import '../i18n.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../util.dart';
import '../widgets/common.dart';
import 'exercise_picker.dart';
import 'workout.dart';

class ProgramsScreen extends StatelessWidget {
  const ProgramsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppStore store = StoreScope.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(I18n.t('البرامج', 'Programs')),
        actions: <Widget>[
          IconButton(
            onPressed: () => _newProgram(context),
            icon: const Icon(Icons.add_rounded),
            tooltip: I18n.t('برنامج جديد', 'New program'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: <Widget>[
          AppCard(
            color: C.orange.withOpacity(isDark(context) ? 0.10 : 0.08),
            child: Row(
              children: <Widget>[
                const Icon(Icons.info_outline_rounded, size: 18, color: C.orange),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    I18n.t(
                      'اختار برنامجك الأساسي، والتطبيق هيقترح عليك اليوم اللي بعده تلقائيًا.',
                      'Pick your main program and the app suggests the next day for you.',
                    ),
                    style: TextStyle(fontSize: 12.5, height: 1.6, color: dimColor(context)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ...store.programs.map((Program p) {
            final bool active = p.id == store.settings.activeProgramId;
            final int exCount = p.days.fold(
                0, (int a, ProgramDay d) => a + d.exercises.length);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ProgramDetailScreen(programId: p.id),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            p.name,
                            style: const TextStyle(
                                fontSize: 15.5, fontWeight: FontWeight.w700),
                          ),
                        ),
                        if (active)
                          const Pill('أساسي', color: C.green)
                        else
                          TextButton(
                            onPressed: () => store.setActiveProgram(p.id),
                            child: Text(I18n.t('اجعله أساسي', 'Make main')),
                          ),
                      ],
                    ),
                    if (p.note.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 4),
                      Text(
                        p.note,
                        style: TextStyle(
                            fontSize: 12, height: 1.6, color: dimColor(context)),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Row(
                      children: <Widget>[
                        _meta(context, Icons.calendar_month_rounded,
                            I18n.t('${p.days.length} أيام', '${p.days.length} days')),
                        const SizedBox(width: 14),
                        _meta(context, Icons.fitness_center_rounded,
                            I18n.t('$exCount تمرين', '$exCount exercises')),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 6),
          OutlinedButton.icon(
            onPressed: () => _newProgram(context),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: Text(I18n.t('برنامج جديد', 'New program')),
          ),
        ],
      ),
    );
  }

  Widget _meta(BuildContext c, IconData icon, String text) {
    return Row(
      children: <Widget>[
        Icon(icon, size: 14, color: dimColor(c)),
        const SizedBox(width: 5),
        Text(text, style: TextStyle(fontSize: 11.5, color: dimColor(c))),
      ],
    );
  }

  Future<void> _newProgram(BuildContext context) async {
    final AppStore store = StoreScope.of(context);
    final TextEditingController name = TextEditingController();
    final TextEditingController note = TextEditingController();
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext c) => AlertDialog(
        title: Text(I18n.t('برنامج جديد', 'New program')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            TextField(
              controller: name,
              autofocus: true,
              decoration: InputDecoration(
                  hintText: I18n.t('اسم البرنامج', 'Program name')),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: note,
              decoration: InputDecoration(
                  hintText: I18n.t('وصف قصير (اختياري)', 'Short note (optional)')),
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(c).pop(false),
            child: Text(I18n.t('إلغاء', 'Cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(c).pop(true),
            child: Text(I18n.t('إنشاء', 'Create')),
          ),
        ],
      ),
    );
    if (ok == true && name.text.trim().isNotEmpty) {
      final Program p = Program(
        id: 'p_${id()}',
        name: name.text.trim(),
        note: note.text.trim(),
        createdAt: DateTime.now().millisecondsSinceEpoch,
        days: <ProgramDay>[],
      );
      store.upsertProgram(p);
      if (context.mounted) {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ProgramDetailScreen(programId: p.id),
          ),
        );
      }
    }
  }
}

class ProgramDetailScreen extends StatelessWidget {
  const ProgramDetailScreen({super.key, required this.programId});

  final String programId;

  @override
  Widget build(BuildContext context) {
    final AppStore store = StoreScope.of(context);
    final Program? p = store.program(programId);
    if (p == null) {
      return Scaffold(appBar: AppBar(), body: const SizedBox.shrink());
    }
    final bool active = store.settings.activeProgramId == p.id;

    return Scaffold(
      appBar: AppBar(
        title: Text(p.name),
        actions: <Widget>[
          PopupMenuButton<String>(
            onSelected: (String v) async {
              if (v == 'rename') {
                final TextEditingController c = TextEditingController(text: p.name);
                final bool? ok = await showDialog<bool>(
                  context: context,
                  builder: (BuildContext ctx) => AlertDialog(
                    title: Text(I18n.t('اسم البرنامج', 'Program name')),
                    content: TextField(controller: c),
                    actions: <Widget>[
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(false),
                        child: Text(I18n.t('إلغاء', 'Cancel')),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.of(ctx).pop(true),
                        child: Text(I18n.t('حفظ', 'Save')),
                      ),
                    ],
                  ),
                );
                if (ok == true && c.text.trim().isNotEmpty) {
                  p.name = c.text.trim();
                  store.upsertProgram(p);
                }
              } else if (v == 'delete') {
                final bool? del = await showDialog<bool>(
                  context: context,
                  builder: (BuildContext ctx) => AlertDialog(
                    title: Text(I18n.t('حذف البرنامج؟', 'Delete program?')),
                    content: Text(I18n.t(
                        'الحصص المسجلة هتفضل في السجل.',
                        'Logged sessions stay in your history.')),
                    actions: <Widget>[
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(false),
                        child: Text(I18n.t('إلغاء', 'Cancel')),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.of(ctx).pop(true),
                        child: Text(I18n.t('حذف', 'Delete')),
                      ),
                    ],
                  ),
                );
                if (del == true) {
                  store.deleteProgram(p.id);
                  if (context.mounted) Navigator.of(context).pop();
                }
              }
            },
            itemBuilder: (BuildContext c) => <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                  value: 'rename', child: Text(I18n.t('تغيير الاسم', 'Rename'))),
              PopupMenuItem<String>(
                  value: 'delete', child: Text(I18n.t('حذف البرنامج', 'Delete'))),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: <Widget>[
          if (!active)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => store.setActiveProgram(p.id),
                  child: Text(I18n.t('اجعله برنامجي الأساسي', 'Make this my main program')),
                ),
              ),
            ),
          ...p.days.asMap().entries.map((MapEntry<int, ProgramDay> e) {
            final ProgramDay d = e.value;
            final int sets =
                d.exercises.fold(0, (int a, ProgramExercise x) => a + x.sets);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Container(
                          width: 26,
                          height: 26,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: C.orange.withOpacity(0.14),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${e.key + 1}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: C.orange,
                            ),
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            d.name,
                            style: const TextStyle(
                                fontSize: 14.5, fontWeight: FontWeight.w700),
                          ),
                        ),
                        Text(
                          I18n.t('$sets مجموعة', '$sets sets'),
                          style:
                              TextStyle(fontSize: 11.5, color: dimColor(context)),
                        ),
                      ],
                    ),
                    if (d.groups.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children:
                            d.groups.map((String g) => GroupChip(g, compact: true)).toList(),
                      ),
                    ],
                    const SizedBox(height: 10),
                    ...d.exercises.map((ProgramExercise pe) {
                      final Exercise? ex = store.exercise(pe.exerciseId);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 7),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                ex == null
                                    ? pe.exerciseId
                                    : ex.name(I18n.isAr),
                                style: const TextStyle(fontSize: 12.5),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text(
                              '${pe.sets} × ${pe.reps}',
                              style: TextStyle(
                                  fontSize: 12, color: dimColor(context)),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              '${pe.restSec}${I18n.t('ث', 's')}',
                              style: TextStyle(
                                  fontSize: 11, color: dimColor(context)),
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 6),
                    Row(
                      children: <Widget>[
                        TextButton.icon(
                          onPressed: () => openWorkout(
                            context,
                            program: p,
                            day: d,
                          ),
                          icon: const Icon(Icons.play_arrow_rounded, size: 18),
                          label: Text(I18n.t('ابدأ اليوم', 'Start day')),
                        ),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: () => _editDay(context, p, d),
                          icon: const Icon(Icons.edit_outlined, size: 16),
                          label: Text(I18n.t('تعديل', 'Edit')),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
          OutlinedButton.icon(
            onPressed: () => _editDay(context, p, null),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: Text(I18n.t('أضف يوم تدريب', 'Add a training day')),
          ),
        ],
      ),
    );
  }

  Future<void> _editDay(BuildContext context, Program p, ProgramDay? day) async {
    final AppStore store = StoreScope.of(context);
    final ProgramDay? result = await showAppSheet<ProgramDay>(
      context,
      _DayEditor(day: day),
    );
    if (result == null) return;
    if (day == null) {
      p.days.add(result);
    } else {
      final int i = p.days.indexWhere((ProgramDay d) => d.id == day.id);
      if (i >= 0) p.days[i] = result;
    }
    store.upsertProgram(p);
  }
}

class _DayEditor extends StatefulWidget {
  const _DayEditor({this.day});

  final ProgramDay? day;

  @override
  State<_DayEditor> createState() => _DayEditorState();
}

class _DayEditorState extends State<_DayEditor> {
  late TextEditingController _name;
  late List<ProgramExercise> _items;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.day?.name ?? '');
    _items = List<ProgramExercise>.from(widget.day?.exercises ?? <ProgramExercise>[]);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppStore store = StoreScope.of(context);
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.85,
      child: Column(
        children: <Widget>[
          SheetTitle(
            widget.day == null
                ? I18n.t('يوم تدريب جديد', 'New training day')
                : I18n.t('تعديل اليوم', 'Edit day'),
            trailing: IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close_rounded),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              controller: _name,
              decoration: InputDecoration(
                hintText: I18n.t('اسم اليوم (مثل: دفع)', 'Day name (e.g. Push)'),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              children: <Widget>[
                ..._items.asMap().entries.map((MapEntry<int, ProgramExercise> e) {
                  final ProgramExercise pe = e.value;
                  final Exercise? ex = store.exercise(pe.exerciseId);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: AppCard(
                      padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  ex == null ? pe.exerciseId : ex.name(I18n.isAr),
                                  style: const TextStyle(
                                      fontSize: 13, fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: <Widget>[
                                    _stepper(
                                      '${pe.sets}',
                                      () => _replace(
                                          e.key,
                                          ProgramExercise(
                                            exerciseId: pe.exerciseId,
                                            sets: (pe.sets - 1).clamp(1, 12),
                                            reps: pe.reps,
                                            restSec: pe.restSec,
                                          )),
                                      () => _replace(
                                          e.key,
                                          ProgramExercise(
                                            exerciseId: pe.exerciseId,
                                            sets: (pe.sets + 1).clamp(1, 12),
                                            reps: pe.reps,
                                            restSec: pe.restSec,
                                          )),
                                      I18n.t('مجموعة', 'sets'),
                                    ),
                                    const SizedBox(width: 8),
                                    InkWell(
                                      onTap: () => _editReps(e.key, pe),
                                      child: Pill('${pe.reps}',
                                          color: C.blue,
                                          background: C.blue.withOpacity(0.12)),
                                    ),
                                    const SizedBox(width: 8),
                                    InkWell(
                                      onTap: () => _editRest(e.key, pe),
                                      child: Pill(
                                        '${pe.restSec}${I18n.t('ث', 's')}',
                                        color: C.violet,
                                        background: C.violet.withOpacity(0.12),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => setState(() => _items.removeAt(e.key)),
                            icon: Icon(Icons.close_rounded,
                                size: 18, color: dimColor(context)),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                OutlinedButton.icon(
                  onPressed: () async {
                    final Exercise? ex = await showExercisePicker(context);
                    if (ex == null) return;
                    setState(() {
                      _items.add(ProgramExercise(exerciseId: ex.id));
                    });
                  },
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(I18n.t('أضف تمرين', 'Add exercise')),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
                20, 8, 20, 16 + MediaQuery.of(context).padding.bottom),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  final List<String> groups = <String>[];
                  for (final ProgramExercise pe in _items) {
                    final Exercise? ex = store.exercise(pe.exerciseId);
                    if (ex != null && !groups.contains(ex.group)) {
                      groups.add(ex.group);
                    }
                  }
                  Navigator.of(context).pop(ProgramDay(
                    id: widget.day?.id ?? 'd_${id()}',
                    name: _name.text.trim().isEmpty
                        ? I18n.t('يوم ${_items.length}', 'Day ${_items.length}')
                        : _name.text.trim(),
                    exercises: _items,
                    groups: groups,
                  ));
                },
                child: Text(I18n.t('حفظ اليوم', 'Save day')),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _replace(int i, ProgramExercise pe) => setState(() => _items[i] = pe);

  Widget _stepper(String value, VoidCallback minus, VoidCallback plus, String label) {
    return Row(
      children: <Widget>[
        _miniBtn(Icons.remove_rounded, minus),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Text(value,
              style:
                  const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
        ),
        _miniBtn(Icons.add_rounded, plus),
      ],
    );
  }

  Widget _miniBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: deepColor(context),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(icon, size: 14),
      ),
    );
  }

  Future<void> _editReps(int i, ProgramExercise pe) async {
    final TextEditingController c = TextEditingController(text: pe.reps);
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(I18n.t('عدد العدّات', 'Reps')),
        content: TextField(controller: c, autofocus: true),
        actions: <Widget>[
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(I18n.t('إلغاء', 'Cancel'))),
          FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(I18n.t('حفظ', 'Save'))),
        ],
      ),
    );
    if (ok == true && c.text.trim().isNotEmpty) {
      _replace(
          i,
          ProgramExercise(
            exerciseId: pe.exerciseId,
            sets: pe.sets,
            reps: c.text.trim(),
            restSec: pe.restSec,
          ));
    }
  }

  Future<void> _editRest(int i, ProgramExercise pe) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => SimpleDialog(
        title: Text(I18n.t('وقت الراحة', 'Rest time')),
        children: <int>[45, 60, 90, 120, 150, 180]
            .map<Widget>((int s) => SimpleDialogOption(
                  onPressed: () {
                    _replace(
                        i,
                        ProgramExercise(
                          exerciseId: pe.exerciseId,
                          sets: pe.sets,
                          reps: pe.reps,
                          restSec: s,
                        ));
                    Navigator.of(ctx).pop(true);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(I18n.t('$s ثانية', '$s seconds')),
                  ),
                ))
            .toList(),
      ),
    );
    if (ok == null) return;
  }
}
