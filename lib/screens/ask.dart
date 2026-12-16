import 'package:flutter/material.dart';
import '../data.dart';
import '../services.dart';
import '../ui/answer_field.dart';
import '../ui/button.dart';
import '../ui/progress_bar.dart';
import '../ui/toast.dart';
import '../ui/tokens.dart';
import 'common.dart';
import 'shell.dart';

/// Вопрос за вопросом. Внутри же показывается оценка темы после последнего вопроса.
class AskScreen extends StatefulWidget {
  const AskScreen({super.key, required this.store, required this.startId});
  final Store store;
  final String startId;
  @override
  State<AskScreen> createState() => _AskScreenState();
}

class _AskScreenState extends State<AskScreen> {
  Store get s => widget.store;
  late List<Q> list = s.ordered;
  late int i = list.indexWhere((q) => q.id == widget.startId).clamp(0, list.length - 1);
  final ctl = TextEditingController();
  final voice = Voice();
  bool listening = false;
  bool pastOpen = false;
  int? rateTopic; // не null = показываем оценку темы
  Q? rateNext;
  int rateValue = 0;

  Q get q => list[i];

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    ctl.text = s.cur.a[q.id] ?? '';
    ctl.selection = TextSelection.collapsed(offset: ctl.text.length);
    pastOpen = false;
  }

  @override
  void dispose() {
    voice.stop();
    ctl.dispose();
    super.dispose();
  }

  void _stopMic() {
    if (listening) {
      voice.stop();
      listening = false;
    }
  }

  Future<void> _mic() async {
    if (listening) {
      _stopMic();
      setState(() {});
      return;
    }
    final base = ctl.text.trim().isEmpty ? '' : '${ctl.text.trim()} ';
    setState(() => listening = true);
    final err = await voice.start(
      onText: (t) {
        if (!mounted) return;
        ctl.text = '$base$t';
        ctl.selection = TextSelection.collapsed(offset: ctl.text.length);
        s.setAnswer(q.id, ctl.text);
        setState(() {});
      },
      onStop: () {
        if (mounted) setState(() => listening = false);
      },
    );
    if (err != null && mounted) {
      setState(() => listening = false);
      toast(context, err);
    }
  }

  void _close() {
    _stopMic();
    if (s.has(q.id) && s.isCurrentYear) s.markToday();
    Notifier.sync(s);
    Navigator.of(context).pop();
  }

  void _next() {
    _stopMic();
    final nx = i + 1 < list.length ? list[i + 1] : null;
    final end = nx == null || nx.t != q.t;
    final topicHasAnswer = list.any((x) => x.t == q.t && s.has(x.id));
    if (end && q.t < letterTopic && s.rating(q.t) == 0 && topicHasAnswer) {
      setState(() {
        rateTopic = q.t;
        rateNext = nx;
        rateValue = 0;
      });
      return;
    }
    _cont(nx);
  }

  void _cont(Q? nx) {
    if (s.has(q.id) && s.isCurrentYear) s.markToday();
    Notifier.sync(s);
    if (nx == null) {
      toast(context, 'Все вопросы пройдены');
      tab.value = 1;
      Navigator.of(context).pop();
      return;
    }
    if (s.daily && s.isCurrentYear) {
      toast(context, 'Сохранено. Следующий вопрос завтра');
      tab.value = 0;
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      rateTopic = null;
      i += 1;
      _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final m = s.main;
    final topic = topics[q.t];
    final inTopic = list.where((x) => x.t == q.t).toList();
    final pos = q.t < letterTopic ? m.indexWhere((x) => x.id == q.id) + 1 : m.length;
    return PopScope(
      onPopInvokedWithResult: (_, __) => _stopMic(),
      child: Scaffold(
        backgroundColor: p.bg,
        body: SafeArea(
          child: rateTopic != null ? _rate(context) : _question(context, p, m, topic, inTopic, pos),
        ),
      ),
    );
  }

  Widget _question(BuildContext context, Pal p, List<Q> m, Topic topic, List<Q> inTopic, int pos) {
    final past = s.yearAnswer(s.year - 1, q.id);
    final last = i == list.length - 1;
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Row(children: [
          Circ(Icons.close_rounded, 'Закрыть', _close),
          const SizedBox(width: 14),
          Expanded(child: ProgressLine(value: pos, target: m.isEmpty ? 1 : m.length, showLabel: false)),
        ]),
      ),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          children: [
            Text(q.t < letterTopic ? '${topic.name} · ${inTopic.indexOf(q) + 1} из ${inTopic.length}' : topic.name,
                style: TextStyle(fontSize: FontSize.small, fontWeight: FontWeight.w600, color: p.mut)),
            gap(8),
            Text(s.text(q), style: TextStyle(fontSize: 24, height: 1.25, fontWeight: FontWeight.w800, color: p.ink, letterSpacing: -.5)),
            gap(16),
            if (past != null) ...[
              GestureDetector(
                onTap: () => setState(() => pastOpen = !pastOpen),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(Radii.item), border: Border.all(color: p.line)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${s.year - 1} год, ваш ответ', style: TextStyle(fontSize: FontSize.small, fontWeight: FontWeight.w700, color: p.mut)),
                    gap(4),
                    Text(past, maxLines: pastOpen ? null : 2, overflow: pastOpen ? null : TextOverflow.ellipsis, style: TextStyle(fontSize: FontSize.body, height: 1.4, color: p.ink)),
                  ]),
                ),
              ),
              gap(),
            ],
            AnswerField(
              controller: ctl,
              listening: listening,
              onMic: _mic,
              minHeight: 200,
              onChanged: (v) {
                s.setAnswer(q.id, v);
                setState(() {});
              },
            ),
            gap(8),
            SizedBox(
              height: 22,
              child: s.has(q.id)
                  ? Row(children: [Icon(Icons.check_rounded, size: 16, color: p.mut), const SizedBox(width: 6), Text('Сохранено', style: TextStyle(fontSize: FontSize.small, color: p.mut))])
                  : null,
            ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        child: Row(children: [
          Opacity(
            opacity: i > 0 ? 1 : 0,
            child: Circ(Icons.chevron_left_rounded, 'Предыдущий вопрос', i > 0
                ? () {
                    _stopMic();
                    setState(() {
                      i -= 1;
                      _load();
                    });
                  }
                : null, size: 52),
          ),
          const SizedBox(width: 10),
          Expanded(child: Btn(last ? 'Готово' : (s.daily && s.isCurrentYear ? 'Сохранить' : 'Дальше'), wide: true, onTap: _next)),
        ]),
      ),
    ]);
  }

  Widget _rate(BuildContext context) => RateView(
        store: s,
        topic: rateTopic!,
        onClose: () {
          tab.value = 0;
          Navigator.of(context).pop();
        },
        onNext: () => _cont(rateNext),
        onSkip: () => _cont(rateNext),
      );
}

/// Оценка темы 1–10.
class RateView extends StatefulWidget {
  const RateView({super.key, required this.store, required this.topic, required this.onClose, required this.onNext, required this.onSkip});
  final Store store;
  final int topic;
  final VoidCallback onClose;
  final VoidCallback onNext;
  final VoidCallback onSkip;
  @override
  State<RateView> createState() => _RateViewState();
}

class _RateViewState extends State<RateView> {
  late int v = widget.store.rating(widget.topic);

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 0), child: Align(alignment: Alignment.centerLeft, child: Circ(Icons.close_rounded, 'Закрыть', widget.onClose))),
      Expanded(
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 20, 20, 12), children: [
          Text(topics[widget.topic].name, style: TextStyle(fontSize: FontSize.small, fontWeight: FontWeight.w600, color: p.mut)),
          gap(8),
          Text('Как вы оцениваете эту сторону года?', style: TextStyle(fontSize: 24, height: 1.25, fontWeight: FontWeight.w800, color: p.ink, letterSpacing: -.5)),
          gap(24),
          LayoutBuilder(builder: (c, box) {
            final w = (box.maxWidth - 4 * 8) / 5;
            return Wrap(spacing: 8, runSpacing: 8, children: [
              for (var n = 1; n <= 10; n++)
                GestureDetector(
                  onTap: () => setState(() => v = n),
                  child: AnimatedContainer(
                    duration: Motion.fast,
                    width: w,
                    height: 56,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: v == n ? p.brandSoft : p.card,
                      borderRadius: BorderRadius.circular(Radii.item),
                      border: Border.all(color: v == n ? p.brand : p.line, width: v == n ? 1.5 : 1),
                    ),
                    child: Text('$n', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: p.ink)),
                  ),
                ),
            ]);
          }),
          gap(10),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('1 · тяжело', style: TextStyle(fontSize: FontSize.small, color: p.mut)),
            Text('10 · прекрасно', style: TextStyle(fontSize: FontSize.small, color: p.mut)),
          ]),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: Column(children: [
          Btn('Дальше', wide: true, onTap: v == 0 ? null : () {
            widget.store.setRating(widget.topic, v);
            widget.onNext();
          }),
          LinkBtn('Оценить позже', widget.onSkip),
        ]),
      ),
    ]);
  }
}
