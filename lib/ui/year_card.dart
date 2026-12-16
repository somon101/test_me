// Открытка итогов: год и любимые ответы. Нужен tokens.dart.
import 'package:flutter/material.dart';
import 'tokens.dart';

class YearQuote {
  const YearQuote(this.label, this.text);
  final String label; // тема
  final String text; // ответ
}

class YearCard extends StatelessWidget {
  const YearCard({super.key, required this.year, required this.quotes, this.minHeight = 380});
  final int year;
  final List<YearQuote> quotes;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
      constraints: BoxConstraints(minHeight: minHeight),
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(Radii.card), border: Border.all(color: p.line)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Text('Мой год', style: TextStyle(color: p.mut, fontSize: FontSize.small, fontWeight: FontWeight.w700)),
        Text('$year', style: TextStyle(color: p.ink, fontSize: 44, height: 1.1, fontWeight: FontWeight.w800, letterSpacing: -1.3)),
        const SizedBox(height: 10),
        if (quotes.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 60),
            child: Text('Отметьте звёздочкой от 3 до 5 любимых ответов. Они появятся здесь.', style: TextStyle(color: p.mut, fontSize: 15, height: 1.4)),
          )
        else
          for (final q in quotes)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(border: Border(top: BorderSide(color: p.line))),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(q.label, style: TextStyle(color: p.mut, fontSize: 12, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(q.text, style: TextStyle(color: p.ink, fontSize: 16, height: 1.4, fontWeight: FontWeight.w600)),
              ]),
            ),
        const SizedBox(height: 20),
        Text('Итоги года', style: TextStyle(color: p.mut, fontSize: 12.5, fontWeight: FontWeight.w700)),
      ]),
    );
  }
}
