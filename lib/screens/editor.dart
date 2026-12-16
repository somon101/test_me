import 'package:flutter/material.dart';
import '../data.dart';
import '../services.dart';
import '../ui/button.dart';
import '../ui/field.dart';
import '../ui/list.dart';
import '../ui/toast.dart';
import '../ui/tokens.dart';
import 'common.dart';

/// «Мои вопросы»: правка, порядок, добавление, возврат исходных.
class QuestionsScreen extends StatelessWidget {
  const QuestionsScreen({super.key, required this.store});
  final Store store;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: store,
          builder: (c, _) => Body(children: [
            Top('Мои вопросы', right: AddBtn('Вопрос', () => _edit(context, null))),
            Align(alignment: Alignment.centerLeft, child: Padding(padding: const EdgeInsets.only(bottom: 8), child: Circ(Icons.chevron_left_rounded, 'Назад', () => Navigator.of(c).pop()))),
            for (var t = 0; t < topics.length; t++) ..._topic(c, t),
            if (store.custom != null) LinkBtn('Вернуть исходные ${defaultQuestions.length} вопросов', () {
              store.resetQuestions();
              Notifier.sync(store);
            }),
          ]),
        ),
      ),
    );
  }

  List<Widget> _topic(BuildContext context, int t) {
    final p = context.pal;
    final l = store.inTopic(t);
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 4, 6),
        child: Row(children: [
          Expanded(child: Text(topics[t].name, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.ink))),
          Text('${l.length}', style: TextStyle(fontSize: FontSize.small, color: p.mut)),
        ]),
      ),
      if (l.isEmpty)
        const Empty('Вопросов в теме нет', 'Нажмите «+ Вопрос» вверху справа.')
      else
        Group([
          for (var k = 0; k < l.length; k++)
            Row(children: [
              Expanded(
                child: InkWell(
                  onTap: () => _edit(context, l[k]),
                  child: Padding(padding: const EdgeInsets.fromLTRB(16, 12, 8, 12), child: Text(store.text(l[k]), style: TextStyle(fontSize: FontSize.body, height: 1.35, color: p.ink))),
                ),
              ),
              Circ(Icons.keyboard_arrow_up_rounded, 'Выше', k > 0 ? () => store.moveQuestion(l[k].id, -1) : null, size: 36),
              const SizedBox(width: 6),
              Circ(Icons.keyboard_arrow_down_rounded, 'Ниже', k < l.length - 1 ? () => store.moveQuestion(l[k].id, 1) : null, size: 36),
              const SizedBox(width: 10),
            ]),
        ]),
      gap(8),
    ];
  }

  void _edit(BuildContext context, Q? q) {
    final ctl = TextEditingController(text: q == null ? '' : store.text(q));
    int topic = q?.t ?? 0;
    openSheet(context, (c) => StatefulBuilder(builder: (c, set) {
          final p = c.pal;
          return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            sheetTitle(c, q == null ? 'Новый вопрос' : 'Вопрос'),
            Field('Текст вопроса', controller: ctl),
            gap(),
            Text('ТЕМА', style: TextStyle(fontSize: 12.5, letterSpacing: .4, fontWeight: FontWeight.w600, color: p.mut)),
            gap(6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(Radii.item), border: Border.all(color: p.line)),
              child: DropdownButton<int>(
                value: topic,
                isExpanded: true,
                underline: const SizedBox(),
                dropdownColor: p.card,
                style: TextStyle(fontSize: FontSize.body, color: p.ink),
                items: [for (var i = 0; i < topics.length; i++) DropdownMenuItem(value: i, child: Text(topics[i].name, overflow: TextOverflow.ellipsis))],
                onChanged: (v) => set(() => topic = v ?? 0),
              ),
            ),
            gap(16),
            Btn('Сохранить', wide: true, onTap: () {
              final v = ctl.text.trim();
              if (v.isEmpty) return toast(c, 'Напишите вопрос');
              store.editQuestion(q?.id, topic, v);
              Notifier.sync(store);
              Navigator.of(c).pop();
            }),
            if (q != null) ...[
              gap(8),
              Btn('Удалить вопрос', kind: BtnKind.danger, wide: true, onTap: () {
                store.deleteQuestion(q.id);
                Notifier.sync(store);
                Navigator.of(c).pop();
                toast(context, 'Вопрос удалён');
              }),
            ],
          ]);
        })).whenComplete(ctl.dispose);
  }
}
