import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../i18n.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../util.dart';
import '../widgets/common.dart';
import '../widgets/file_image.dart';

String measureLabel(String key) {
  switch (key) {
    case 'chest':
      return I18n.t('الصدر', 'Chest');
    case 'waist':
      return I18n.t('الوسط', 'Waist');
    case 'hips':
      return I18n.t('الأرداف', 'Hips');
    case 'arm':
      return I18n.t('الذراع', 'Arm');
    case 'thigh':
      return I18n.t('الفخذ', 'Thigh');
    case 'neck':
      return I18n.t('الرقبة', 'Neck');
    case 'calf':
      return I18n.t('السمانة', 'Calf');
    case 'shoulders':
      return I18n.t('الكتفين', 'Shoulders');
  }
  return key;
}

const List<String> measureKeys = <String>[
  'chest',
  'waist',
  'hips',
  'arm',
  'thigh',
  'neck',
];

class BodyScreen extends StatelessWidget {
  const BodyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppStore store = StoreScope.of(context);
    final String unit = store.settings.unit;
    final List<BodyLog> logs = store.bodyDesc;
    final List<BodyLog> weights =
        logs.reversed.where((BodyLog b) => b.weightKg > 0).toList();
    final BodyLog? last = logs.isEmpty ? null : logs.first;
    final List<BodyLog> photos =
        logs.where((BodyLog b) => b.photoPath.isNotEmpty).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(I18n.t('الجسم والقياسات', 'Body & measurements')),
        actions: <Widget>[
          IconButton(
            onPressed: () => _addLog(context),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: <Widget>[
          AppCard(
            child: Row(
              children: <Widget>[
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      I18n.t('الوزن الحالي', 'Current weight'),
                      style: TextStyle(fontSize: 11.5, color: dimColor(context)),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        Text(
                          last == null || last.weightKg == 0
                              ? '—'
                              : num1(fromKg(last.weightKg, unit)),
                          style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w700,
                              height: 1),
                        ),
                        const SizedBox(width: 4),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            I18n.unit(unit),
                            style: TextStyle(
                                fontSize: 12, color: dimColor(context)),
                          ),
                        ),
                      ],
                    ),
                    if (last != null && last.bodyFat > 0)
                      Text(
                        I18n.t('دهون ${num1(last.bodyFat)}%',
                            '${num1(last.bodyFat)}% body fat'),
                        style: TextStyle(
                            fontSize: 11, color: dimColor(context)),
                      ),
                  ],
                ),
                const Spacer(),
                if (weights.length > 1)
                  SizedBox(
                    width: 150,
                    child: LineChart(
                      values: weights
                          .map((BodyLog b) => fromKg(b.weightKg, unit))
                          .toList(),
                      height: 62,
                      color: C.blue,
                      showDots: false,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => _addLog(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(I18n.t('سجّل قياس جديد', 'New measurement')),
            ),
          ),
          if (photos.isNotEmpty) ...<Widget>[
            SectionTitle(I18n.t('صور التقدم', 'Progress photos')),
            SizedBox(
              height: 150,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: photos.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (BuildContext c, int i) {
                  final BodyLog b = photos[i];
                  return GestureDetector(
                    onTap: () => _viewPhoto(context, b),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: SizedBox(
                        width: 112,
                        child: Stack(
                          fit: StackFit.expand,
                          children: <Widget>[
                            _photo(b.photoPath, BoxFit.cover),
                            Positioned(
                              left: 6,
                              right: 6,
                              bottom: 6,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.55),
                                  borderRadius: BorderRadius.circular(7),
                                ),
                                child: Text(
                                  fmtDateShort(b.date),
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 10),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
          SectionTitle(I18n.t('كل القياسات', 'All measurements')),
          if (logs.isEmpty)
            AppCard(
              child: Text(
                I18n.t('ابدأ بتسجيل وزنك ومقاساتك مرة في الأسبوع.',
                    'Start logging weight and sizes once a week.'),
                style: TextStyle(fontSize: 13, color: dimColor(context)),
              ),
            )
          else
            ...logs.map((BodyLog b) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: AppCard(
                    padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
                    child: Row(
                      children: <Widget>[
                        SizedBox(
                          width: 52,
                          child: Text(
                            fmtDateShort(b.date),
                            style: TextStyle(
                                fontSize: 11.5, color: dimColor(context)),
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                b.weightKg > 0
                                    ? '${num1(fromKg(b.weightKg, unit))} ${I18n.unit(unit)}'
                                    : I18n.t('بدون وزن', 'No weight'),
                                style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600),
                              ),
                              if (b.measures.isNotEmpty)
                                Text(
                                  b.measures.entries
                                      .map((MapEntry<String, double> m) =>
                                          '${measureLabel(m.key)} ${num1(m.value)}')
                                      .join(' · '),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                      fontSize: 10.5, color: dimColor(context)),
                                ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => store.deleteBodyLog(b.id),
                          icon: Icon(Icons.close_rounded,
                              size: 17, color: dimColor(context)),
                        ),
                      ],
                    ),
                  ),
                )),
        ],
      ),
    );
  }

  Widget _photo(String path, BoxFit fit) {
    return fileImage(
      path,
      fit: fit,
      fallback: Container(
        color: C.ink3,
        child: const Icon(Icons.image_rounded, color: Colors.white54),
      ),
    );
  }

  void _viewPhoto(BuildContext context, BodyLog b) {
    showDialog<void>(
      context: context,
      builder: (BuildContext c) => Dialog(
        backgroundColor: Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: _photo(b.photoPath, BoxFit.contain),
            ),
            const SizedBox(height: 10),
            Text(
              fmtDate(b.date),
              style: const TextStyle(color: Colors.white, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addLog(BuildContext context) async {
    await showAppSheet<void>(context, const _BodySheet());
  }
}

class _BodySheet extends StatefulWidget {
  const _BodySheet();

  @override
  State<_BodySheet> createState() => _BodySheetState();
}

class _BodySheetState extends State<_BodySheet> {
  final Map<String, TextEditingController> _fields =
      <String, TextEditingController>{};
  String _photo = '';
  bool _busy = false;

  TextEditingController _c(String k) =>
      _fields.putIfAbsent(k, () => TextEditingController());

  @override
  void dispose() {
    for (final TextEditingController c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppStore store = StoreScope.of(context);
    final String unit = store.settings.unit;
    final double pad = MediaQuery.of(context).padding.bottom;
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.86,
      child: Column(
        children: <Widget>[
          SheetTitle(
            I18n.t('قياس جديد', 'New measurement'),
            sub: fmtDate(today()),
            trailing: IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close_rounded),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          FieldLabel(I18n.t('الوزن ($unit)', 'Weight ($unit)')),
                          TextField(
                            controller: _c('weight'),
                            keyboardType:
                                const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(hintText: '78'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          FieldLabel(I18n.t('نسبة الدهون %', 'Body fat %')),
                          TextField(
                            controller: _c('fat'),
                            keyboardType:
                                const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(hintText: '18'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  I18n.t('المقاسات (سم)', 'Measurements (cm)'),
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: dimColor(context),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: measureKeys.map((String k) {
                    return SizedBox(
                      width: (MediaQuery.of(context).size.width - 50) / 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          FieldLabel(measureLabel(k)),
                          TextField(
                            controller: _c('m_$k'),
                            keyboardType:
                                const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(hintText: '—'),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                if (!kIsWeb)
                  Row(
                    children: <Widget>[
                      OutlinedButton.icon(
                        onPressed: _busy ? null : _pickPhoto,
                        icon: const Icon(Icons.photo_camera_outlined, size: 18),
                        label: Text(_photo.isEmpty
                            ? I18n.t('أضف صورة تقدم', 'Add progress photo')
                            : I18n.t('تم اختيار صورة', 'Photo selected')),
                      ),
                    ],
                  ),
                const SizedBox(height: 10),
                TextField(
                  controller: _c('note'),
                  maxLines: 2,
                  decoration: InputDecoration(
                      hintText: I18n.t('ملاحظة (اختياري)', 'Note (optional)')),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20, 6, 20, 16 + pad),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  final double w =
                      double.tryParse(_c('weight').text.replaceAll(',', '.')) ?? 0;
                  final double fat =
                      double.tryParse(_c('fat').text.replaceAll(',', '.')) ?? 0;
                  final Map<String, double> measures = <String, double>{};
                  for (final String k in measureKeys) {
                    final double v = double.tryParse(
                            _c('m_$k').text.replaceAll(',', '.')) ??
                        0;
                    if (v > 0) measures[k] = v;
                  }
                  store.addBodyLog(BodyLog(
                    id: id(),
                    date: today(),
                    weightKg: toKg(w, unit),
                    bodyFat: fat,
                    measures: measures,
                    photoPath: _photo,
                    note: _c('note').text.trim(),
                  ));
                  Navigator.of(context).pop();
                },
                child: Text(I18n.t('حفظ', 'Save')),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickPhoto() async {
    setState(() => _busy = true);
    try {
      final XFile? file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (file != null) {
        final String saved = await AppStore.instance.storePhoto(file.path);
        setState(() => _photo = saved);
      }
    } catch (_) {
      // Picking can fail on a device without a gallery app; ignore quietly.
    }
    if (mounted) setState(() => _busy = false);
  }
}
