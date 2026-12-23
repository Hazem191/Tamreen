import 'db/lower.dart';
import 'db/upper.dart';
import 'models.dart';

/// The built-in library: everything ships inside the APK, nothing is downloaded.
final List<Exercise> exerciseLibrary = <Exercise>[
  ...upperExercises,
  ...lowerExercises,
];

Exercise? builtInExercise(String id) {
  for (final Exercise e in exerciseLibrary) {
    if (e.id == id) return e;
  }
  return null;
}

ProgramExercise pe(String id, int sets, String reps, int rest) =>
    ProgramExercise(exerciseId: id, sets: sets, reps: reps, restSec: rest);

/// Three ready-made programs so the first screen is never empty. The user can
/// edit or delete any of them.
List<Program> starterPrograms() {
  final int now = DateTime.now().millisecondsSinceEpoch;
  return <Program>[
    Program(
      id: 'p_full3',
      name: 'جسم كامل — ٣ أيام',
      note: 'أفضل بداية: ثلاث حصص في الأسبوع تشمل الجسم كله.',
      createdAt: now,
      days: <ProgramDay>[
        ProgramDay(
          id: 'p_full3_a',
          name: 'اليوم أ',
          groups: <String>['legs', 'chest', 'back', 'core'],
          exercises: <ProgramExercise>[
            pe('squat', 3, '8-10', 120),
            pe('bench_press', 3, '8-10', 120),
            pe('barbell_row', 3, '10', 90),
            pe('db_shoulder_press', 3, '10', 90),
            pe('plank', 3, '45 ث', 60),
          ],
        ),
        ProgramDay(
          id: 'p_full3_b',
          name: 'اليوم ب',
          groups: <String>['legs', 'back', 'chest', 'biceps', 'core'],
          exercises: <ProgramExercise>[
            pe('romanian_deadlift', 3, '10', 120),
            pe('lat_pulldown', 3, '10', 90),
            pe('incline_db_press', 3, '10', 90),
            pe('db_curl', 3, '12', 60),
            pe('hanging_leg_raise', 3, '12', 60),
          ],
        ),
        ProgramDay(
          id: 'p_full3_c',
          name: 'اليوم ج',
          groups: <String>['legs', 'shoulders', 'back', 'calves'],
          exercises: <ProgramExercise>[
            pe('lunge', 3, '12', 90),
            pe('ohp', 3, '8', 120),
            pe('seated_row', 3, '10', 90),
            pe('lateral_raise', 3, '15', 60),
            pe('calf_raise', 4, '15', 45),
          ],
        ),
      ],
    ),
    Program(
      id: 'p_ul4',
      name: 'علوي / سفلي — ٤ أيام',
      note: 'أربع حصص: يومان للجزء العلوي ويومان للسفلي.',
      createdAt: now,
      days: <ProgramDay>[
        ProgramDay(
          id: 'p_ul4_1',
          name: 'علوي أ',
          groups: <String>['chest', 'back', 'shoulders', 'triceps'],
          exercises: <ProgramExercise>[
            pe('bench_press', 4, '6-8', 150),
            pe('barbell_row', 4, '8', 120),
            pe('db_shoulder_press', 3, '10', 90),
            pe('barbell_curl', 3, '10', 60),
            pe('triceps_pushdown', 3, '12', 60),
          ],
        ),
        ProgramDay(
          id: 'p_ul4_2',
          name: 'سفلي أ',
          groups: <String>['legs', 'glutes', 'calves'],
          exercises: <ProgramExercise>[
            pe('squat', 4, '6-8', 180),
            pe('romanian_deadlift', 3, '10', 120),
            pe('leg_press', 3, '12', 90),
            pe('leg_curl', 3, '12', 60),
            pe('calf_raise', 4, '15', 45),
          ],
        ),
        ProgramDay(
          id: 'p_ul4_3',
          name: 'علوي ب',
          groups: <String>['chest', 'back', 'shoulders', 'biceps'],
          exercises: <ProgramExercise>[
            pe('incline_db_press', 4, '8-10', 120),
            pe('pullup', 4, '6-8', 120),
            pe('lateral_raise', 3, '15', 60),
            pe('hammer_curl', 3, '12', 60),
            pe('skull_crusher', 3, '12', 60),
          ],
        ),
        ProgramDay(
          id: 'p_ul4_4',
          name: 'سفلي ب',
          groups: <String>['legs', 'glutes', 'core'],
          exercises: <ProgramExercise>[
            pe('front_squat', 3, '8', 150),
            pe('hip_thrust', 3, '10', 120),
            pe('bulgarian_split', 3, '10', 90),
            pe('leg_extension', 3, '12', 60),
            pe('seated_calf', 3, '15', 45),
          ],
        ),
      ],
    ),
    Program(
      id: 'p_ppl3',
      name: 'دفع / سحب / أرجل',
      note: 'تقسيم كلاسيكي لثلاث حصص، لكل حصة مجموعة عضلية رئيسية.',
      createdAt: now,
      days: <ProgramDay>[
        ProgramDay(
          id: 'p_ppl3_push',
          name: 'دفع',
          groups: <String>['chest', 'shoulders', 'triceps'],
          exercises: <ProgramExercise>[
            pe('bench_press', 4, '8', 150),
            pe('ohp', 3, '8', 120),
            pe('incline_db_press', 3, '10', 90),
            pe('lateral_raise', 3, '15', 60),
            pe('triceps_pushdown', 3, '12', 60),
            pe('overhead_ext', 3, '12', 60),
          ],
        ),
        ProgramDay(
          id: 'p_ppl3_pull',
          name: 'سحب',
          groups: <String>['back', 'biceps', 'traps'],
          exercises: <ProgramExercise>[
            pe('deadlift', 3, '5', 180),
            pe('pullup', 4, '8', 120),
            pe('seated_row', 3, '10', 90),
            pe('face_pull', 3, '15', 60),
            pe('barbell_curl', 3, '10', 60),
            pe('hammer_curl', 3, '12', 60),
          ],
        ),
        ProgramDay(
          id: 'p_ppl3_legs',
          name: 'أرجل',
          groups: <String>['legs', 'glutes', 'calves', 'core'],
          exercises: <ProgramExercise>[
            pe('squat', 4, '8', 180),
            pe('leg_press', 3, '12', 90),
            pe('romanian_deadlift', 3, '10', 120),
            pe('leg_curl', 3, '12', 60),
            pe('calf_raise', 4, '15', 45),
            pe('cable_crunch', 3, '15', 45),
          ],
        ),
      ],
    ),
  ];
}
