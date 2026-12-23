/// Data model for تَمرين. Everything is plain JSON so the whole database is one
/// file on the device, and a backup is that file copied out.

class Exercise {
  const Exercise({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.group,
    required this.howAr,
    required this.howEn,
    this.secondary = const <String>[],
    this.equipment = 'barbell',
    this.custom = false,
  });

  final String id;
  final String nameAr;
  final String nameEn;
  final String group;
  final List<String> secondary;
  final String equipment;
  final String howAr;
  final String howEn;
  final bool custom;

  String name(bool ar) => ar ? nameAr : nameEn;
  String how(bool ar) => ar ? howAr : howEn;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'nameAr': nameAr,
        'nameEn': nameEn,
        'group': group,
        'secondary': secondary,
        'equipment': equipment,
        'howAr': howAr,
        'howEn': howEn,
        'custom': custom,
      };

  factory Exercise.fromJson(Map<String, dynamic> j) => Exercise(
        id: j['id'] as String,
        nameAr: (j['nameAr'] ?? '') as String,
        nameEn: (j['nameEn'] ?? '') as String,
        group: (j['group'] ?? 'chest') as String,
        secondary: ((j['secondary'] ?? <dynamic>[]) as List<dynamic>)
            .map((dynamic e) => e as String)
            .toList(),
        equipment: (j['equipment'] ?? 'barbell') as String,
        howAr: (j['howAr'] ?? '') as String,
        howEn: (j['howEn'] ?? '') as String,
        custom: (j['custom'] ?? false) as bool,
      );
}

/// One exercise slot inside a program day: how many sets, how many reps, rest.
class ProgramExercise {
  ProgramExercise({
    required this.exerciseId,
    this.sets = 3,
    this.reps = '10',
    this.restSec = 90,
    this.note = '',
  });

  final String exerciseId;
  final int sets;
  final String reps;
  final int restSec;
  final String note;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'exerciseId': exerciseId,
        'sets': sets,
        'reps': reps,
        'restSec': restSec,
        'note': note,
      };

  factory ProgramExercise.fromJson(Map<String, dynamic> j) => ProgramExercise(
        exerciseId: j['exerciseId'] as String,
        sets: (j['sets'] ?? 3) as int,
        reps: (j['reps'] ?? '10').toString(),
        restSec: (j['restSec'] ?? 90) as int,
        note: (j['note'] ?? '') as String,
      );
}

class ProgramDay {
  ProgramDay({
    required this.id,
    required this.name,
    required this.exercises,
    List<String>? groups,
  }) : groups = groups ?? <String>[];

  final String id;
  String name;
  final List<ProgramExercise> exercises;
  final List<String> groups;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'exercises': exercises.map((ProgramExercise e) => e.toJson()).toList(),
        'groups': groups,
      };

  factory ProgramDay.fromJson(Map<String, dynamic> j) => ProgramDay(
        id: j['id'] as String,
        name: (j['name'] ?? '') as String,
        exercises: ((j['exercises'] ?? <dynamic>[]) as List<dynamic>)
            .map((dynamic e) => ProgramExercise.fromJson(e as Map<String, dynamic>))
            .toList(),
        groups: ((j['groups'] ?? <dynamic>[]) as List<dynamic>)
            .map((dynamic e) => e as String)
            .toList(),
      );
}

class Program {
  Program({
    required this.id,
    required this.name,
    required this.days,
    this.note = '',
    this.createdAt = 0,
  });

  final String id;
  String name;
  String note;
  final List<ProgramDay> days;
  final int createdAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'note': note,
        'days': days.map((ProgramDay d) => d.toJson()).toList(),
        'createdAt': createdAt,
      };

  factory Program.fromJson(Map<String, dynamic> j) => Program(
        id: j['id'] as String,
        name: (j['name'] ?? '') as String,
        note: (j['note'] ?? '') as String,
        createdAt: (j['createdAt'] ?? 0) as int,
        days: ((j['days'] ?? <dynamic>[]) as List<dynamic>)
            .map((dynamic e) => ProgramDay.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

/// One logged set.
class SetLog {
  SetLog({this.weight = 0, this.reps = 0, this.done = false});

  double weight;
  int reps;
  bool done;

  double get volume => weight * reps;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'weight': weight,
        'reps': reps,
        'done': done,
      };

  factory SetLog.fromJson(Map<String, dynamic> j) => SetLog(
        weight: ((j['weight'] ?? 0) as num).toDouble(),
        reps: ((j['reps'] ?? 0) as num).toInt(),
        done: (j['done'] ?? false) as bool,
      );
}

class SessionEntry {
  SessionEntry({
    required this.exerciseId,
    required this.sets,
    this.note = '',
  });

  final String exerciseId;
  final List<SetLog> sets;
  String note;

  double get volume =>
      sets.where((SetLog s) => s.done).fold(0, (double a, SetLog s) => a + s.volume);
  int get doneSets => sets.where((SetLog s) => s.done).length;
  double get topWeight => sets.fold(0, (double a, SetLog s) => s.weight > a ? s.weight : a);
  int get topReps => sets.fold(0, (int a, SetLog s) => s.reps > a ? s.reps : a);

  /// Best single set of this entry, by weight then reps.
  SetLog? get bestSet {
    SetLog? best;
    for (final SetLog s in sets) {
      if (!s.done || s.reps <= 0) continue;
      if (best == null ||
          s.weight > best.weight ||
          (s.weight == best.weight && s.reps > best.reps)) {
        best = s;
      }
    }
    return best;
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'exerciseId': exerciseId,
        'sets': sets.map((SetLog s) => s.toJson()).toList(),
        'note': note,
      };

  factory SessionEntry.fromJson(Map<String, dynamic> j) => SessionEntry(
        exerciseId: j['exerciseId'] as String,
        sets: ((j['sets'] ?? <dynamic>[]) as List<dynamic>)
            .map((dynamic e) => SetLog.fromJson(e as Map<String, dynamic>))
            .toList(),
        note: (j['note'] ?? '') as String,
      );
}

class Session {
  Session({
    required this.id,
    required this.date,
    required this.name,
    List<SessionEntry>? entries,
    this.programId = '',
    this.dayId = '',
    this.durationSec = 0,
    this.note = '',
  }) : entries = entries ?? <SessionEntry>[];

  final String id;

  /// Milliseconds since epoch, at local midnight of the training day.
  int date;
  String name;
  String programId;
  String dayId;
  final List<SessionEntry> entries;
  int durationSec;
  String note;

  double get volume => entries.fold(0, (double a, SessionEntry e) => a + e.volume);
  int get doneSets =>
      entries.fold(0, (int a, SessionEntry e) => a + e.doneSets);
  int get totalReps => entries.fold(
      0,
      (int a, SessionEntry e) => a +
          e.sets
              .where((SetLog s) => s.done)
              .fold(0, (int b, SetLog s) => b + s.reps));
  int get exerciseCount => entries.where((SessionEntry e) => e.doneSets > 0).length;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'date': date,
        'name': name,
        'programId': programId,
        'dayId': dayId,
        'entries': entries.map((SessionEntry e) => e.toJson()).toList(),
        'durationSec': durationSec,
        'note': note,
      };

  factory Session.fromJson(Map<String, dynamic> j) => Session(
        id: j['id'] as String,
        date: (j['date'] ?? 0) as int,
        name: (j['name'] ?? '') as String,
        programId: (j['programId'] ?? '') as String,
        dayId: (j['dayId'] ?? '') as String,
        durationSec: (j['durationSec'] ?? 0) as int,
        note: (j['note'] ?? '') as String,
        entries: ((j['entries'] ?? <dynamic>[]) as List<dynamic>)
            .map((dynamic e) => SessionEntry.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

/// Body weight, optional body fat, tape measurements and a progress photo.
class BodyLog {
  BodyLog({
    required this.id,
    required this.date,
    this.weightKg = 0,
    this.bodyFat = 0,
    Map<String, double>? measures,
    this.photoPath = '',
    this.note = '',
  }) : measures = measures ?? <String, double>{};

  final String id;
  final int date;
  final double weightKg;
  final double bodyFat;

  /// Keys: chest, waist, hips, arm, thigh, neck, calf, shoulders.
  final Map<String, double> measures;
  final String photoPath;
  final String note;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'date': date,
        'weightKg': weightKg,
        'bodyFat': bodyFat,
        'measures': measures,
        'photoPath': photoPath,
        'note': note,
      };

  factory BodyLog.fromJson(Map<String, dynamic> j) => BodyLog(
        id: j['id'] as String,
        date: (j['date'] ?? 0) as int,
        weightKg: ((j['weightKg'] ?? 0) as num).toDouble(),
        bodyFat: ((j['bodyFat'] ?? 0) as num).toDouble(),
        photoPath: (j['photoPath'] ?? '') as String,
        note: (j['note'] ?? '') as String,
        measures: ((j['measures'] ?? <String, dynamic>{}) as Map<String, dynamic>)
            .map((String k, dynamic v) => MapEntry<String, double>(k, (v as num).toDouble())),
      );
}

class Settings {
  Settings({
    this.lang = 'ar',
    this.theme = 'dark',
    this.unit = 'kg',
    this.restSec = 90,
    this.activeProgramId = '',
  });

  String lang;
  String theme; // dark | light | system
  String unit; // kg | lb
  int restSec;
  String activeProgramId;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'lang': lang,
        'theme': theme,
        'unit': unit,
        'restSec': restSec,
        'activeProgramId': activeProgramId,
      };

  factory Settings.fromJson(Map<String, dynamic> j) => Settings(
        lang: (j['lang'] ?? 'ar') as String,
        theme: (j['theme'] ?? 'dark') as String,
        unit: (j['unit'] ?? 'kg') as String,
        restSec: (j['restSec'] ?? 90) as int,
        activeProgramId: (j['activeProgramId'] ?? '') as String,
      );
}

/// A personal record for one exercise.
class PersonalRecord {
  PersonalRecord({
    required this.exerciseId,
    required this.weight,
    required this.reps,
    required this.date,
  });

  final String exerciseId;
  final double weight;
  final int reps;
  final int date;

  double get oneRm => reps <= 1 ? weight : weight * (1 + reps / 30.0);
}
