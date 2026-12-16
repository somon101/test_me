import 'package:flutter/material.dart';
import '../data.dart';
import '../ui/chip.dart';
import '../ui/list.dart';
import '../ui/toast.dart';
import '../ui/tokens.dart';
import 'common.dart';

/// Кнопка с годом в шапке: открывает архив лет.
class YearButton extends StatelessWidget {
  const YearButton({super.key, required this.store});
  final Store store;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return GestureDetector(
      onTap: () => openYears(context, store),
      child: Container(
        height: 40,
        padding: const EdgeInsets.only(left: 14, right: 8),
        decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(Radii.pill)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text('${store.year}', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.ink)),
          Icon(Icons.keyboard_arrow_down_rounded, size: 20, color: p.ink),
        ]),
      ),
    );
  }
}

Future<void> openYears(BuildContext context, Store s) {
  return openSheet(context, (c) {
    final m = s.main;
    final now = DateTime.now().year;
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      sheetTitle(c, 'Год'),
      Group([
        for (final y in s.yearList)
          Row2(
            '$y',
            subtitle: '${m.where((q) => (s.years[y]?.a[q.id] ?? '').trim().isNotEmpty).length} из ${m.length} ответов',
            right: y == s.year ? const Chip2('выбран') : Icon(Icons.chevron_right_rounded, color: c.pal.mut),
            onTap: () {
              s.selectYear(y);
              Navigator.of(c).pop();
            },
          ),
      ]),
      if (s.canStartNextYear && s.yearList.first >= now) ...[
        gap(4),
        LinkBtn('Начать ${s.yearList.first + 1} год', () {
          final n = s.startNextYear();
          Navigator.of(c).pop();
          toast(context, '$n год начат, ${n - 1} остался в архиве');
        }),
      ],
    ]);
  });
}
