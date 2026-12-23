import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'exercise_db.dart';
import 'models.dart';
import 'storage.dart';
import 'util.dart';

class StrengthPoint {
  StrengthPoint(this.date, this.top, this.oneRm, this.volume, this.reps);
  final int date;
  final double top;
  final double oneRm;
  final double volume;
  final int reps;
}

class PeriodStats {
  int sessions = 0;
  double volume = 0;
  int duration = 0;
  int sets = 0;
  int reps = 0;
  int planned = 0;
  Map<String, int> groupSets = <String, int>{};

  double get adherence => planned <= 0 ? 0 : (sessions / planned).clamp(0.0, 1.0);
}

/// The whole app state. One instance, listened to by every screen.
class AppStore extends ChangeNotifier {
  AppStore._();

  static final AppStore instance = AppStore._();

  final Storage _storage = createStorage();

  bool ready = false;
  Settings settings = Settings();
  List<Exercise> customExercises = <Exercise>[];
  List<Program> programs = <Program>[];
  List<Session> sessions = <Session>[];
  List<BodyLog> bodyLogs = <BodyLog>[];

  Session? active;
  int activeStartedAt = 0;

  Timer? _saveTimer;

  // ---------------------------------------------------------------- lifecycle

  Future<void> load() async {
    try {
      final String? raw = await _storage.read();
      if (raw != null && raw.trim().isNotEmpty) {
        final Map<String, dynamic> j = jsonDecode(raw) as Map<String, dynamic>;
        settings = Settings.fromJson(
            (j['settings'] ?? <String, dynamic>{}) as Map<String, dynamic>);
        customExercises = ((j['custom'] ?? <dynamic>[]) as List<dynamic>)
            .map((dynamic e) => Exercise.fromJson(e as Map<String, dynamic>))
            .toList();
        programs = ((j['programs'] ?? <dynamic>[]) as List<dynamic>)
            .map((dynamic e) => Program.fromJson(e as Map<String, dynamic>))
            .toList();
        sessions = ((j['sessions'] ?? <dynamic>[]) as List<dynamic>)
            .map((dynamic e) => Session.fromJson(e as Map<String, dynamic>))
            .toList();
        bodyLogs = ((j['body'] ?? <dynamic>[]) as List<dynamic>)
            .map((dynamic e) => BodyLog.fromJson(e as Map<String, dynamic>))
            .toList();
        if (j['active'] != null) {
          active = Session.fromJson(j['active'] as Map<String, dynamic>);
          activeStartedAt = (j['activeStartedAt'] ?? 0) as int;
        }
      }
    } catch (_) {
      // A corrupt file must never block the app: start clean instead.
      programs = <Program>[];
    }
    if (programs.isEmpty) {
      programs = starterPrograms();
    }
    if (settings.activeProgramId.isEmpty && programs.isNotEmpty) {
      settings.activeProgramId = programs.first.id;
    }
    ready = true;
    notifyListeners();
  }

  void _touch() {
    notifyListeners();
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 350), saveNow);
  }

  Future<void> saveNow() async {
    _saveTimer?.cancel();
    final Map<String, dynamic> j = <String, dynamic>{
      'v': 1,
      'settings': settings.toJson(),
      'custom': customExercises.map((Exercise e) => e.toJson()).toList(),
      'programs': programs.map((Program p) => p.toJson()).toList(),
      'sessions': sessions.map((Session s) => s.toJson()).toList(),
      'body': bodyLogs.map((BodyLog b) => b.toJson()).toList(),
      if (active != null) 'active': active!.toJson(),
      'activeStartedAt': activeStartedAt,
    };
    await _storage.write(jsonEncode(j));
  }

  // --------------------------------------------------------------- exercises

  List<Exercise> get exercises => <Exercise>[...exerciseLibrary, ...customExercises];

  Exercise? exercise(String id) {
    for (final Exercise e in exercises) {
      if (e.id == id) return e;
    }
    return null;
  }

  String exName(String id) {
    final Exercise? e = exercise(id);
    if (e == null) return id;
    return e.name(_langIsAr);
  }

  void addCustomExercise(Exercise e) {
    customExercises.add(e);
    _touch();
  }

  void deleteCustomExercise(String id) {
    customExercises.removeWhere((Exercise e) => e.id == id);
    _touch();
  }

  // ---------------------------------------------------------------- programs

  Program? program(String id) {
    for (final Program p in programs) {
      if (p.id == id) return p;
    }
    return null;
  }

  Program? get activeProgram {
    final Program? p = program(settings.activeProgramId);
    if (p != null) return p;
    return programs.isEmpty ? null : programs.first;
  }

  void setActiveProgram(String id) {
    settings.activeProgramId = id;
    _touch();
  }

  void upsertProgram(Program p) {
    final int i = programs.indexWhere((Program x) => x.id == p.id);
    if (i >= 0) {
      programs[i] = p;
    } else {
      programs.add(p);
    }
    if (settings.activeProgramId.isEmpty) settings.activeProgramId = p.id;
    _touch();
  }

  void deleteProgram(String id) {
    programs.removeWhere((Program p) => p.id == id);
    if (settings.activeProgramId == id) {
      settings.activeProgramId = programs.isEmpty ? '' : programs.first.id;
    }
    _touch();
  }

  /// Which day of the active program comes next: after the last session of that
  /// program, or the first day when nothing has been logged yet.
  int nextDayIndex() {
    final Program? p = activeProgram;
    if (p == null || p.days.isEmpty) return 0;
    final List<Session> done = sessions
        .where((Session s) => s.programId == p.id && s.dayId.isNotEmpty)
        .toList()
      ..sort((Session a, Session b) => a.date.compareTo(b.date));
    if (done.isEmpty) return 0;
    final String lastDay = done.last.dayId;
    final int idx = p.days.indexWhere((ProgramDay d) => d.id == lastDay);
    if (idx < 0) return 0;
    return (idx + 1) % p.days.length;
  }

  ProgramDay? get nextDay {
    final Program? p = activeProgram;
    if (p == null || p.days.isEmpty) return null;
    return p.days[nextDayIndex()];
  }

  bool trainedToday() {
    final int t = today();
    return sessions.any((Session s) => dayStart(s.date) == t);
  }

  // ---------------------------------------------------------------- sessions

  List<Session> get sessionsDesc =>
      List<Session>.from(sessions)..sort((Session a, Session b) => b.date.compareTo(a.date));

  List<Session> sessionsIn(int from, int to) => sessions
      .where((Session s) => s.date >= from && s.date <= to)
      .toList()
    ..sort((Session a, Session b) => a.date.compareTo(b.date));

  void startSession({Program? program, ProgramDay? day, String? name}) {
    final Session s = Session(
      id: id(),
      date: today(),
      name: name ?? day?.name ?? I18nAr('حصة حرة', 'Free session'),
      programId: program?.id ?? '',
      dayId: day?.id ?? '',
    );
    if (day != null) {
      for (final ProgramExercise pe in day.exercises) {
        final SessionEntry entry = SessionEntry(
          exerciseId: pe.exerciseId,
          sets: List<SetLog>.generate(
            pe.sets,
            (int i) => SetLog(
              weight: lastWeight(pe.exerciseId),
              reps: _firstReps(pe.reps),
            ),
          ),
          note: pe.note,
        );
        s.entries.add(entry);
      }
    }
    active = s;
    activeStartedAt = DateTime.now().millisecondsSinceEpoch;
    _touch();
  }

  void startEmptySession() {
    startSession(name: I18nAr('حصة حرة', 'Free session'));
  }

  void cancelSession() {
    active = null;
    activeStartedAt = 0;
    _touch();
  }

  /// Marks every set that has reps entered as done, stores the session and
  /// returns the personal records it just set.
  List<PersonalRecord> finishSession(int durationSec) {
    final Session? s = active;
    if (s == null) return <PersonalRecord>[];
    for (final SessionEntry e in s.entries) {
      for (final SetLog set in e.sets) {
        if (set.reps > 0) set.done = true;
      }
    }
    s.entries.removeWhere((SessionEntry e) => e.doneSets == 0);
    final Map<String, PersonalRecord> before = prs;
    final List<PersonalRecord> fresh = <PersonalRecord>[];
    for (final SessionEntry e in s.entries) {
      final SetLog? best = e.bestSet;
      if (best == null) continue;
      final PersonalRecord? old = before[e.exerciseId];
      final bool better = old == null ||
          best.weight > old.weight ||
          (best.weight == old.weight && best.reps > old.reps);
      if (better) {
        fresh.add(PersonalRecord(
          exerciseId: e.exerciseId,
          weight: best.weight,
          reps: best.reps,
          date: s.date,
        ));
      }
    }
    s.durationSec = durationSec;
    sessions.add(s);
    active = null;
    activeStartedAt = 0;
    _touch();
    return fresh;
  }

  void deleteSession(String id) {
    sessions.removeWhere((Session s) => s.id == id);
    _touch();
  }

  double lastWeight(String exerciseId) {
    final SessionEntry? e = lastEntryOf(exerciseId);
    if (e == null) return 0;
    return e.topWeight;
  }

  SessionEntry? lastEntryOf(String exerciseId) {
    final List<Session> list = sessionsDesc;
    for (final Session s in list) {
      for (final SessionEntry e in s.entries) {
        if (e.exerciseId == exerciseId && e.doneSets > 0) return e;
      }
    }
    return null;
  }

  int _firstReps(String reps) {
    final Match? m = RegExp(r'\d+').firstMatch(reps);
    if (m == null) return 10;
    return int.tryParse(m.group(0)!) ?? 10;
  }

  // ------------------------------------------------------------------- stats

  Map<String, PersonalRecord> get prs {
    final Map<String, PersonalRecord> map = <String, PersonalRecord>{};
    for (final Session s in sessions) {
      for (final SessionEntry e in s.entries) {
        final SetLog? b = e.bestSet;
        if (b == null) continue;
        final PersonalRecord? cur = map[e.exerciseId];
        if (cur == null ||
            b.weight > cur.weight ||
            (b.weight == cur.weight && b.reps > cur.reps)) {
          map[e.exerciseId] = PersonalRecord(
            exerciseId: e.exerciseId,
            weight: b.weight,
            reps: b.reps,
            date: s.date,
          );
        }
      }
    }
    return map;
  }

  PersonalRecord? pr(String exerciseId) => prs[exerciseId];

  List<StrengthPoint> strengthSeries(String exerciseId) {
    final List<StrengthPoint> out = <StrengthPoint>[];
    final List<Session> list = sessionsDesc.reversed.toList();
    for (final Session s in list) {
      for (final SessionEntry e in s.entries) {
        if (e.exerciseId != exerciseId) continue;
        final SetLog? b = e.bestSet;
        if (b == null) continue;
        out.add(StrengthPoint(s.date, b.weight, oneRm(b.weight, b.reps), e.volume, b.reps));
      }
    }
    return out;
  }

  List<Session> historyOf(String exerciseId) {
    final List<Session> out = <Session>[];
    for (final Session s in sessionsDesc) {
      if (s.entries.any((SessionEntry e) => e.exerciseId == exerciseId && e.doneSets > 0)) {
        out.add(s);
      }
    }
    return out;
  }

  PeriodStats stats(int from, int to) {
    final PeriodStats st = PeriodStats();
    for (final Session s in sessionsIn(from, to)) {
      st.sessions += 1;
      st.volume += s.volume;
      st.duration += s.durationSec;
      st.sets += s.doneSets;
      st.reps += s.totalReps;
      for (final SessionEntry e in s.entries) {
        final Exercise? ex = exercise(e.exerciseId);
        if (ex == null) continue;
        st.groupSets[ex.group] = (st.groupSets[ex.group] ?? 0) + e.doneSets;
      }
    }
    final int days = daysBetween(from, to) + 1;
    final int perWeek = activeProgram?.days.length ?? 3;
    st.planned = ((days / 7.0) * perWeek).round();
    return st;
  }

  List<double> weeklyVolumes(int weeks) {
    final List<double> out = <double>[];
    final int thisWeek = weekStart(today());
    for (int i = weeks - 1; i >= 0; i--) {
      final int start = thisWeek - i * 7 * 86400000;
      final int end = start + 6 * 86400000;
      double v = 0;
      for (final Session s in sessions) {
        if (s.date >= start && s.date <= end) v += s.volume;
      }
      out.add(v);
    }
    return out;
  }

  List<int> weeklySessionCounts(int weeks) {
    final List<int> out = <int>[];
    final int thisWeek = weekStart(today());
    for (int i = weeks - 1; i >= 0; i--) {
      final int start = thisWeek - i * 7 * 86400000;
      final int end = start + 6 * 86400000;
      out.add(sessions.where((Session s) => s.date >= start && s.date <= end).length);
    }
    return out;
  }

  int get sessionsThisWeek {
    final int start = weekStart(today());
    return sessions.where((Session s) => s.date >= start).length;
  }

  int get streakWeeks {
    int count = 0;
    int start = weekStart(today());
    while (true) {
      final int end = start + 6 * 86400000;
      final bool any = sessions.any((Session s) => s.date >= start && s.date <= end);
      if (!any) {
        if (count == 0 && start == weekStart(today())) {
          // current week can still be empty without breaking a streak
        } else {
          break;
        }
      } else {
        count += 1;
      }
      start -= 7 * 86400000;
      if (count > 260) break;
    }
    return count;
  }

  // -------------------------------------------------------------------- body

  List<BodyLog> get bodyDesc =>
      List<BodyLog>.from(bodyLogs)..sort((BodyLog a, BodyLog b) => b.date.compareTo(a.date));

  BodyLog? get latestBody => bodyDesc.isEmpty ? null : bodyDesc.first;

  void addBodyLog(BodyLog b) {
    bodyLogs.add(b);
    _touch();
  }

  void deleteBodyLog(String id) {
    bodyLogs.removeWhere((BodyLog b) => b.id == id);
    _touch();
  }

  Future<String> storePhoto(String sourcePath) => _storage.savePhoto(sourcePath);

  // ---------------------------------------------------------------- settings

  void setLang(String v) {
    settings.lang = v;
    _touch();
  }

  void setTheme(String v) {
    settings.theme = v;
    _touch();
  }

  void setUnit(String v) {
    settings.unit = v;
    _touch();
  }

  void setRest(int v) {
    settings.restSec = v;
    _touch();
  }

  // ------------------------------------------------------------------ backup

  String exportJson() => const JsonEncoder.withIndent('  ').convert(<String, dynamic>{
        'v': 1,
        'exportedAt': DateTime.now().toIso8601String(),
        'settings': settings.toJson(),
        'custom': customExercises.map((Exercise e) => e.toJson()).toList(),
        'programs': programs.map((Program p) => p.toJson()).toList(),
        'sessions': sessions.map((Session s) => s.toJson()).toList(),
        'body': bodyLogs.map((BodyLog b) => b.toJson()).toList(),
      });

  Future<bool> importJson(String raw) async {
    try {
      final Map<String, dynamic> j = jsonDecode(raw) as Map<String, dynamic>;
      if (!j.containsKey('programs') && !j.containsKey('sessions')) return false;
      settings = Settings.fromJson(
          (j['settings'] ?? <String, dynamic>{}) as Map<String, dynamic>);
      customExercises = ((j['custom'] ?? <dynamic>[]) as List<dynamic>)
          .map((dynamic e) => Exercise.fromJson(e as Map<String, dynamic>))
          .toList();
      programs = ((j['programs'] ?? <dynamic>[]) as List<dynamic>)
          .map((dynamic e) => Program.fromJson(e as Map<String, dynamic>))
          .toList();
      sessions = ((j['sessions'] ?? <dynamic>[]) as List<dynamic>)
          .map((dynamic e) => Session.fromJson(e as Map<String, dynamic>))
          .toList();
      bodyLogs = ((j['body'] ?? <dynamic>[]) as List<dynamic>)
          .map((dynamic e) => BodyLog.fromJson(e as Map<String, dynamic>))
          .toList();
      await saveNow();
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> wipe() async {
    programs = starterPrograms();
    sessions = <Session>[];
    bodyLogs = <BodyLog>[];
    customExercises = <Exercise>[];
    active = null;
    activeStartedAt = 0;
    settings = Settings(activeProgramId: programs.first.id);
    await saveNow();
    notifyListeners();
  }
}

/// Small helper so the store can name things in the current language without
/// importing the widget layer.
String I18nAr(String ar, String en) => _langIsAr ? ar : en;

bool _langIsAr = true;

void setStoreLang(String lang) {
  _langIsAr = lang == 'ar';
}
