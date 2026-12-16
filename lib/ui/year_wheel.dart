// Колесо года: оценки тем от 1 до 10 на пятиугольнике. Нужен tokens.dart.
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'tokens.dart';

class YearWheel extends StatelessWidget {
  const YearWheel({super.key, required this.labels, required this.values, this.onTap});
  final List<String> labels; // подписи осей, по часовой от верха
  final List<int> values; // оценки 0..10, 0 = не оценено
  final ValueChanged<int>? onTap; // нажатие на ось

  int get _n => labels.length;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 300 / 270,
      child: LayoutBuilder(builder: (context, c) {
        final size = Size(c.maxWidth, c.maxHeight);
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: onTap == null
              ? null
              : (d) {
                  final o = d.localPosition - Offset(size.width / 2, size.height / 2);
                  if (o.distance < 6) return;
                  final a = (math.atan2(o.dx, -o.dy) + 2 * math.pi) % (2 * math.pi);
                  onTap!(((a / (2 * math.pi) * _n) + .5).floor() % _n);
                },
          child: CustomPaint(size: size, painter: _WheelPainter(context.pal, labels, values)),
        );
      }),
    );
  }
}

class _WheelPainter extends CustomPainter {
  _WheelPainter(this.p, this.labels, this.values);
  final Pal p;
  final List<String> labels;
  final List<int> values;

  @override
  void paint(Canvas canvas, Size size) {
    final n = labels.length;
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width * .21;
    Offset at(int i, double f) {
      final a = i * 2 * math.pi / n;
      return c + Offset(math.sin(a), -math.cos(a)) * r * f;
    }

    final grid = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = p.line;
    for (final f in [.25, .5, .75, 1.0]) {
      final path = Path()..moveTo(at(0, f).dx, at(0, f).dy);
      for (var i = 1; i < n; i++) {
        path.lineTo(at(i, f).dx, at(i, f).dy);
      }
      canvas.drawPath(path..close(), grid);
    }
    for (var i = 0; i < n; i++) {
      canvas.drawLine(c, at(i, 1), grid);
    }

    final rated = values.any((v) => v > 0);
    if (rated) {
      final path = Path();
      for (var i = 0; i < n; i++) {
        final o = at(i, values[i] / 10);
        i == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
      }
      path.close();
      canvas.drawPath(path, Paint()..color = p.brand.withValues(alpha: .16));
      canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..strokeJoin = StrokeJoin.round
            ..color = p.brand);
      for (var i = 0; i < n; i++) {
        if (values[i] <= 0) continue;
        final o = at(i, values[i] / 10);
        canvas.drawCircle(o, 5, Paint()..color = p.card);
        canvas.drawCircle(o, 3.5, Paint()..color = p.brand);
      }
    }

    for (var i = 0; i < n; i++) {
      final o = at(i, 1.15);
      final text = values[i] > 0 ? '${labels[i]} · ${values[i]}' : labels[i];
      final tp = TextPainter(
        text: TextSpan(text: text, style: TextStyle(color: p.mut, fontSize: 12, fontWeight: FontWeight.w600, fontFamily: 'Inter')),
        textDirection: TextDirection.ltr,
      )..layout();
      final dx = o.dx - c.dx;
      final x = dx.abs() < 10 ? o.dx - tp.width / 2 : (dx > 0 ? o.dx : o.dx - tp.width);
      tp.paint(canvas, Offset(x, o.dy - tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(_WheelPainter o) => o.p != p || o.labels != labels || o.values != values;
}
