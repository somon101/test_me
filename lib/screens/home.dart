import 'package:flutter/material.dart';
import '../data.dart';
import '../ui/button.dart';
import '../ui/chip.dart';
import '../ui/list.dart';
import '../ui/progress_bar.dart';
import '../ui/toast.dart';
import '../ui/tokens.dart';
import 'ask.dart';
import 'common.dart';
import 'shell.dart';
import 'year_sheet.dart';

void openAsk(BuildContext context, Store s, String id) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => AskScreen(store: s, startId: id)));
}

class HomeTab extends StatelessWidget {
  const HomeTab({super.key, required this.store});
  final Store store;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final s = store;
    final h = DateTime.now().hour;
    final hello = h < 5 ? 'Доброй ночи' : h < 12 ? 'Доброе утро' : h < 18 ? 'Добрый день' : 'Добрый вечер';
    final m = s.main;
    final n = m.where((q) => s.has(q.id)).length;
    final q = s.nextQuestion;
    final doneToday = s.daily && s.answeredToday && s.isCurrentYear;
    return Body(bottom: 80, children: [
      Top('Итоги ${s.year}', big: true, right: YearButton(store: s)),
      Padding(padding: const EdgeInsets.fromLTRB(4, 0, 0, 12), child: Text(hello, style: TextStyle(fontSize: FontSize.body, color: p.mut))),
      ProgressLine(value: n, target: m.isEmpty ? 1 : m.length),
      gap(14),
      _dayCard(context, p, s, q, doneToday, n),
      gap(18),
      const Label('Темы'),
      for (var t = 0; t < letterTopic; t++) ...[_topicRow(context, s, t), gap(8)],
    ]);
  }

  Widget _dayCard(BuildContext context, Pal p, Store s, Q? q, bool doneToday, int n) {
    String kick;
    String title;
    String? body;
    String btn;
    VoidCallback go;
    if (q == null) {
      kick = 'Готово';
      title = 'Все вопросы пройдены';
      body = 'Посмотрите колесо года и соберите открытку.';
      btn = 'Открыть итоги';
      go = () => tab.value = 1;
    } else if (doneToday) {
      kick = 'На сегодня всё';
      title = 'Следующий вопрос завтра в ${s.time}';
      body = 'Ответ сохранён. Можно ответить ещё, если хочется.';
      btn = 'Ответить ещё';
      go = () => openAsk(context, s, q.id);
    } else {
      kick = '${s.daily ? 'Вопрос дня' : 'Следующий вопрос'} · ${topics[q.t].short}';
      title = s.text(q);
      btn = n == 0 ? 'Начать' : 'Ответить';
      go = () => openAsk(context, s, q.id);
    }
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(Radii.card), border: Border.all(color: p.line)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(kick, style: TextStyle(fontSize: FontSize.small, fontWeight: FontWeight.w600, color: p.mut)),
        gap(8),
        Text(title, style: TextStyle(fontSize: 21, height: 1.25, fontWeight: FontWeight.w800, color: p.ink, letterSpacing: -.4)),
        if (body != null) ...[gap(6), Text(body, style: TextStyle(fontSize: FontSize.body, height: 1.4, color: p.mut))],
        gap(16),
        Btn(btn, wide: true, onTap: go),
      ]),
    );
  }

  Widget _topicRow(BuildContext context, Store s, int t) {
    final ids = s.inTopic(t);
    final d = ids.where((q) => s.has(q.id)).length;
    final r = s.rating(t);
    return Row2(
      topics[t].name,
      card: true,
      subtitle: r > 0 ? 'Оценка $r из 10' : null,
      right: d == ids.length && d > 0
          ? Chip2('$d из ${ids.length}')
          : Text('$d из ${ids.length}', style: TextStyle(fontSize: FontSize.small, color: context.pal.mut)),
      onTap: () {
        if (ids.isEmpty) return toast(context, 'В теме 0 вопросов');
        openAsk(context, s, (ids.where((q) => !s.has(q.id)).firstOrNull ?? ids.first).id);
      },
    );
  }
}
