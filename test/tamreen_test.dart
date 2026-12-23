import 'package:flutter_test/flutter_test.dart';
import 'package:tamreen/exercise_db.dart';
import 'package:tamreen/models.dart';

void main() {
  test('the exercise library has unique ids and real content', () {
    final Set<String> ids = <String>{};
    for (final Exercise e in exerciseLibrary) {
      expect(ids.add(e.id), isTrue, reason: 'duplicate id ${e.id}');
      expect(e.nameAr.trim().isNotEmpty, isTrue);
      expect(e.nameEn.trim().isNotEmpty, isTrue);
      expect(e.howAr.trim().isNotEmpty, isTrue);
    }
    expect(exerciseLibrary.length, greaterThan(50));
  });

  test('starter programs only reference exercises that exist', () {
    for (final Program p in starterPrograms()) {
      expect(p.days, isNotEmpty);
      for (final ProgramDay d in p.days) {
        expect(d.exercises, isNotEmpty);
        for (final ProgramExercise pe in d.exercises) {
          expect(builtInExercise(pe.exerciseId), isNotNull,
              reason: '${p.name} / ${d.name} uses ${pe.exerciseId}');
          expect(pe.sets, greaterThan(0));
        }
      }
    }
  });

  test('session volume counts finished sets only', () {
    final Session s = Session(
      id: 's',
      date: 0,
      name: 'day',
      entries: <SessionEntry>[
        SessionEntry(exerciseId: 'bench_press', sets: <SetLog>[
          SetLog(weight: 60, reps: 8, done: true),
          SetLog(weight: 60, reps: 8, done: true),
          SetLog(weight: 62.5, reps: 6, done: false),
        ]),
      ],
    );
    expect(s.volume, 960);
    expect(s.doneSets, 2);
    expect(s.entries.first.bestSet!.weight, 60);
  });
}
