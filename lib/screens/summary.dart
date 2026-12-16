import 'package:flutter/material.dart';
import '../data.dart';
import '../services.dart';
import '../ui/button.dart';
import '../ui/list.dart';
import '../ui/toast.dart';
import '../ui/tokens.dart';
import '../ui/year_card.dart';
import '../ui/year_wheel.dart';
import 'ask.dart';
import 'common.dart';
import 'home.dart';

class SummaryTab extends StatelessWidget {
  const SummaryTab({super.key, required this.store});
  final Store store;

  void _rate(BuildContext context, int t) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (c) => Scaffold(
        backgroundColor: c.pal.bg,
        body: SafeArea(
          child: RateView(
            store: store,
            topic: t,
            onClose: () => Navigator.of(c).pop(),
            onNext: () => Navigator.of(c).pop(),
            onSkip: () => Navigator.of(c).pop(),
          ),
        ),
      ),
    ));
  }

  Future<void> _run(BuildContext context, Future<void> Function() f) async {
    try {
      await f();
    } catch (_) {
      if (context.mounted) toast(context, 'Не получилось. Попробуйте ещё раз');
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final s = store;
    final vals = [for (var i = 0; i < letterTopic; i++) s.rating(i)];
    final rated = vals.where((v) => v > 0).toList();
    final avg = rated.isEmpty ? 0.0 : rated.reduce((a, b) => a + b) / rated.length;
    final stars = s.cur.star.length;
    return Body(bottom: 80, children: [
      Top('Итоги ${s.year}',
          big: true,
          right: Row(mainAxisSize: MainAxisSize.min, children: [
            Circ(Icons.ios_share_rounded, 'Поделиться текстом', () => _run(context, () => Exporter.shareText(s))),
            const SizedBox(width: 8),
            Circ(Icons.download_rounded, 'Сохранить в PDF', () => _run(context, () => Exporter.sharePdf(s))),
          ])),
      gap(4),
      YearWheel(labels: [for (var i = 0; i < letterTopic; i++) topics[i].short], values: vals, onTap: (i) => _rate(context, i)),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
        child: Text(
          rated.isEmpty
              ? '0 тем оценено. Оценка появится после вопросов темы, или нажмите на название темы.'
              : 'Средняя оценка года ${avg.toStringAsFixed(1).replaceAll('.', ',')}. Нажмите на тему, чтобы изменить оценку.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: FontSize.small, height: 1.4, color: p.mut),
        ),
      ),
      Btn(stars > 0 ? 'Открытка · $stars' : 'Открытка', wide: true, onTap: () => _postcard(context)),
      gap(16),
      for (var t = 0; t < topics.length; t++) ..._topic(context, s, t),
    ]);
  }

  List<Widget> _topic(BuildContext context, Store s, int t) {
    final qs = s.inTopic(t);
    if (qs.isEmpty) return const [];
    final p = context.pal;
    final done = qs.where((q) => s.has(q.id)).length;
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
        child: Row(children: [
          Expanded(child: Text(topics[t].name, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.ink))),
          Text('$done из ${qs.length}', style: TextStyle(fontSize: FontSize.small, color: p.mut)),
        ]),
      ),
      Group([for (final q in qs) _answerRow(context, s, q)]),
      gap(16),
    ];
  }

  Widget _answerRow(BuildContext context, Store s, Q q) {
    final p = context.pal;
    final has = s.has(q.id);
    final on = s.starred(q.id);
    return Row(children: [
      Expanded(
        child: InkWell(
          onTap: () => openAsk(context, s, q.id),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s.text(q), style: TextStyle(fontSize: FontSize.small, color: p.mut, height: 1.3)),
              const SizedBox(height: 4),
              Text(has ? s.answer(q.id) : 'Пока без ответа. Нажмите, чтобы ответить.',
                  maxLines: 4, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: FontSize.body, height: 1.4, color: has ? p.ink : p.mut)),
            ]),
          ),
        ),
      ),
      if (has)
        IconButton(
          tooltip: 'В открытку',
          onPressed: () {
            if (!s.toggleStar(q.id)) toast(context, 'В открытке до ${Store.maxStars} ответов');
          },
          icon: Icon(on ? Icons.star_rounded : Icons.star_border_rounded, color: on ? p.brand : p.mut),
        ),
    ]);
  }

  void _postcard(BuildContext context) {
    final s = store;
    final key = GlobalKey();
    final quotes = <YearQuote>[
      for (final id in s.cur.star)
        if (s.questions.where((q) => q.id == id).firstOrNull case final q? when s.has(id)) YearQuote(topics[q.t].short, s.answer(id)),
    ];
    openSheet(context, (c) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          RepaintBoundary(key: key, child: YearCard(year: s.year, quotes: quotes)),
          gap(),
          Row(children: [
            Expanded(
              child: Btn('Сохранить картинку', wide: true, onTap: () async {
                if (quotes.isEmpty) return toast(c, 'Сначала отметьте ответы звёздочкой');
                try {
                  await Exporter.shareCard(key, s.year);
                } catch (_) {
                  if (c.mounted) toast(c, 'Не получилось. Попробуйте ещё раз');
                }
              }),
            ),
          ]),
        ]));
  }
}
