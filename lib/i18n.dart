/// Minimal two-language layer. The app ships Arabic first, English on toggle.
///
/// Every visible string is written as `I18n.t('عربي', 'English')` at the point
/// of use, so the two versions stay next to each other and nothing drifts.
class I18n {
  static String lang = 'ar';

  static bool get isAr => lang == 'ar';

  static String t(String ar, String en) => isAr ? ar : en;

  /// Display name of a muscle group key.
  static String group(String key) {
    switch (key) {
      case 'chest':
        return t('صدر', 'Chest');
      case 'back':
        return t('ظهر', 'Back');
      case 'shoulders':
        return t('أكتاف', 'Shoulders');
      case 'biceps':
        return t('بايسبس', 'Biceps');
      case 'triceps':
        return t('ترايسبس', 'Triceps');
      case 'legs':
        return t('أرجل', 'Legs');
      case 'glutes':
        return t('مؤخرة', 'Glutes');
      case 'calves':
        return t('سمانة', 'Calves');
      case 'core':
        return t('بطن', 'Core');
      case 'forearms':
        return t('ساعد', 'Forearms');
      case 'traps':
        return t('ترابيس', 'Traps');
      case 'fullbody':
        return t('جسم كامل', 'Full body');
      case 'cardio':
        return t('كارديو', 'Cardio');
    }
    return key;
  }

  static const List<String> groupKeys = <String>[
    'chest',
    'back',
    'shoulders',
    'biceps',
    'triceps',
    'legs',
    'glutes',
    'calves',
    'core',
    'forearms',
    'traps',
    'fullbody',
    'cardio',
  ];

  /// Display name of an equipment key.
  static String equipment(String key) {
    switch (key) {
      case 'barbell':
        return t('بار حديد', 'Barbell');
      case 'dumbbell':
        return t('دمبل', 'Dumbbell');
      case 'machine':
        return t('جهاز', 'Machine');
      case 'cable':
        return t('كابل', 'Cable');
      case 'bodyweight':
        return t('وزن الجسم', 'Bodyweight');
      case 'kettlebell':
        return t('كيتل بل', 'Kettlebell');
      case 'bands':
        return t('أشرطة مقاومة', 'Bands');
    }
    return t('أخرى', 'Other');
  }

  static const List<String> equipmentKeys = <String>[
    'barbell',
    'dumbbell',
    'machine',
    'cable',
    'bodyweight',
    'kettlebell',
    'bands',
  ];

  static String unit(String u) => u == 'lb' ? t('رطل', 'lb') : t('كجم', 'kg');
}
