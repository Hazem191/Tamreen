import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../i18n.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/common.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppStore store = StoreScope.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(I18n.t('الإعدادات', 'Settings'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: <Widget>[
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  I18n.t('اللغة', 'Language'),
                  style: const TextStyle(
                      fontSize: 13.5, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                SegmentedButton<String>(
                  segments: const <ButtonSegment<String>>[
                    ButtonSegment<String>(value: 'ar', label: Text('العربية')),
                    ButtonSegment<String>(value: 'en', label: Text('English')),
                  ],
                  selected: <String>{store.settings.lang},
                  showSelectedIcon: false,
                  onSelectionChanged: (Set<String> v) => store.setLang(v.first),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  I18n.t('المظهر', 'Appearance'),
                  style: const TextStyle(
                      fontSize: 13.5, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                SegmentedButton<String>(
                  segments: <ButtonSegment<String>>[
                    ButtonSegment<String>(
                        value: 'dark', label: Text(I18n.t('غامق', 'Dark'))),
                    ButtonSegment<String>(
                        value: 'light', label: Text(I18n.t('فاتح', 'Light'))),
                    ButtonSegment<String>(
                        value: 'system', label: Text(I18n.t('النظام', 'System'))),
                  ],
                  selected: <String>{store.settings.theme},
                  showSelectedIcon: false,
                  onSelectionChanged: (Set<String> v) => store.setTheme(v.first),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  I18n.t('وحدة الوزن', 'Weight unit'),
                  style: const TextStyle(
                      fontSize: 13.5, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                SegmentedButton<String>(
                  segments: const <ButtonSegment<String>>[
                    ButtonSegment<String>(value: 'kg', label: Text('كجم / kg')),
                    ButtonSegment<String>(value: 'lb', label: Text('رطل / lb')),
                  ],
                  selected: <String>{store.settings.unit},
                  showSelectedIcon: false,
                  onSelectionChanged: (Set<String> v) => store.setUnit(v.first),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        I18n.t('الراحة الافتراضية', 'Default rest'),
                        style: const TextStyle(
                            fontSize: 13.5, fontWeight: FontWeight.w600),
                      ),
                    ),
                    Text(
                      '${store.settings.restSec} ${I18n.t('ثانية', 'sec')}',
                      style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: C.orange),
                    ),
                  ],
                ),
                Slider(
                  value: store.settings.restSec.toDouble(),
                  min: 30,
                  max: 240,
                  divisions: 14,
                  label: '${store.settings.restSec}',
                  onChanged: (double v) =>
                      store.setRest((v / 15).round() * 15),
                ),
              ],
            ),
          ),
          SectionTitle(I18n.t('بياناتك', 'Your data')),
          AppCard(
            child: Column(
              children: <Widget>[
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.copy_all_rounded, color: C.blue),
                  title: Text(
                    I18n.t('نسخة احتياطية', 'Backup'),
                    style: const TextStyle(fontSize: 13.5),
                  ),
                  subtitle: Text(
                    I18n.t('انسخ كل بياناتك كنص واحفظها في أي مكان.',
                        'Copy all your data as text and keep it anywhere.'),
                    style: TextStyle(fontSize: 11.5, color: dimColor(context)),
                  ),
                  onTap: () async {
                    await Clipboard.setData(
                        ClipboardData(text: store.exportJson()));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(I18n.t(
                            'تم النسخ. احفظ النص في ملف أو ملاحظة.',
                            'Copied. Save the text in a file or note.')),
                      ));
                    }
                  },
                ),
                Divider(color: lineColor(context)),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.restore_rounded, color: C.green),
                  title: Text(
                    I18n.t('استعادة من نسخة', 'Restore from backup'),
                    style: const TextStyle(fontSize: 13.5),
                  ),
                  subtitle: Text(
                    I18n.t('الصق نص النسخة الاحتياطية هنا.',
                        'Paste your backup text here.'),
                    style: TextStyle(fontSize: 11.5, color: dimColor(context)),
                  ),
                  onTap: () => _restore(context, store),
                ),
                Divider(color: lineColor(context)),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.delete_forever_rounded, color: C.red),
                  title: Text(
                    I18n.t('حذف كل البيانات', 'Delete all data'),
                    style: const TextStyle(fontSize: 13.5, color: C.red),
                  ),
                  subtitle: Text(
                    I18n.t('يرجّع التطبيق زي أول مرة.',
                        'Resets the app to a fresh install.'),
                    style: TextStyle(fontSize: 11.5, color: dimColor(context)),
                  ),
                  onTap: () async {
                    final bool? ok = await showDialog<bool>(
                      context: context,
                      builder: (BuildContext c) => AlertDialog(
                        title: Text(I18n.t('حذف كل البيانات؟', 'Delete everything?')),
                        content: Text(I18n.t(
                            'كل الحصص والبرامج والقياسات هتتشال نهائيًا.',
                            'All sessions, programs and measurements are removed.')),
                        actions: <Widget>[
                          TextButton(
                            onPressed: () => Navigator.of(c).pop(false),
                            child: Text(I18n.t('إلغاء', 'Cancel')),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.of(c).pop(true),
                            child: Text(I18n.t('حذف', 'Delete')),
                          ),
                        ],
                      ),
                    );
                    if (ok == true) await store.wipe();
                  },
                ),
              ],
            ),
          ),
          SectionTitle(I18n.t('عن التطبيق', 'About')),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: C.orange.withOpacity(0.14),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: const Icon(Icons.fitness_center_rounded,
                          color: C.orange, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          I18n.t('تَمرين', 'Tamreen'),
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                        Text(
                          I18n.t('الإصدار 1.0.0', 'Version 1.0.0'),
                          style: TextStyle(
                              fontSize: 11.5, color: dimColor(context)),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  I18n.t(
                    'مدربك وسجلك الرياضي الشخصي. كل بياناتك على جهازك، والتطبيق يعمل بدون إنترنت ولا يحتاج حساب.',
                    'Your coach and training log. All data stays on your device; the app works offline and needs no account.',
                  ),
                  style: TextStyle(
                      fontSize: 12.5, height: 1.7, color: dimColor(context)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _restore(BuildContext context, AppStore store) async {
    final TextEditingController c = TextEditingController();
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(I18n.t('استعادة نسخة', 'Restore backup')),
        content: TextField(
          controller: c,
          maxLines: 6,
          decoration: InputDecoration(
            hintText: I18n.t('الصق النص هنا…', 'Paste the text here…'),
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(I18n.t('إلغاء', 'Cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(I18n.t('استعادة', 'Restore')),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final bool done = await store.importJson(c.text.trim());
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(done
          ? I18n.t('تم الاسترجاع.', 'Backup restored.')
          : I18n.t('النص مش نسخة صالحة.', 'That text is not a valid backup.')),
    ));
  }
}
