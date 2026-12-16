import 'package:flutter/material.dart';
import '../data.dart';
import '../ui/button.dart';
import '../ui/field.dart';
import '../ui/list.dart';
import '../ui/toast.dart';
import '../ui/toggle.dart';
import '../ui/tokens.dart';
import '../services.dart';
import 'common.dart';

class GoalsTab extends StatelessWidget {
  const GoalsTab({super.key, required this.store});
  final Store store;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final s = store;
    final goals = s.goals;
    final done = goals.where(s.goalDone).length;
    return Body(bottom: 80, children: [
      Top('Цели на ${s.year + 1}', big: true, right: AddBtn('Цель', () => _add(context))),
      gap(4),
      if (goals.isEmpty)
        const Empty('Целей пока нет', 'Ответьте на вопросы о будущем, они станут целями сами. Или нажмите «+ Цель» вверху справа.')
      else
        for (final g in goals) ...[
          Row2(
            g.text,
            card: true,
            subtitle: g.from,
            titleColor: s.goalDone(g) ? p.mut : null,
            leading: _Tick(on: s.goalDone(g)),
            onTap: () => s.toggleGoal(g),
          ),
          gap(8),
        ],
      gap(4),
      Group([
        Row2(
          'Проверить цели',
          subtitle: '16 июня ${s.year + 1} · выполнено $done из ${goals.length}',
          leading: Icon(Icons.notifications_none_rounded, size: 22, color: p.ink),
          right: Toggle(
            value: s.remind,
            onChanged: (v) async {
              s.setRemind(v);
              if (v) await Notifier.askPermission();
              Notifier.sync(s);
              if (context.mounted) toast(context, v ? 'Напомним в июне' : 'Напоминание выключено');
            },
          ),
        ),
      ]),
    ]);
  }

  void _add(BuildContext context) {
    final ctl = TextEditingController();
    openSheet(context, (c) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          sheetTitle(c, 'Новая цель'),
          Field('Цель', hint: 'Например, выучить 100 слов', controller: ctl),
          gap(16),
          Btn('Добавить', wide: true, onTap: () {
            final v = ctl.text.trim();
            if (v.isEmpty) return toast(c, 'Напишите цель');
            store.addGoal(v);
            Notifier.sync(store);
            Navigator.of(c).pop();
          }),
        ])).whenComplete(ctl.dispose);
  }
}

class _Tick extends StatelessWidget {
  const _Tick({required this.on});
  final bool on;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return AnimatedContainer(
      duration: Motion.fast,
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: on ? p.accent : Colors.transparent,
        border: Border.all(color: on ? p.accent : p.mut, width: 1.5),
      ),
      child: on ? Icon(Icons.check_rounded, size: 15, color: p.onAccent) : null,
    );
  }
}
