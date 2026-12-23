import '../models.dart';

/// Lower-body, core and conditioning half of the built-in library.
const List<Exercise> lowerExercises = <Exercise>[
  Exercise(
    id: 'squat',
    nameAr: 'سكوات بار',
    nameEn: 'Barbell back squat',
    group: 'legs',
    secondary: <String>['glutes', 'core'],
    equipment: 'barbell',
    howAr:
        'ضع البار على أعلى ظهرك والقدمان بعرض الكتف. انزل بالحوض للخلف وللأسفل حتى يوازي الفخذ الأرض، ثم ادفع بكعبيك لأعلى.',
    howEn:
        'Rest the bar high on your back with feet shoulder width. Sit the hips down and back until the thighs are parallel, then drive up through the heels.',
  ),
  Exercise(
    id: 'front_squat',
    nameAr: 'سكوات أمامي',
    nameEn: 'Front squat',
    group: 'legs',
    secondary: <String>['core', 'glutes'],
    equipment: 'barbell',
    howAr:
        'ضع البار على مقدمة كتفيك مع رفع الكوعين للأمام. انزل بجذع مستقيم حتى تتجاوز الفخذ التوازي، ثم ارفع.',
    howEn:
        'Rack the bar across the front of your shoulders with elbows high. Squat down with an upright torso below parallel, then drive up.',
  ),
  Exercise(
    id: 'leg_press',
    nameAr: 'دفع أرجل جهاز',
    nameEn: 'Leg press',
    group: 'legs',
    secondary: <String>['glutes'],
    equipment: 'machine',
    howAr:
        'اجلس وقدماك بعرض الكتف على المنصة. أنزل المنصة بثني الركبتين حتى زاوية ٩٠ درجة دون رفع الحوض، ثم ادفع لأعلى.',
    howEn:
        'Sit with feet shoulder width on the platform. Lower it by bending the knees to about 90° without lifting the hips, then press up.',
  ),
  Exercise(
    id: 'lunge',
    nameAr: 'لانجز',
    nameEn: 'Walking lunge',
    group: 'legs',
    secondary: <String>['glutes', 'core'],
    equipment: 'dumbbell',
    howAr:
        'امسك دمبلين بجانبك واخطُ خطوة واسعة للأمام. أنزل الركبة الخلفية حتى تقترب من الأرض، ثم ادفع للأمام وبدّل الساق.',
    howEn:
        'Hold dumbbells at your sides and step forward wide. Lower the back knee toward the floor, then push through the front leg and alternate.',
  ),
  Exercise(
    id: 'romanian_deadlift',
    nameAr: 'رفعة رومانية',
    nameEn: 'Romanian deadlift',
    group: 'legs',
    secondary: <String>['glutes', 'back'],
    equipment: 'barbell',
    howAr:
        'امسك البار أمام فخذيك والركبتان مثنيتان قليلًا. ادفع الحوض للخلف وأنزل البار على طول الساقين حتى تشعر بتمدد في الخلف، ثم ارجع.',
    howEn:
        'Hold the bar at your thighs with soft knees. Push the hips back and slide the bar down your legs until you feel the hamstring stretch, then return.',
  ),
  Exercise(
    id: 'leg_extension',
    nameAr: 'تمديد أرجل',
    nameEn: 'Leg extension',
    group: 'legs',
    secondary: <String>[],
    equipment: 'machine',
    howAr:
        'اجلس والوسادة أمام كاحلك. افرد الساقين حتى الاستقامة الكاملة وثبّت لحظة، ثم أنزل ببطء.',
    howEn:
        'Sit with the pad against your shins. Extend the legs to full lockout, pause, then lower slowly.',
  ),
  Exercise(
    id: 'leg_curl',
    nameAr: 'ثني أرجل',
    nameEn: 'Leg curl',
    group: 'legs',
    secondary: <String>['calves'],
    equipment: 'machine',
    howAr:
        'استلقِ على الجهاز والوسادة خلف كاحليك. اثنِ الساقين نحو الحوض حتى أقصى انقباض، ثم أنزل ببطء.',
    howEn:
        'Lie on the machine with the pad behind your ankles. Curl the legs toward your glutes to a full contraction, then lower slowly.',
  ),
  Exercise(
    id: 'goblet_squat',
    nameAr: 'سكوات جوبلت',
    nameEn: 'Goblet squat',
    group: 'legs',
    secondary: <String>['glutes', 'core'],
    equipment: 'dumbbell',
    howAr:
        'امسك دمبلًا أمام صدرك بكلتا يديك. انزل بين قدميك مع دفع الركبتين للخارج والحفاظ على الصدر مرفوعًا، ثم ارفع.',
    howEn:
        'Hold a dumbbell at your chest with both hands. Squat down between your feet pushing the knees out and keeping the chest up, then stand.',
  ),
  Exercise(
    id: 'bulgarian_split',
    nameAr: 'سكوات بلغاري',
    nameEn: 'Bulgarian split squat',
    group: 'legs',
    secondary: <String>['glutes', 'core'],
    equipment: 'dumbbell',
    howAr:
        'ضع مشط القدم الخلفية على بنش والقدم الأمامية أمامك بخطوة. أنزل حتى تقترب الركبة الخلفية من الأرض، ثم ادفع بالقدم الأمامية.',
    howEn:
        'Rest the top of your back foot on a bench with the front foot a step ahead. Lower until the back knee nearly touches the floor, then drive through the front foot.',
  ),
  Exercise(
    id: 'hip_thrust',
    nameAr: 'هيب ثرست',
    nameEn: 'Barbell hip thrust',
    group: 'glutes',
    secondary: <String>['legs', 'core'],
    equipment: 'barbell',
    howAr:
        'اجلس وظهرك العلوي على البنش والبار على حوضك. ارفع الحوض حتى يستقيم الجسم مع ضغط المؤخرة، وثبّت ثم أنزل.',
    howEn:
        'Sit with your upper back on a bench and the bar across your hips. Drive the hips up until the body is straight, squeeze the glutes, then lower.',
  ),
  Exercise(
    id: 'glute_bridge',
    nameAr: 'جسر المؤخرة',
    nameEn: 'Glute bridge',
    group: 'glutes',
    secondary: <String>['core'],
    equipment: 'bodyweight',
    howAr:
        'استلقِ على ظهرك والركبتان مثنيتان والكعبان قريبان من الحوض. ارفع الحوض لأعلى مع ضغط المؤخرة، ثم أنزل ببطء.',
    howEn:
        'Lie on your back with knees bent and heels close to your hips. Lift the hips squeezing the glutes, then lower slowly.',
  ),
  Exercise(
    id: 'cable_kickback',
    nameAr: 'ركلة خلفية بالكابل',
    nameEn: 'Cable glute kickback',
    group: 'glutes',
    secondary: <String>[],
    equipment: 'cable',
    howAr:
        'ثبّت الكابل في أسفل الجهاز واربط الكاحل. ادفع الساق للخلف لأقصى مدى مع ضغط المؤخرة دون تقويس الظهر.',
    howEn:
        'Attach the ankle strap to a low cable. Drive the leg back to full extension squeezing the glute without arching the lower back.',
  ),
  Exercise(
    id: 'calf_raise',
    nameAr: 'سمانة واقف',
    nameEn: 'Standing calf raise',
    group: 'calves',
    secondary: <String>[],
    equipment: 'machine',
    howAr:
        'قف على حافة المنصة بأصابع قدميك. ارفع كعبيك لأعلى لأقصى انقباض، ثم أنزلهما ببطء حتى تشعر بالتمدد.',
    howEn:
        'Stand with the balls of your feet on the platform edge. Raise the heels to a full contraction, then lower slowly to a stretch.',
  ),
  Exercise(
    id: 'seated_calf',
    nameAr: 'سمانة قاعد',
    nameEn: 'Seated calf raise',
    group: 'calves',
    secondary: <String>[],
    equipment: 'machine',
    howAr:
        'اجلس والوسادة على فخذيك وأصابع قدميك على المنصة. ارفع الكعبين لأعلى وثبّت لحظة ثم أنزل ببطء.',
    howEn:
        'Sit with the pad on your thighs and toes on the platform. Raise the heels, pause at the top, then lower slowly.',
  ),
  Exercise(
    id: 'plank',
    nameAr: 'بلانك',
    nameEn: 'Plank',
    group: 'core',
    secondary: <String>['shoulders'],
    equipment: 'bodyweight',
    howAr:
        'ارتكز على الكوعين وأصابع القدمين والجسم في خط مستقيم. اشدد البطن والمؤخرة وابقَ ثابتًا دون رفع الحوض أو خفضه.',
    howEn:
        'Support yourself on your forearms and toes with the body in a straight line. Brace the abs and glutes and hold without dropping or lifting the hips.',
  ),
  Exercise(
    id: 'crunch',
    nameAr: 'بطن',
    nameEn: 'Crunch',
    group: 'core',
    secondary: <String>[],
    equipment: 'bodyweight',
    howAr:
        'استلقِ على ظهرك والركبتان مثنيتان واليدان بجانب رأسك. ارفع كتفيك عن الأرض بانقباض البطن، ثم أنزل ببطء.',
    howEn:
        'Lie on your back with knees bent and hands by your head. Lift the shoulders off the floor by contracting the abs, then lower slowly.',
  ),
  Exercise(
    id: 'hanging_leg_raise',
    nameAr: 'رفع أرجل معلق',
    nameEn: 'Hanging leg raise',
    group: 'core',
    secondary: <String>['forearms'],
    equipment: 'bodyweight',
    howAr:
        'تعلّق على البار بقبضة ثابتة. ارفع الساقين حتى مستوى الحوض أو أعلى مع ثني بسيط، ثم أنزلهما ببطء دون تأرجح.',
    howEn:
        'Hang from the bar with a firm grip. Raise the legs to hip height or higher with a slight knee bend, then lower slowly without swinging.',
  ),
  Exercise(
    id: 'russian_twist',
    nameAr: 'روسي تويست',
    nameEn: 'Russian twist',
    group: 'core',
    secondary: <String>[],
    equipment: 'bodyweight',
    howAr:
        'اجلس والركبتان مثنيتان والجذع مائل للخلف قليلًا. لف الجذع يمينًا ويسارًا مع لمس الأرض بجانبك، وحافظ على صدرك مرفوعًا.',
    howEn:
        'Sit with knees bent and the torso leaned back slightly. Rotate side to side touching the floor beside you, keeping the chest up.',
  ),
  Exercise(
    id: 'cable_crunch',
    nameAr: 'كرنش كابل',
    nameEn: 'Cable crunch',
    group: 'core',
    secondary: <String>[],
    equipment: 'cable',
    howAr:
        'اركع أمام الكابل وامسك الحبل بجانب رأسك. اثنِ الجذع لأسفل بانقباض البطن حتى تقترب من الأرض، ثم ارجع ببطء.',
    howEn:
        'Kneel at a high cable with the rope beside your head. Crunch the torso down by contracting the abs, then return slowly.',
  ),
  Exercise(
    id: 'side_plank',
    nameAr: 'بلانك جانبي',
    nameEn: 'Side plank',
    group: 'core',
    secondary: <String>['shoulders'],
    equipment: 'bodyweight',
    howAr:
        'ارتكز على كوعك وجانب قدمك والجسم في خط مستقيم. ارفع الحوض لأعلى وابقَ ثابتًا، ثم بدّل الجهة.',
    howEn:
        'Support yourself on one forearm and the side of your foot in a straight line. Lift the hips and hold, then switch sides.',
  ),
  Exercise(
    id: 'wrist_curl',
    nameAr: 'ثني رسغ',
    nameEn: 'Wrist curl',
    group: 'forearms',
    secondary: <String>[],
    equipment: 'dumbbell',
    howAr:
        'اجلس والساعدان على فخذيك والكفان لأعلى. ارفع الرسغين لأعلى ثم أنزلهما ببطء.',
    howEn:
        'Sit with your forearms on your thighs, palms up. Curl the wrists up, then lower slowly.',
  ),
  Exercise(
    id: 'farmer_carry',
    nameAr: 'فارمر كاري',
    nameEn: "Farmer's carry",
    group: 'forearms',
    secondary: <String>['traps', 'core'],
    equipment: 'dumbbell',
    howAr:
        'امسك دمبلين ثقيلين بجانبك وقف مستقيمًا. امشِ بخطوات قصيرة ثابتة مع شد البطن والكتفين للخلف.',
    howEn:
        'Hold two heavy dumbbells at your sides and stand tall. Walk with short steady steps keeping the core braced and shoulders back.',
  ),
  Exercise(
    id: 'kettlebell_swing',
    nameAr: 'سوينج كيتل بل',
    nameEn: 'Kettlebell swing',
    group: 'fullbody',
    secondary: <String>['glutes', 'core'],
    equipment: 'kettlebell',
    howAr:
        'امسك الكيتل بل بكلتا يديك وادفعه للخلف بين ساقيك مع دفع الحوض للخلف. ادفع الحوض للأمام بقوة ليرتفع الوزن حتى مستوى الصدر.',
    howEn:
        'Hold the kettlebell with both hands and hike it back between your legs by pushing the hips back. Snap the hips forward to swing it up to chest height.',
  ),
  Exercise(
    id: 'burpee',
    nameAr: 'بيربي',
    nameEn: 'Burpee',
    group: 'fullbody',
    secondary: <String>['chest', 'legs', 'core'],
    equipment: 'bodyweight',
    howAr:
        'من الوقوف انزل باليدين للأرض واقفز بالساقين للخلف لوضع البلانك. نفّذ ضغطة واحدة ثم اقفز بالساقين للأمام واقفز لأعلى.',
    howEn:
        'From standing, drop your hands to the floor and jump the feet back to a plank. Do one push-up, jump the feet forward, then jump up.',
  ),
  Exercise(
    id: 'jump_rope',
    nameAr: 'نطة حبل',
    nameEn: 'Jump rope',
    group: 'cardio',
    secondary: <String>['calves'],
    equipment: 'bodyweight',
    howAr:
        'امسك طرفي الحبل والنطة تمر تحت قدميك. اقفز بارتفاع بسيط مع دوران الرسغين، وحافظ على إيقاع ثابت.',
    howEn:
        'Hold the rope ends and keep it turning under your feet. Jump just high enough to clear it using the wrists, and hold a steady rhythm.',
  ),
  Exercise(
    id: 'treadmill',
    nameAr: 'مشاية',
    nameEn: 'Treadmill run',
    group: 'cardio',
    secondary: <String>['legs'],
    equipment: 'machine',
    howAr:
        'ابدأ بسرعة مشي لبضع دقائق للتسخين، ثم ارفع السرعة تدريجيًا. حافظ على جسم مستقيم وخطوات هادئة.',
    howEn:
        'Start with a few minutes of walking to warm up, then build the speed gradually. Keep an upright posture and quiet steps.',
  ),
  Exercise(
    id: 'rowing_machine',
    nameAr: 'تجديف جهاز',
    nameEn: 'Rowing machine',
    group: 'cardio',
    secondary: <String>['back', 'legs'],
    equipment: 'machine',
    howAr:
        'ابدأ بدفعة من الساقين ثم اسحب المقبض إلى صدرك مع ميل بسيط للخلف. ارجع بالترتيب المعاكس: ذراعان ثم جذع ثم ساقان.',
    howEn:
        'Drive with the legs first, then pull the handle to your chest with a slight lean back. Return in reverse order: arms, torso, legs.',
  ),
];
