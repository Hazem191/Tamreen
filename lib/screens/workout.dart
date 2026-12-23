import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../i18n.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../util.dart';
import '../widgets/common.dart';
import 'exercise_picker.dart';

Future<void> openWorkout(
  BuildContext context, {
  Program? program,
  ProgramDay? day,
}) async {
  final AppStore store = StoreScope.of(context);
  if (store.active == null) {
    store.startSession(program: program ?? store.activeProgram, day: day);
  }
  await Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => const WorkoutScreen()),
  );
}

class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key, this.demoRest = 0});

  /// Only used by the screenshot build to show the rest countdown.
  final int demoRest;

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  final ValueNotifier<int> _elapsed = ValueNotifier<int>(0);
  final ValueNotifier<int> _rest = ValueNotifier<int>(0);
  final Map<String, TextEditingController> _controllers =
      <String, TextEditingController>{};
  Timer? _ticker;
  int _restTotal = 0;

  @override
  void initState() {
    super.initState();
    final AppStore store = AppStore.instance;
    _elapsed.value = store.activeStartedAt == 0
        ? 0
        : ((DateTime.now().millisecondsSinceEpoch - store.activeStartedAt) / 1000)
            .round();
    if (widget.demoRest > 0) {
      _restTotal = widget.demoRest + 22;
      _rest.value = widget.demoRest;
    }
    _ticker = Timer.periodic(const Duration(seconds: 1), (Timer t) {
      final AppStore s = AppStore.instance;
      if (s.activeStartedAt > 0) {
        _elapsed.value =
            ((DateTime.now().millisecondsSinceEpoch - s.activeStartedAt) / 1000)
                .round();
      }
      if (_rest.value > 0) {
        _rest.value -= 1;
        if (_rest.value == 0) {
          HapticFeedback.heavyImpact();
          SystemSound.play(SystemSoundType.alert);
        }
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    for (final TextEditingController c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _ctl(String key, String initial) {
    final TextEditingController? existing = _controllers[key];
    if (existing != null) return existing;
    final TextEditingController c = TextEditingController(text: initial);
    _controllers[key] = c;
    return c;
  }

  void _dropControllers(SessionEntry entry) {
    final List<String> keys = _controllers.keys
        .where((String k) => k.startsWith('${entry.exerciseId}#'))
        .toList();
    for (final String k in keys) {
      _controllers.remove(k)?.dispose();
    }
  }

  int _restFor(SessionEntry entry) {
    final AppStore store = AppStore.instance;
    final Session? s = store.active;
    if (s != null) {
      final Program? p = store.program(s.programId);
      if (p != null) {
        for (final ProgramDay d in p.days) {
          if (d.id != s.dayId) continue;
          for (final ProgramExercise pe in d.exercises) {
            if (pe.exerciseId == entry.exerciseId) return pe.restSec;
          }
        }
      }
    }
    return store.settings.restSec;
  }

  void _startRest(int seconds) {
    _restTotal = seconds;
    _rest.value = seconds;
  }

  Future<void> _finish() async {
    final AppStore store = AppStore.instance;
    final Session? s = store.active;
    if (s == null) return;
    final int duration = _elapsed.value;
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext c) => AlertDialog(
        title: Text(I18n.t('إنهاء التمرين؟', 'Finish workout?')),
        content: Text(
          I18n.t(
            'هتتحفظ الحصة بسجلها: ${s.doneSets} مجموعة في ${fmtDuration(duration)}.',
            'The session will be saved: ${s.doneSets} sets in ${fmtDuration(duration)}.',
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(c).pop(false),
            child: Text(I18n.t('لسه', 'Not yet')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(c).pop(true),
            child: Text(I18n.t('إنهاء', 'Finish')),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final List<PersonalRecord> records = store.finishSession(duration);
    if (!mounted) return;
    Navigator.of(context).pop();
    showAppSheet<void>(context, _SummarySheet(records: records));
  }

  Future<void> _addExercise() async {
    final AppStore store = AppStore.instance;
    final Exercise? ex = await showExercisePicker(context);
    if (ex == null) return;
    final Session? s = store.active;
    if (s == null) return;
    setState(() {
      s.entries.add(SessionEntry(
        exerciseId: ex.id,
        sets: List<SetLog>.generate(
          3,
          (int i) => SetLog(weight: store.lastWeight(ex.id), reps: 10),
        ),
      ));
    });
  }

  Future<bool> _confirmExit() async {
    final bool? leave = await showDialog<bool>(
      context: context,
      builder: (BuildContext c) => AlertDialog(
        title: Text(I18n.t('تسيب التمرين؟', 'Leave the workout?')),
        content: Text(I18n.t(
          'التقدم محفوظ، وتقدر ترجع تكمل في أي وقت.',
          'Your progress is kept and you can come back any time.',
        )),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(c).pop(false),
            child: Text(I18n.t('أكمل', 'Keep going')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(c).pop(true),
            child: Text(I18n.t('خروج', 'Leave')),
          ),
        ],
      ),
    );
    return leave ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final AppStore store = StoreScope.of(context);
    final Session? s = store.active;
    if (s == null) {
      return const SizedBox.shrink();
    }
    final String unit = store.settings.unit;
    final bool ar = I18n.isAr;
    final int totalSets =
        s.entries.fold(0, (int a, SessionEntry e) => a + e.sets.length);
    final int doneSets = s.doneSets;

    return WillPopScope(
      onWillPop: _confirmExit,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 6, 16, 0),
                child: Row(
                  children: <Widget>[
                    IconButton(
                      onPressed: () async {
                        if (await _confirmExit() && mounted) {
                          Navigator.of(context).pop();
                        }
                      },
                      icon: const Icon(Icons.close_rounded),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            s.name,
                            style: const TextStyle(
                                fontSize: 17, fontWeight: FontWeight.w700),
                          ),
                          Text(
                            store.activeProgram?.name ??
                                I18n.t('حصة حرة', 'Free session'),
                            style: TextStyle(
                                fontSize: 11.5, color: dimColor(context)),
                          ),
                        ],
                      ),
                    ),
                    ValueListenableBuilder<int>(
                      valueListenable: _elapsed,
                      builder: (BuildContext c, int v, Widget? w) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 11, vertical: 7),
                          decoration: BoxDecoration(
                            color: C.orange.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: <Widget>[
                              const Icon(Icons.timer_outlined,
                                  size: 15, color: C.orange),
                              const SizedBox(width: 5),
                              Text(
                                fmtTimer(v),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: C.orange,
                                  fontFeatures: <FontFeature>[
                                    FontFeature.tabularFigures()
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                child: Column(
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Text(
                          I18n.t('$doneSets من $totalSets مجموعة',
                              '$doneSets of $totalSets sets'),
                          style: const TextStyle(
                              fontSize: 12.5, fontWeight: FontWeight.w600),
                        ),
                        const Spacer(),
                        Text(
                          volumeText(s.volume, unit),
                          style: TextStyle(
                              fontSize: 12.5, color: dimColor(context)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: totalSets == 0 ? 0 : doneSets / totalSets,
                        minHeight: 6,
                        backgroundColor: deepColor(context),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 140),
                  children: <Widget>[
                    ...List<Widget>.generate(s.entries.length, (int i) {
                      final SessionEntry entry = s.entries[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _ExerciseBlock(
                          entry: entry,
                          index: i,
                          unit: unit,
                          ar: ar,
                          ctl: _ctl,
                          onChanged: () => setState(() {}),
                          onToggle: (SetLog set) {
                            setState(() {
                              set.done = !set.done;
                            });
                            if (set.done) {
                              HapticFeedback.selectionClick();
                              _startRest(_restFor(entry));
                            }
                          },
                          onAddSet: () {
                            setState(() {
                              final SetLog last = entry.sets.isEmpty
                                  ? SetLog(weight: 0, reps: 10)
                                  : entry.sets.last;
                              entry.sets.add(SetLog(
                                  weight: last.weight, reps: last.reps));
                            });
                          },
                          onRemoveSet: (int idx) {
                            setState(() {
                              entry.sets.removeAt(idx);
                            });
                          },
                          onRemove: () {
                            setState(() {
                              _dropControllers(entry);
                              s.entries.removeAt(i);
                            });
                          },
                        ),
                      );
                    }),
                    OutlinedButton.icon(
                      onPressed: _addExercise,
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: Text(I18n.t('أضف تمرين', 'Add exercise')),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      maxLines: 2,
                      minLines: 1,
                      onChanged: (String v) => s.note = v,
                      decoration: InputDecoration(
                        hintText: I18n.t('ملاحظات على الحصة…', 'Session notes…'),
                        prefixIcon: const Icon(Icons.notes_rounded, size: 18),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomSheet: Container(
          padding: EdgeInsets.fromLTRB(16, 10, 16, 12 + MediaQuery.of(context).padding.bottom),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            border: Border(top: BorderSide(color: lineColor(context))),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ValueListenableBuilder<int>(
                valueListenable: _rest,
                builder: (BuildContext c, int v, Widget? w) {
                  if (v <= 0) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
                      decoration: BoxDecoration(
                        color: C.orange.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: C.orange.withOpacity(0.35)),
                      ),
                      child: Row(
                        children: <Widget>[
                          SizedBox(
                            width: 34,
                            height: 34,
                            child: RingProgress(
                              value: _restTotal == 0 ? 0 : v / _restTotal,
                              size: 34,
                              stroke: 4,
                              child: const Icon(Icons.self_improvement_rounded,
                                  size: 15, color: C.orange),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              I18n.t('راحة', 'Rest'),
                              style: const TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w600),
                            ),
                          ),
                          Text(
                            fmtCountdown(v),
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                              color: C.orange,
                              fontFeatures: <FontFeature>[
                                FontFeature.tabularFigures()
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () => _rest.value += 15,
                            child: const Ltr('+15'),
                          ),
                          TextButton(
                            onPressed: () => _rest.value = 0,
                            child: Text(I18n.t('تخطي', 'Skip')),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              Row(
                children: <Widget>[
                  Expanded(
                    child: FilledButton(
                      onPressed: _finish,
                      child: Text(I18n.t('إنهاء التمرين', 'Finish workout')),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExerciseBlock extends StatelessWidget {
  const _ExerciseBlock({
    required this.entry,
    required this.index,
    required this.unit,
    required this.ar,
    required this.ctl,
    required this.onChanged,
    required this.onToggle,
    required this.onAddSet,
    required this.onRemoveSet,
    required this.onRemove,
  });

  final SessionEntry entry;
  final int index;
  final String unit;
  final bool ar;
  final TextEditingController Function(String key, String initial) ctl;
  final VoidCallback onChanged;
  final ValueChanged<SetLog> onToggle;
  final VoidCallback onAddSet;
  final ValueChanged<int> onRemoveSet;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final AppStore store = StoreScope.of(context);
    final Exercise? ex = store.exercise(entry.exerciseId);
    final SessionEntry? last = store.lastEntryOf(entry.exerciseId);

    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: C.groupColor(ex?.group ?? 'chest').withOpacity(0.14),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  iconForGroup(ex?.group ?? 'chest'),
                  size: 18,
                  color: C.groupColor(ex?.group ?? 'chest'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      ex == null ? entry.exerciseId : ex.name(ar),
                      style: const TextStyle(
                          fontSize: 14.5, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    if (last == null)
                      Text(
                        I18n.t('أول مرة', 'First time'),
                        style: TextStyle(fontSize: 11, color: dimColor(context)),
                      )
                    else
                      Row(
                        children: <Widget>[
                          Text(
                            I18n.t('آخر مرة: ', 'Last: '),
                            style:
                                TextStyle(fontSize: 11, color: dimColor(context)),
                          ),
                          Ltr(
                            '${num1(fromKg(last.topWeight, unit))} × ${last.topReps}',
                            style:
                                TextStyle(fontSize: 11, color: dimColor(context)),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              if (ex != null) GroupChip(ex.group, compact: true),
              PopupMenuButton<String>(
                icon: Icon(Icons.more_vert_rounded,
                    size: 18, color: dimColor(context)),
                onSelected: (String v) {
                  if (v == 'remove') onRemove();
                },
                itemBuilder: (BuildContext c) => <PopupMenuEntry<String>>[
                  PopupMenuItem<String>(
                    value: 'remove',
                    child: Text(I18n.t('احذف التمرين', 'Remove exercise')),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              const SizedBox(width: 30),
              Expanded(
                child: Text(
                  I18n.t('الوزن ($unit)', 'Weight ($unit)'),
                  style: TextStyle(fontSize: 10.5, color: dimColor(context)),
                ),
              ),
              SizedBox(
                width: 58,
                child: Text(
                  I18n.t('عدّات', 'Reps'),
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 10.5, color: dimColor(context)),
                ),
              ),
              const SizedBox(width: 46),
            ],
          ),
          ...List<Widget>.generate(entry.sets.length, (int i) {
            final SetLog set = entry.sets[i];
            final String key = '${entry.exerciseId}#$i';
            return Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: <Widget>[
                  SizedBox(
                    width: 30,
                    child: Text(
                      '${i + 1}',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: set.done ? C.orange : dimColor(context),
                      ),
                    ),
                  ),
                  Expanded(
                    child: SizedBox(
                      height: 40,
                      child: TextField(
                        controller: ctl(
                          key,
                          set.weight == 0 ? '' : num1(fromKg(set.weight, unit)),
                        ),
                        keyboardType:
                            const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: <TextInputFormatter>[
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                        ],
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w600),
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 10),
                          hintText: '0',
                          filled: true,
                          fillColor: set.done
                              ? C.orange.withOpacity(0.07)
                              : deepColor(context),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: lineColor(context)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: lineColor(context)),
                          ),
                        ),
                        onChanged: (String v) {
                          final double val =
                              double.tryParse(v.replaceAll(',', '.')) ?? 0;
                          set.weight = toKg(val, unit);
                          onChanged();
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 58,
                    height: 40,
                    child: TextField(
                      controller: ctl('$key-r', '${set.reps}'),
                      keyboardType: TextInputType.number,
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w600),
                      decoration: InputDecoration(
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(vertical: 10),
                        filled: true,
                        fillColor: set.done
                            ? C.orange.withOpacity(0.07)
                            : deepColor(context),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: lineColor(context)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: lineColor(context)),
                        ),
                      ),
                      onChanged: (String v) {
                        set.reps = int.tryParse(v) ?? 0;
                        onChanged();
                      },
                    ),
                  ),
                  const SizedBox(width: 6),
                  SizedBox(
                    width: 40,
                    height: 40,
                    child: Material(
                      color: set.done
                          ? C.green.withOpacity(0.16)
                          : deepColor(context),
                      borderRadius: BorderRadius.circular(10),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => onToggle(set),
                        child: Icon(
                          set.done
                              ? Icons.check_rounded
                              : Icons.check_outlined,
                          size: 20,
                          color: set.done ? C.green : dimColor(context),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 4),
          Row(
            children: <Widget>[
              TextButton.icon(
                onPressed: onAddSet,
                icon: const Icon(Icons.add_rounded, size: 16),
                label: Text(I18n.t('مجموعة', 'Set')),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(0, 32),
                ),
              ),
              const Spacer(),
              if (entry.sets.isNotEmpty)
                TextButton(
                  onPressed: () => onRemoveSet(entry.sets.length - 1),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: const Size(0, 32),
                    foregroundColor: dimColor(context),
                  ),
                  child: Text(I18n.t('احذف آخر مجموعة', 'Remove last set'),
                      style: const TextStyle(fontSize: 11.5)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummarySheet extends StatelessWidget {
  const _SummarySheet({required this.records});

  final List<PersonalRecord> records;

  @override
  Widget build(BuildContext context) {
    final AppStore store = StoreScope.of(context);
    final Session? s = store.sessionsDesc.isEmpty ? null : store.sessionsDesc.first;
    final String unit = store.settings.unit;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: C.green.withOpacity(0.16),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_rounded, color: C.green, size: 30),
          ),
          const SizedBox(height: 12),
          Text(
            I18n.t('تم حفظ الحصة', 'Session saved'),
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          if (s != null)
            Row(
              children: <Widget>[
                Expanded(
                  child: StatTile(
                    label: I18n.t('مجموعات', 'Sets'),
                    value: '${s.doneSets}',
                    color: C.orange,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: StatTile(
                    label: I18n.t('حجم', 'Volume'),
                    value: volumeText(s.volume, unit),
                    color: C.blue,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: StatTile(
                    label: I18n.t('مدة', 'Time'),
                    value: fmtDuration(s.durationSec),
                    color: C.violet,
                  ),
                ),
              ],
            ),
          if (records.isNotEmpty) ...<Widget>[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: C.amber.withOpacity(0.10),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: C.amber.withOpacity(0.35)),
              ),
              child: Column(
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const Icon(Icons.emoji_events_rounded,
                          color: C.amber, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        I18n.t('أرقام قياسية جديدة', 'New personal records'),
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ...records.map((PersonalRecord r) {
                    final Exercise? ex = store.exercise(r.exerciseId);
                    return Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              ex == null ? r.exerciseId : ex.name(I18n.isAr),
                              style: const TextStyle(fontSize: 12.5),
                            ),
                          ),
                          Text(
                            '${num1(fromKg(r.weight, unit))} ${I18n.unit(unit)} × ${r.reps}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: C.amber,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(I18n.t('تمام', 'Done')),
            ),
          ),
        ],
      ),
    );
  }
}

IconData iconForGroup(String group) {
  switch (group) {
    case 'chest':
      return Icons.fitness_center_rounded;
    case 'back':
      return Icons.accessibility_new_rounded;
    case 'shoulders':
      return Icons.sports_gymnastics_rounded;
    case 'biceps':
      return Icons.front_hand_rounded;
    case 'triceps':
      return Icons.back_hand_rounded;
    case 'legs':
      return Icons.directions_walk_rounded;
    case 'glutes':
      return Icons.airline_seat_legroom_extra_rounded;
    case 'calves':
      return Icons.sports_soccer_rounded;
    case 'core':
      return Icons.self_improvement_rounded;
    case 'forearms':
      return Icons.pan_tool_rounded;
    case 'traps':
      return Icons.arrow_upward_rounded;
    case 'fullbody':
      return Icons.sports_mma_rounded;
    case 'cardio':
      return Icons.favorite_rounded;
  }
  return Icons.fitness_center_rounded;
}
