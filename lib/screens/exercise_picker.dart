import 'package:flutter/material.dart';

import '../i18n.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/common.dart';

Future<Exercise?> showExercisePicker(BuildContext context) {
  return showAppSheet<Exercise>(
    context,
    const _PickerSheet(),
  );
}

class _PickerSheet extends StatefulWidget {
  const _PickerSheet();

  @override
  State<_PickerSheet> createState() => _PickerSheetState();
}

class _PickerSheetState extends State<_PickerSheet> {
  String _query = '';
  String _group = '';

  @override
  Widget build(BuildContext context) {
    final AppStore store = StoreScope.of(context);
    final bool ar = I18n.isAr;
    final List<Exercise> list = store.exercises.where((Exercise e) {
      final bool g = _group.isEmpty || e.group == _group;
      final bool q = _query.isEmpty ||
          e.nameAr.contains(_query) ||
          e.nameEn.toLowerCase().contains(_query.toLowerCase());
      return g && q;
    }).toList();

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.82,
      child: Column(
        children: <Widget>[
          SheetTitle(
            I18n.t('اختر تمرين', 'Pick an exercise'),
            sub: I18n.t('${store.exercises.length} تمرين في المكتبة',
                '${store.exercises.length} exercises in the library'),
            trailing: IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close_rounded),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              autofocus: false,
              onChanged: (String v) => setState(() => _query = v.trim()),
              decoration: InputDecoration(
                hintText: I18n.t('ابحث بالاسم…', 'Search by name…'),
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              children: <Widget>[
                _chip('', I18n.t('الكل', 'All')),
                ...I18n.groupKeys.map((String g) => _chip(g, I18n.group(g))),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 20),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 2),
              itemBuilder: (BuildContext c, int i) {
                final Exercise e = list[i];
                return ListTile(
                  onTap: () => Navigator.of(context).pop(e),
                  leading: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: C.groupColor(e.group).withOpacity(0.14),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(Icons.fitness_center_rounded,
                        size: 17, color: C.groupColor(e.group)),
                  ),
                  title: Text(
                    e.name(ar),
                    style: const TextStyle(
                        fontSize: 13.5, fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${I18n.group(e.group)} · ${I18n.equipment(e.equipment)}',
                    style: TextStyle(fontSize: 11, color: dimColor(context)),
                  ),
                  trailing: const Icon(Icons.add_rounded, size: 20),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String key, String label) {
    final bool sel = _group == key;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Text(label),
        selected: sel,
        onSelected: (_) => setState(() => _group = key),
        labelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: sel ? Colors.white : null,
        ),
        selectedColor: C.orange,
        showCheckmark: false,
      ),
    );
  }
}
