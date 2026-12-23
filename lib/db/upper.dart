import '../models.dart';

/// Upper-body half of the built-in exercise library.
const List<Exercise> upperExercises = <Exercise>[
  Exercise(
    id: 'bench_press',
    nameAr: 'بنش برس بار',
    nameEn: 'Barbell bench press',
    group: 'chest',
    secondary: <String>['triceps', 'shoulders'],
    equipment: 'barbell',
    howAr:
        'استلقِ على البنش وثبّت القدمين على الأرض، وامسك البار أوسع من كتفيك قليلًا. أنزل البار ببطء حتى منتصف الصدر مع لمس بسيط، ثم ادفعه لأعلى مع الزفير دون فتح الكوعين للخارج.',
    howEn:
        'Lie on the bench with both feet planted and grip the bar slightly wider than your shoulders. Lower it under control to mid-chest, touch lightly, then press up while exhaling without flaring the elbows.',
  ),
  Exercise(
    id: 'incline_db_press',
    nameAr: 'ضغط دمبل مائل',
    nameEn: 'Incline dumbbell press',
    group: 'chest',
    secondary: <String>['shoulders', 'triceps'],
    equipment: 'dumbbell',
    howAr:
        'اضبط البنش على ميل ٣٠–٤٥ درجة وابدأ بالدمبل عند مستوى الصدر. ادفع لأعلى وللداخل قليلًا حتى يكاد الدمبلان يتلامسان، ثم أنزل ببطء مع الشعور بتمدد الصدر.',
    howEn:
        'Set the bench to a 30–45° incline and start with the dumbbells at chest level. Press up and slightly inward until they almost meet, then lower slowly feeling the chest stretch.',
  ),
  Exercise(
    id: 'db_fly',
    nameAr: 'تفريج دمبل',
    nameEn: 'Dumbbell fly',
    group: 'chest',
    secondary: <String>['shoulders'],
    equipment: 'dumbbell',
    howAr:
        'استلقِ على بنش مستوٍ والدمبلان فوق صدرك بكوع شبه مفرود. افتح الذراعين بقوس واسع حتى تشعر بالتمدد، ثم اجمع الدمبلين كأنك تعانق شيئًا.',
    howEn:
        'Lie on a flat bench with the dumbbells above your chest and a slight elbow bend. Open the arms in a wide arc until you feel the stretch, then bring them back together like a hug.',
  ),
  Exercise(
    id: 'cable_crossover',
    nameAr: 'كابل كروس',
    nameEn: 'Cable crossover',
    group: 'chest',
    secondary: <String>[],
    equipment: 'cable',
    howAr:
        'قف في منتصف الجهاز مع خطوة بسيطة للأمام وامسك المقبضين من أعلى. اسحب الكابلين لأسفل وللأمام حتى يتقابلا أمام صدرك، وثبّت لحظة ثم ارجع ببطء.',
    howEn:
        'Stand in the middle of the cable stack with a small forward step, handles high. Pull both handles down and forward until they meet in front of the chest, squeeze, then return slowly.',
  ),
  Exercise(
    id: 'pushup',
    nameAr: 'ضغط أرضي',
    nameEn: 'Push-up',
    group: 'chest',
    secondary: <String>['triceps', 'core'],
    equipment: 'bodyweight',
    howAr:
        'ضع يديك أوسع من كتفيك والجسم في خط مستقيم من الرأس للكعب. أنزل صدرك حتى يقترب من الأرض مع شد البطن، ثم ادفع لأعلى دون رفع الحوض.',
    howEn:
        'Hands slightly wider than your shoulders, body in one straight line from head to heels. Lower your chest toward the floor with the core braced, then push back up without lifting the hips.',
  ),
  Exercise(
    id: 'dips_chest',
    nameAr: 'غطس صدر',
    nameEn: 'Chest dip',
    group: 'chest',
    secondary: <String>['triceps', 'shoulders'],
    equipment: 'bodyweight',
    howAr:
        'ارفع جسمك على المتوازي مع ميل بسيط للأمام. أنزل حتى تشعر بتمدد في الصدر مع بقاء الكوعين للخلف، ثم ادفع لأعلى.',
    howEn:
        'Support yourself on parallel bars with a slight forward lean. Lower until you feel a chest stretch while keeping the elbows back, then press up.',
  ),
  Exercise(
    id: 'machine_press',
    nameAr: 'ضغط صدر جهاز',
    nameEn: 'Machine chest press',
    group: 'chest',
    secondary: <String>['triceps'],
    equipment: 'machine',
    howAr:
        'اضبط المقعد بحيث تكون المقابض عند منتصف الصدر. ادفع للأمام حتى تكاد الذراعان تستقيمان دون قفل الكوع، ثم ارجع ببطء.',
    howEn:
        'Set the seat so the handles sit at mid-chest. Press forward until the arms are almost straight without locking the elbows, then return slowly.',
  ),
  Exercise(
    id: 'pullup',
    nameAr: 'عقلة',
    nameEn: 'Pull-up',
    group: 'back',
    secondary: <String>['biceps', 'forearms'],
    equipment: 'bodyweight',
    howAr:
        'امسك البار بقبضة أوسع من الكتف بقليل، وابدأ من تعليق كامل. اسحب جسمك حتى يتجاوز ذقنك البار مع دفع الكوعين لأسفل، ثم أنزل نفسك ببطء.',
    howEn:
        'Grip the bar slightly wider than shoulder width and hang fully. Pull until your chin clears the bar by driving the elbows down, then lower yourself slowly.',
  ),
  Exercise(
    id: 'lat_pulldown',
    nameAr: 'سحب أمامي',
    nameEn: 'Lat pulldown',
    group: 'back',
    secondary: <String>['biceps'],
    equipment: 'cable',
    howAr:
        'اجلس وثبّت فخذيك تحت الوسادة، وامسك البار بقبضة واسعة. اسحب البار إلى أعلى صدرك مع إنزال الكتفين، ثم أطلقه ببطء لأعلى.',
    howEn:
        'Sit with your thighs locked under the pad and take a wide grip. Pull the bar to your upper chest while keeping the shoulders down, then release slowly.',
  ),
  Exercise(
    id: 'barbell_row',
    nameAr: 'تجديف بار',
    nameEn: 'Barbell row',
    group: 'back',
    secondary: <String>['biceps', 'core'],
    equipment: 'barbell',
    howAr:
        'قف بظهر مستقيم والبار أمام فخذيك، وامِل بجذعك للأمام حوالي ٤٥ درجة. اسحب البار إلى أسفل صدرك مع تقريب الكوعين للجسم، ثم أنزله ببطء.',
    howEn:
        'Stand tall with the bar at your thighs, then hinge the torso forward about 45°. Row the bar to your lower chest keeping the elbows close, then lower slowly.',
  ),
  Exercise(
    id: 'db_row',
    nameAr: 'تجديف دمبل',
    nameEn: 'One-arm dumbbell row',
    group: 'back',
    secondary: <String>['biceps'],
    equipment: 'dumbbell',
    howAr:
        'ضع يدًا وركبة على البنش وظهرك مستوٍ، والدمبل معلق في اليد الأخرى. اسحب الدمبل إلى جانب الورك مع دفع الكوع للخلف، ثم أنزله ببطء.',
    howEn:
        'Brace one hand and knee on the bench with a flat back, dumbbell hanging in the other hand. Row it to your hip driving the elbow back, then lower slowly.',
  ),
  Exercise(
    id: 'seated_row',
    nameAr: 'سحب أرضي',
    nameEn: 'Seated cable row',
    group: 'back',
    secondary: <String>['biceps'],
    equipment: 'cable',
    howAr:
        'اجلس بظهر مستقيم وقدماك على المسند، وامسك المقبض. اسحب إلى بطنك مع ضم لوحي الكتف، وارجع للأمام ببطء دون تقويس الظهر.',
    howEn:
        'Sit tall with feet on the platform and take the handle. Pull to your stomach squeezing the shoulder blades, then return forward slowly without rounding the back.',
  ),
  Exercise(
    id: 'deadlift',
    nameAr: 'رفعة ميتة',
    nameEn: 'Deadlift',
    group: 'back',
    secondary: <String>['legs', 'glutes', 'traps'],
    equipment: 'barbell',
    howAr:
        'قف والبار فوق منتصف القدمين، وانزل بالحوض للخلف مع ظهر مستوٍ وامسك البار. ادفع الأرض بقدميك وارفع البار ملاصقًا لساقيك حتى الوقوف الكامل، ثم أنزله بنفس المسار.',
    howEn:
        'Stand with the bar over mid-foot, hinge the hips back with a flat back and grip the bar. Push the floor away and drag the bar up your legs to a full stand, then lower the same path.',
  ),
  Exercise(
    id: 'back_extension',
    nameAr: 'تمديد ظهر',
    nameEn: 'Back extension',
    group: 'back',
    secondary: <String>['glutes'],
    equipment: 'bodyweight',
    howAr:
        'ثبّت كعبيك في الجهاز والحوض على الوسادة. انزل بجذعك للأسفل ببطء حتى تشعر بتمدد أسفل الظهر، ثم ارفع حتى استقامة الجسم دون مبالغة في التقويس.',
    howEn:
        'Lock your heels in the bench with hips on the pad. Lower the torso slowly until you feel a lower-back stretch, then rise to a straight line without over-arching.',
  ),
  Exercise(
    id: 'shrug',
    nameAr: 'ترابيس',
    nameEn: 'Barbell shrug',
    group: 'traps',
    secondary: <String>['forearms'],
    equipment: 'barbell',
    howAr:
        'امسك البار أمام فخذيك والذراعان مستقيمتان. ارفع كتفيك لأعلى نحو أذنيك دون ثني الكوع، وثبّت لحظة ثم أنزلهما ببطء.',
    howEn:
        'Hold the bar in front of your thighs with straight arms. Shrug the shoulders straight up toward your ears without bending the elbows, pause, then lower slowly.',
  ),
  Exercise(
    id: 'face_pull',
    nameAr: 'فيس بول',
    nameEn: 'Face pull',
    group: 'shoulders',
    secondary: <String>['traps', 'back'],
    equipment: 'cable',
    howAr:
        'اضبط الكابل عند مستوى الوجه وامسك الحبل بقبضة محايدة. اسحب الحبل نحو جبهتك مع فتح الكوعين للخارج وضم لوحي الكتف.',
    howEn:
        'Set the cable at face height and hold the rope with a neutral grip. Pull it toward your forehead while spreading the elbows and squeezing the shoulder blades.',
  ),
  Exercise(
    id: 'ohp',
    nameAr: 'ضغط كتف بار',
    nameEn: 'Overhead press',
    group: 'shoulders',
    secondary: <String>['triceps', 'core'],
    equipment: 'barbell',
    howAr:
        'قف والبار عند أعلى صدرك وقبضة أوسع من الكتف بقليل. ادفع البار لأعلى فوق رأسك مع شد البطن، ثم أنزله ببطء إلى الصدر.',
    howEn:
        'Stand with the bar at your upper chest and a grip just outside the shoulders. Press it overhead with the core braced, then lower it slowly back to the chest.',
  ),
  Exercise(
    id: 'db_shoulder_press',
    nameAr: 'ضغط دمبل للكتف',
    nameEn: 'Dumbbell shoulder press',
    group: 'shoulders',
    secondary: <String>['triceps'],
    equipment: 'dumbbell',
    howAr:
        'اجلس بظهر مسند والدمبلان عند أذنيك والكوع تحت الرسغ. ادفع لأعلى حتى يقترب الدمبلان، ثم أنزل ببطء إلى مستوى الأذن.',
    howEn:
        'Sit against the back pad with the dumbbells at ear height and elbows under the wrists. Press up until they nearly meet, then lower slowly back to ear level.',
  ),
  Exercise(
    id: 'lateral_raise',
    nameAr: 'رفرفة جانبية',
    nameEn: 'Lateral raise',
    group: 'shoulders',
    secondary: <String>[],
    equipment: 'dumbbell',
    howAr:
        'قف والدمبلان بجانب فخذيك مع ثني بسيط في الكوع. ارفع الذراعين للجانب حتى مستوى الكتف مع إبقاء الكوع أعلى قليلًا من الرسغ، ثم أنزل ببطء.',
    howEn:
        'Stand with dumbbells at your sides and a slight elbow bend. Raise the arms out to shoulder height keeping the elbow slightly above the wrist, then lower slowly.',
  ),
  Exercise(
    id: 'front_raise',
    nameAr: 'رفرفة أمامية',
    nameEn: 'Front raise',
    group: 'shoulders',
    secondary: <String>[],
    equipment: 'dumbbell',
    howAr:
        'امسك الدمبلين أمام فخذيك بقبضة مواجهة للجسم. ارفع ذراعًا واحدة للأمام حتى مستوى الكتف دون هز الجسم، ثم أنزلها ببطء وبدّل.',
    howEn:
        'Hold dumbbells in front of your thighs. Raise one arm straight forward to shoulder height without swinging the body, then lower slowly and alternate.',
  ),
  Exercise(
    id: 'rear_delt_fly',
    nameAr: 'رفرفة خلفية',
    nameEn: 'Rear delt fly',
    group: 'shoulders',
    secondary: <String>['back'],
    equipment: 'dumbbell',
    howAr:
        'امِل بجذعك للأمام حتى يقترب من التوازي والدمبلان معلقان. افتح الذراعين للجانب مع ضم لوحي الكتف، ثم أنزل ببطء.',
    howEn:
        'Hinge forward until your torso is close to parallel with the dumbbells hanging. Raise the arms out to the sides squeezing the shoulder blades, then lower slowly.',
  ),
  Exercise(
    id: 'upright_row',
    nameAr: 'سحب عمودي للذقن',
    nameEn: 'Upright row',
    group: 'shoulders',
    secondary: <String>['traps', 'biceps'],
    equipment: 'barbell',
    howAr:
        'امسك البار بقبضة ضيقة أمام فخذيك. اسحب البار لأعلى على طول جسمك حتى منتصف الصدر مع دفع الكوعين لأعلى، ثم أنزله ببطء.',
    howEn:
        'Grip the bar narrow in front of your thighs. Pull it up close to your body to mid-chest with the elbows leading, then lower slowly.',
  ),
  Exercise(
    id: 'barbell_curl',
    nameAr: 'بايسبس بار',
    nameEn: 'Barbell curl',
    group: 'biceps',
    secondary: <String>['forearms'],
    equipment: 'barbell',
    howAr:
        'قف والبار أمام فخذيك بقبضة سفلية بعرض الكتف. ارفع البار حتى ينقبض البايسبس مع تثبيت الكوعين جانب جسمك، ثم أنزله ببطء.',
    howEn:
        'Stand with the bar at your thighs in an underhand shoulder-width grip. Curl it up keeping the elbows pinned to your sides, then lower slowly.',
  ),
  Exercise(
    id: 'db_curl',
    nameAr: 'بايسبس دمبل',
    nameEn: 'Dumbbell curl',
    group: 'biceps',
    secondary: <String>['forearms'],
    equipment: 'dumbbell',
    howAr:
        'قف والدمبلان بجانب فخذيك. ارفع دمبلًا واحدًا مع لف الرسغ للخارج في نهاية الحركة، ثم أنزله ببطء وبدّل.',
    howEn:
        'Stand with dumbbells at your sides. Curl one up, rotating the wrist outward at the top, then lower slowly and alternate.',
  ),
  Exercise(
    id: 'hammer_curl',
    nameAr: 'هامر',
    nameEn: 'Hammer curl',
    group: 'biceps',
    secondary: <String>['forearms'],
    equipment: 'dumbbell',
    howAr:
        'امسك الدمبل بقبضة محايدة (الكفان في مواجهة بعضهما). ارفع الدمبل حتى الكتف مع تثبيت الكوع، ثم أنزله ببطء.',
    howEn:
        'Hold the dumbbells with a neutral grip, palms facing each other. Curl to shoulder height keeping the elbow still, then lower slowly.',
  ),
  Exercise(
    id: 'preacher_curl',
    nameAr: 'بريتشر',
    nameEn: 'Preacher curl',
    group: 'biceps',
    secondary: <String>[],
    equipment: 'machine',
    howAr:
        'ضع الجزء الخلفي من ذراعيك على الوسادة المائلة وامسك المقبض. ارفع حتى الانقباض الكامل ثم أنزل ببطء حتى التمدد دون قفل الكوع.',
    howEn:
        'Rest the back of your arms on the angled pad and take the handle. Curl to full contraction, then lower slowly to a stretch without locking the elbow.',
  ),
  Exercise(
    id: 'triceps_pushdown',
    nameAr: 'بوش داون ترايسبس',
    nameEn: 'Triceps pushdown',
    group: 'triceps',
    secondary: <String>[],
    equipment: 'cable',
    howAr:
        'قف أمام الكابل وامسك الحبل من أعلى والكوعان جانب جسمك. افرد الذراعين لأسفل حتى الاستقامة، ثم ارجع ببطء دون تحريك الكوع.',
    howEn:
        'Stand at the cable with a rope or bar and keep the elbows pinned at your sides. Extend the arms down until straight, then return slowly without moving the elbows.',
  ),
  Exercise(
    id: 'close_grip_bench',
    nameAr: 'بنش ضيق',
    nameEn: 'Close-grip bench press',
    group: 'triceps',
    secondary: <String>['chest', 'shoulders'],
    equipment: 'barbell',
    howAr:
        'امسك البار بعرض الكتف بقبضة ضيقة نسبيًا. أنزله إلى أسفل الصدر مع إبقاء الكوعين قريبين، ثم ادفع لأعلى بالترايسبس.',
    howEn:
        'Grip the bar at roughly shoulder width. Lower to the lower chest keeping the elbows tucked, then press up driving with the triceps.',
  ),
  Exercise(
    id: 'overhead_ext',
    nameAr: 'ترايسبس خلف الرأس',
    nameEn: 'Overhead triceps extension',
    group: 'triceps',
    secondary: <String>[],
    equipment: 'dumbbell',
    howAr:
        'امسك دمبلًا واحدًا بكلتا يديك فوق رأسك. أنزله خلف رأسك بثني الكوعين حتى تشعر بالتمدد، ثم ارفعه لأعلى دون تحريك المرفقين.',
    howEn:
        'Hold one dumbbell overhead with both hands. Lower it behind your head by bending the elbows until you feel the stretch, then extend back up keeping the upper arms still.',
  ),
  Exercise(
    id: 'skull_crusher',
    nameAr: 'سكول كراشر',
    nameEn: 'Skull crusher',
    group: 'triceps',
    secondary: <String>[],
    equipment: 'barbell',
    howAr:
        'استلقِ على البنش والبار فوق صدرك بقبضة ضيقة. اثنِ الكوعين لتنزل البار نحو جبهتك، ثم افردهما لأعلى.',
    howEn:
        'Lie on the bench with the bar above your chest in a narrow grip. Bend the elbows to lower the bar toward your forehead, then extend back up.',
  ),
  Exercise(
    id: 'bench_dips',
    nameAr: 'غطس على البنش',
    nameEn: 'Bench dip',
    group: 'triceps',
    secondary: <String>['chest'],
    equipment: 'bodyweight',
    howAr:
        'ضع يديك على حافة البنش خلفك والقدمان أمامك. أنزل جسمك بثني الكوعين حتى زاوية ٩٠ درجة، ثم ادفع لأعلى.',
    howEn:
        'Place your hands on a bench edge behind you with feet in front. Lower the body by bending the elbows to about 90°, then press back up.',
  ),
];
