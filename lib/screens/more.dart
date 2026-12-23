import 'package:flutter/material.dart';

import '../i18n.dart';
import '../store.dart';
import '../theme.dart';
import '../util.dart';
import '../widgets/common.dart';
import 'body.dart';
import 'history.dart';
import 'reports.dart';
import 'settings.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppStore store = StoreScope.of(context);
    final String unit = store.settings.unit;
    return Scaffold(
      appBar: AppBar(title: Text(I18n.t('المزيد', 'More'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: <Widget>[
          AppCard(
            child: Row(
              children: <Widget>[
                Expanded(
                  child: _mini(context, '${store.sessions.length}',
                      I18n.t('حصة مسجلة', 'sessions logged')),
                ),
                Expanded(
                  child: _mini(
                      context,
                      volumeText(
                          store.sessions.fold(
                              0, (double a, dynamic s) => a + (s.volume as double)),
                          unit),
                      I18n.t('إجمالي الحجم', 'total volume')),
                ),
                Expanded(
                  child: _mini(context, '${store.prs.length}',
                      I18n.t('رقم قياسي', 'records')),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: <Widget>[
                _tile(
                  context,
                  icon: Icons.history_rounded,
                  color: C.orange,
                  title: I18n.t('سجل الحصص', 'Session history'),
                  sub: I18n.t('${store.sessions.length} حصة',
                      '${store.sessions.length} sessions'),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const HistoryScreen()),
                  ),
                ),
                Divider(color: lineColor(context), height: 1),
                _tile(
                  context,
                  icon: Icons.monitor_weight_outlined,
                  color: C.blue,
                  title: I18n.t('الجسم والقياسات', 'Body & measurements'),
                  sub: I18n.t('${store.bodyLogs.length} قياس',
                      '${store.bodyLogs.length} entries'),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const BodyScreen()),
                  ),
                ),
                Divider(color: lineColor(context), height: 1),
                _tile(
                  context,
                  icon: Icons.insights_rounded,
                  color: C.green,
                  title: I18n.t('التقارير', 'Reports'),
                  sub: I18n.t('أسبوعي وشهري', 'weekly and monthly'),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const ReportsScreen()),
                  ),
                ),
                Divider(color: lineColor(context), height: 1),
                _tile(
                  context,
                  icon: Icons.settings_outlined,
                  color: C.violet,
                  title: I18n.t('الإعدادات', 'Settings'),
                  sub: I18n.t('اللغة، المظهر، النسخ الاحتياطي',
                      'language, theme, backup'),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              I18n.t('تَمرين · يعمل بدون إنترنت', 'Tamreen · works offline'),
              style: TextStyle(fontSize: 11.5, color: dimColor(context)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _mini(BuildContext context, String value, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          value,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Text(label,
            style: TextStyle(fontSize: 10.5, color: dimColor(context)),
            maxLines: 1,
            overflow: TextOverflow.ellipsis),
      ],
    );
  }

  Widget _tile(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required String sub,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: color.withOpacity(0.14),
          borderRadius: BorderRadius.circular(11),
        ),
        child: Icon(icon, size: 18, color: color),
      ),
      title: Text(title,
          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
      subtitle: Text(sub,
          style: TextStyle(fontSize: 11, color: dimColor(context))),
      trailing: Icon(Icons.chevron_right_rounded,
          size: 20, color: dimColor(context)),
    );
  }
}
