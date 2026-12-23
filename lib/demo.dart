import 'package:flutter/foundation.dart';

import 'exercise_db.dart';
import 'models.dart';
import 'store.dart';
import 'util.dart';

/// Screenshot mode: the web build used to capture store screenshots boots
/// straight into one screen with realistic demo data. It is reachable only
/// from a URL query string on the web build, never from the Android app.
String demoShot() {
  if (!kIsWeb) return '';
  try {
    return Uri.base.queryParameters['shot'] ?? '';
  } catch (_) {
    return '';
  }
}

class DemoTarget {
  const DemoTarget(this.screen, this.lang, this.theme);
  final String screen;
  final String lang;
  final String theme;
}

DemoTarget targetFor(String shot) {
  switch (shot) {
    case 'home_light':
      return const DemoTarget('home', 'ar', 'light');
    case 'workout_ar':
      return const DemoTarget('workout', 'ar', 'dark');
    case 'workout_en':
      return const DemoTarget('workout', 'en', 'dark');
    case 'stats_ar':
      return const DemoTarget('stats', 'ar', 'light');
    case 'home_dark':
    default:
      return const DemoTarget('home', 'ar', 'dark');
  }
}

/// Fills the store with a believable training history so charts, records and
/// the workout screen have something to show. All content is generic gym data.
void seedDemo(AppStore store, String lang) {
  final int now = DateTime.now().millisecondsSinceEpoch;
  final int day = 86400000;
  store.programs = starterPrograms();
  final Program full = store.programs.first;
  if (lang == 'en') {
    full.name = 'Full body — 3 days';
    full.days[0].name = 'Day A';
    full.days[1].name = 'Day B';
    full.days[2].name = 'Day C';
  }
  store.settings.activeProgramId = full.id;

  final Map<String, List<double>> weights = <String, List<double>>{
    'squat': <double>[60, 62.5, 65, 70, 72.5, 75, 77.5, 80],
    'bench_press': <double>[45, 47.5, 50, 52.5, 55, 57.5, 60, 62.5],
    'barbell_row': <double>[40, 42.5, 45, 45, 47.5, 50, 50, 52.5],
    'db_shoulder_press': <double>[14, 16, 16, 18, 18, 20, 20, 22],
    'romanian_deadlift': <double>[50, 55, 60, 62.5, 65, 70, 72.5, 75],
    'lat_pulldown': <double>[45, 45, 50, 50, 55, 57.5, 60, 60],
    'incline_db_press': <double>[16, 18, 18, 20, 20, 22, 22, 24],
    'db_curl': <double>[10, 12, 12, 12, 14, 14, 14, 16],
    'hanging_leg_raise': <double>[0, 0, 0, 0, 0, 0, 0, 0],
    'lunge': <double>[10, 12, 12, 14, 14, 16, 16, 18],
    'ohp': <double>[30, 32.5, 35, 35, 37.5, 40, 40, 42.5],
    'seated_row': <double>[40, 42.5, 45, 47.5, 50, 50, 52.5, 55],
    'lateral_raise': <double>[6, 7, 7, 8, 8, 9, 9, 10],
    'calf_raise': <double>[40, 45, 45, 50, 50, 55, 60, 60],
  };

  final List<Session> sessions = <Session>[];
  // Eight sessions, one every three days, cycling through the three days.
  for (int i = 7; i >= 0; i--) {
    final ProgramDay d = full.days[(7 - i) % full.days.length];
    final int date = dayStart(now - (i * 3 + 2) * day);
    final Session s = Session(
      id: 'demo_$i',
      date: date,
      name: d.name,
      programId: full.id,
      dayId: d.id,
      durationSec: 3300 + (i % 3) * 420,
    );
    for (final ProgramExercise pe in d.exercises) {
      final List<double> series = weights[pe.exerciseId] ?? <double>[20, 20, 20, 20, 20, 20, 20, 20];
      final double base = series[7 - i];
      final List<SetLog> sets = <SetLog>[];
      for (int k = 0; k < pe.sets; k++) {
        final bool bw = base == 0;
        sets.add(SetLog(
          weight: bw ? 0 : base - (k == pe.sets - 1 && k > 1 ? 2.5 : 0),
          reps: bw ? 10 : (12 - k).clamp(6, 15),
          done: true,
        ));
      }
      s.entries.add(SessionEntry(exerciseId: pe.exerciseId, sets: sets));
    }
    sessions.add(s);
  }
  store.sessions = sessions;

  store.bodyLogs = <BodyLog>[
    for (int i = 5; i >= 0; i--)
      BodyLog(
        id: 'body_$i',
        date: dayStart(now - i * 7 * day),
        weightKg: 78.4 + (5 - i) * 0.42,
        bodyFat: 19.5 - (5 - i) * 0.35,
        measures: <String, double>{
          'chest': 102 + (5 - i) * 0.4,
          'waist': 84 - (5 - i) * 0.6,
          'arm': 34 + (5 - i) * 0.15,
          'thigh': 57 + (5 - i) * 0.2,
        },
      ),
  ];

  // A live session for the workout screenshots.
  final ProgramDay today = full.days[0];
  final Session live = Session(
    id: 'demo_live',
    date: dayStart(now),
    name: today.name,
    programId: full.id,
    dayId: today.id,
  );
  for (int i = 0; i < today.exercises.length; i++) {
    final ProgramExercise pe = today.exercises[i];
    final List<double> series = weights[pe.exerciseId] ?? <double>[20];
    final double base = series.last;
    final List<SetLog> sets = <SetLog>[];
    for (int k = 0; k < pe.sets; k++) {
      final bool done = i < 2 || (i == 2 && k < 2);
      sets.add(SetLog(
        weight: base,
        reps: base == 0 ? 10 : (10 - k).clamp(6, 12),
        done: done,
      ));
    }
    live.entries.add(SessionEntry(exerciseId: pe.exerciseId, sets: sets));
  }
  store.active = live;
  store.activeStartedAt = now - 38 * 60 * 1000;
  store.ready = true;
}
