// Сгенерировано из library/_icons. Руками не менять: node tools/build.js
// Иконки Студии: SIcon(SIcons.plus, size: 24, color: context.pal.ink).
// Внутри — SvgLite: маленький рисовальщик SVG без сторонних пакетов (им же рисуются логотипы).
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/widgets.dart';

/// Линейная иконка из общего набора: поле 24×24, линия 1.8, цвет — из темы (по умолчанию цвет текста).
class SIcon extends StatelessWidget {
  const SIcon(this.icon, {super.key, this.size = 24, this.color});
  final String icon;
  final double size;
  final Color? color;
  static String svg(String inner) =>
      '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">$inner</svg>';
  @override
  Widget build(BuildContext context) {
    final c = color ?? DefaultTextStyle.of(context).style.color ?? const Color(0xFF808080);
    return SvgLiteView(svg(icon), width: size, height: size, color: c);
  }
}

/// SVG-картинка: путь, круг, прямоугольник, эллипс, линия, многоугольник, текст, группа, линейный и радиальный градиент.
/// Цвета: #код, rgb(), currentColor, var(--имя) (через tok), url(#градиент).
class SvgLiteView extends StatelessWidget {
  const SvgLiteView(this.svg, {super.key, this.width, this.height, this.color = const Color(0xFF808080), this.tok});
  final String svg;
  final double? width, height;
  final Color color;
  final Color? Function(String name)? tok;
  @override
  Widget build(BuildContext context) {
    final d = SvgLite.parse(svg);
    if (d == null) return SizedBox(width: width, height: height);
    var w = width, h = height;
    if (w == null && h != null) w = d.vw > 0 && d.vh > 0 ? h * d.vw / d.vh : h;
    if (h == null && w != null) h = d.vw > 0 && d.vh > 0 ? w * d.vh / d.vw : w;
    return SizedBox(width: w, height: h, child: CustomPaint(painter: _SvgPainter(d, color, tok)));
  }
}

class _SvgPainter extends CustomPainter {
  _SvgPainter(this.d, this.color, this.tok);
  final SvgLite d;
  final Color color;
  final Color? Function(String)? tok;
  @override
  void paint(Canvas canvas, Size size) => d.paint(canvas, size, color: color, tok: tok);
  @override
  bool shouldRepaint(_SvgPainter o) => o.d != d || o.color != color || o.tok != tok;
}

class SvgNode {
  SvgNode(this.tag, this.a);
  final String tag;
  final Map<String, String> a;
  final List<SvgNode> kids = [];
  String text = '';
}

class SvgLite {
  SvgLite._(this.root, this.vx, this.vy, this.vw, this.vh);
  final SvgNode root;
  final double vx, vy, vw, vh;
  final Map<String, SvgNode> ids = {};
  static final _cache = <String, SvgLite?>{};

  static SvgLite? parse(String src) => _cache.putIfAbsent(src, () => _parse(src));

  static SvgLite? _parse(String src) {
    try {
      final s = src.replaceAll(RegExp(r'<!--[\s\S]*?-->'), '').replaceAll(RegExp(r'<\?[\s\S]*?\?>'), '').replaceAll(RegExp(r'<!DOCTYPE[^>]*>', caseSensitive: false), '');
      final re = RegExp(r'''<(/?)([\w:.-]+)((?:\s+[\w:.-]+\s*=\s*(?:"[^"]*"|'[^']*'))*)\s*(/?)>|([^<]+)''');
      final at = RegExp(r'''([\w:.-]+)\s*=\s*(?:"([^"]*)"|'([^']*)')''');
      SvgNode? root;
      final stack = <SvgNode>[];
      for (final m in re.allMatches(s)) {
        if (m.group(5) != null) {
          if (stack.isNotEmpty) stack.last.text += m.group(5)!;
          continue;
        }
        final close = m.group(1) == '/', tag = m.group(2)!.split(':').last;
        if (close) {
          if (stack.isNotEmpty) stack.removeLast();
          continue;
        }
        final a = <String, String>{};
        for (final x in at.allMatches(m.group(3) ?? '')) {
          a[x.group(1)!.split(':').last] = _unesc(x.group(2) ?? x.group(3) ?? '');
        }
        final st = a.remove('style');
        if (st != null) {
          for (final kv in st.split(';')) {
            final i = kv.indexOf(':');
            if (i > 0) a[kv.substring(0, i).trim()] = kv.substring(i + 1).trim();
          }
        }
        final n = SvgNode(tag, a);
        if (stack.isEmpty) {
          root ??= n;
        } else {
          stack.last.kids.add(n);
        }
        if (m.group(4) != '/') stack.add(n);
      }
      if (root == null || root.tag != 'svg') return null;
      var vb = (root.a['viewBox'] ?? '').split(RegExp(r'[\s,]+')).where((x) => x.isNotEmpty).map(double.tryParse).toList();
      if (vb.length != 4 || vb.contains(null)) {
        final w = _num(root.a['width']) ?? 24, h = _num(root.a['height']) ?? 24;
        vb = [0, 0, w, h];
      }
      final d = SvgLite._(root, vb[0]!, vb[1]!, vb[2]!, vb[3]!);
      void walk(SvgNode n) {
        final id = n.a['id'];
        if (id != null) d.ids[id] = n;
        n.kids.forEach(walk);
      }

      walk(root);
      return d;
    } catch (_) {
      return null;
    }
  }

  static String _unesc(String s) => s.replaceAll('&lt;', '<').replaceAll('&gt;', '>').replaceAll('&quot;', '"').replaceAll('&apos;', "'").replaceAll('&amp;', '&');
  static double? _num(String? s) => s == null ? null : double.tryParse(s.trim().replaceAll(RegExp(r'px$'), ''));

  void paint(Canvas canvas, Size size, {required Color color, Color? Function(String)? tok}) {
    if (vw <= 0 || vh <= 0) return;
    final k = math.min(size.width / vw, size.height / vh);
    canvas.save();
    canvas.translate((size.width - vw * k) / 2, (size.height - vh * k) / 2);
    canvas.scale(k);
    canvas.translate(-vx, -vy);
    _Ctx(this, color, tok).node(canvas, root, const _St());
    canvas.restore();
  }
}

class _St {
  const _St({this.fill = 'black', this.stroke = 'none', this.sw = 1, this.cap = 'butt', this.join = 'miter', this.fo = 1, this.so = 1, this.fs = 16, this.fw = '400', this.ls = 0, this.anchor = 'start', this.ff = '', this.rule = 'nonzero'});
  final String fill, stroke, cap, join, fw, anchor, ff, rule;
  final double sw, fo, so, fs, ls;
  _St of(Map<String, String> a) => _St(
        fill: a['fill'] ?? fill,
        stroke: a['stroke'] ?? stroke,
        sw: SvgLite._num(a['stroke-width']) ?? sw,
        cap: a['stroke-linecap'] ?? cap,
        join: a['stroke-linejoin'] ?? join,
        fo: SvgLite._num(a['fill-opacity']) ?? fo,
        so: SvgLite._num(a['stroke-opacity']) ?? so,
        fs: SvgLite._num(a['font-size']) ?? fs,
        fw: a['font-weight'] ?? fw,
        ls: SvgLite._num(a['letter-spacing']) ?? ls,
        anchor: a['text-anchor'] ?? anchor,
        ff: a['font-family'] ?? ff,
        rule: a['fill-rule'] ?? rule,
      );
}

class _Ctx {
  _Ctx(this.d, this.color, this.tok);
  final SvgLite d;
  final Color color;
  final Color? Function(String)? tok;

  Color? col(String v) {
    v = v.trim();
    if (v.isEmpty || v == 'none' || v == 'transparent') return null;
    if (v == 'currentColor') return color;
    final vm = RegExp(r'^var\(\s*--([\w-]+)\s*(?:,\s*(.+))?\)$').firstMatch(v);
    if (vm != null) return tok?.call(vm.group(1)!) ?? (vm.group(2) != null ? col(vm.group(2)!) : color);
    if (v.startsWith('#')) {
      var h = v.substring(1);
      if (h.length == 3 || h.length == 4) h = h.split('').map((c) => '$c$c').join();
      final n = int.tryParse(h, radix: 16);
      if (n == null) return null;
      if (h.length == 6) return Color(0xFF000000 | n);
      if (h.length == 8) return Color(((n & 0xFF) << 24) | (n >> 8));
      return null;
    }
    final rm = RegExp(r'^rgba?\(([^)]*)\)$').firstMatch(v);
    if (rm != null) {
      final p = rm.group(1)!.split(RegExp(r'[\s,/]+')).where((x) => x.isNotEmpty).toList();
      int ch(String x) => x.endsWith('%') ? (double.parse(x.substring(0, x.length - 1)) * 2.55).round() : double.parse(x).round();
      final al = p.length > 3 ? (p[3].endsWith('%') ? double.parse(p[3].substring(0, p[3].length - 1)) / 100 : double.parse(p[3])) : 1.0;
      return Color.fromARGB((al * 255).round().clamp(0, 255), ch(p[0]), ch(p[1]), ch(p[2]));
    }
    const named = {'black': 0xFF000000, 'white': 0xFFFFFFFF, 'red': 0xFFFF0000, 'green': 0xFF008000, 'blue': 0xFF0000FF, 'gray': 0xFF808080, 'grey': 0xFF808080};
    final n = named[v.toLowerCase()];
    return n == null ? null : Color(n);
  }

  Paint? paintFor(String v, double op, Rect box) {
    final um = RegExp(r'^url\(\s*#([^)\s]+)\s*\)').firstMatch(v.trim());
    if (um != null) {
      final g = d.ids[um.group(1)!];
      if (g == null) return null;
      return Paint()..shader = _shader(g, box, op);
    }
    final c = col(v);
    if (c == null) return null;
    return Paint()..color = c.withValues(alpha: c.a * op);
  }

  Shader? _shader(SvgNode g, Rect box, double op) {
    var stopsN = g.kids.where((k) => k.tag == 'stop').toList();
    final href = g.a['href'];
    if (stopsN.isEmpty && href != null && href.startsWith('#')) stopsN = d.ids[href.substring(1)]?.kids.where((k) => k.tag == 'stop').toList() ?? [];
    final cols = <Color>[], offs = <double>[];
    for (final s in stopsN) {
      final c = col(s.a['stop-color'] ?? 'black') ?? const Color(0x00000000);
      final so = SvgLite._num(s.a['stop-opacity']) ?? 1;
      cols.add(c.withValues(alpha: c.a * so * op));
      offs.add(_frac(s.a['offset'], 0).clamp(0, 1));
    }
    if (cols.isEmpty) return null;
    if (cols.length == 1) {
      cols.add(cols.first);
      offs.add(1);
    }
    final user = g.a['gradientUnits'] == 'userSpaceOnUse';
    Offset pt(String? xs, String? ys, double dx, double dy) {
      final x = _frac(xs, dx), y = _frac(ys, dy);
      return user ? Offset(x, y) : Offset(box.left + x * box.width, box.top + y * box.height);
    }

    if (g.tag == 'radialGradient') {
      final c = pt(g.a['cx'], g.a['cy'], .5, .5);
      final r = _frac(g.a['r'], .5) * (user ? 1 : (box.width + box.height) / 2);
      return ui.Gradient.radial(c, r, cols, offs);
    }
    return ui.Gradient.linear(pt(g.a['x1'], g.a['y1'], 0, 0), pt(g.a['x2'], g.a['y2'], 1, 0), cols, offs);
  }

  static double _frac(String? s, double def) {
    if (s == null) return def;
    s = s.trim();
    if (s.endsWith('%')) return (double.tryParse(s.substring(0, s.length - 1)) ?? def * 100) / 100;
    return double.tryParse(s) ?? def;
  }

  Matrix4? _tf(String? t) {
    if (t == null || t.trim().isEmpty) return null;
    final m = Matrix4.identity();
    for (final f in RegExp(r'(\w+)\s*\(([^)]*)\)').allMatches(t)) {
      final v = f.group(2)!.split(RegExp(r'[\s,]+')).where((x) => x.isNotEmpty).map((x) => double.tryParse(x) ?? 0).toList();
      switch (f.group(1)) {
        case 'translate':
          m.multiply(Matrix4.translationValues(v[0], v.length > 1 ? v[1] : 0, 0));
        case 'scale':
          m.multiply(Matrix4.diagonal3Values(v[0], v.length > 1 ? v[1] : v[0], 1));
        case 'rotate':
          final a = v[0] * math.pi / 180;
          if (v.length > 2) m.multiply(Matrix4.translationValues(v[1], v[2], 0));
          m.multiply(Matrix4.rotationZ(a));
          if (v.length > 2) m.multiply(Matrix4.translationValues(-v[1], -v[2], 0));
        case 'matrix':
          if (v.length == 6) m.multiply(Matrix4(v[0], v[1], 0, 0, v[2], v[3], 0, 0, 0, 0, 1, 0, v[4], v[5], 0, 1));
      }
    }
    return m;
  }

  void node(Canvas c, SvgNode n, _St st) {
    if (const {'defs', 'linearGradient', 'radialGradient', 'stop', 'title', 'desc', 'metadata', 'style', 'clipPath', 'mask', 'symbol'}.contains(n.tag)) return;
    if (n.a['display'] == 'none' || n.a['visibility'] == 'hidden') return;
    final s = st.of(n.a);
    final op = (SvgLite._num(n.a['opacity']) ?? 1).clamp(0.0, 1.0);
    final tf = _tf(n.a['transform']);
    final group = n.tag == 'g' || n.tag == 'svg';
    final layer = group && op < 1;
    c.save();
    if (tf != null) c.transform(tf.storage);
    if (layer) c.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, op));
    if (group) {
      for (final k in n.kids) {
        node(c, k, s);
      }
    } else if (n.tag == 'text') {
      _text(c, n, s, op);
    } else {
      final p = shape(n);
      if (p != null) {
        p.fillType = s.rule == 'evenodd' ? PathFillType.evenOdd : PathFillType.nonZero;
        final box = p.getBounds();
        final f = paintFor(s.fill, s.fo * op, box);
        if (f != null && n.tag != 'line') c.drawPath(p, f..style = PaintingStyle.fill);
        final k = paintFor(s.stroke, s.so * op, box);
        if (k != null && s.sw > 0) {
          c.drawPath(
              p,
              k
                ..style = PaintingStyle.stroke
                ..strokeWidth = s.sw
                ..strokeCap = s.cap == 'round' ? StrokeCap.round : s.cap == 'square' ? StrokeCap.square : StrokeCap.butt
                ..strokeJoin = s.join == 'round' ? StrokeJoin.round : s.join == 'bevel' ? StrokeJoin.bevel : StrokeJoin.miter);
        }
      }
    }
    if (layer) c.restore();
    c.restore();
  }

  void _text(Canvas c, SvgNode n, _St s, double op) {
    final t = ([n.text, ...n.kids.map((k) => k.text)].join()).replaceAll(RegExp(r'\s+'), ' ').trim();
    if (t.isEmpty) return;
    final fc = col(s.fill);
    if (fc == null) return;
    final fam = s.ff.split(',').map((x) => x.trim().replaceAll(RegExp('["\']'), '')).where((x) => x.isNotEmpty).toList();
    final w = int.tryParse(s.fw) ?? (s.fw == 'bold' ? 700 : 400);
    final tp = TextPainter(
      text: TextSpan(
        text: t,
        style: TextStyle(
          color: fc.withValues(alpha: fc.a * s.fo * op),
          fontSize: s.fs,
          letterSpacing: s.ls,
          fontWeight: FontWeight.values[((w / 100).round() - 1).clamp(0, 8)],
          fontFamily: fam.isEmpty ? null : fam.first,
          fontFamilyFallback: fam.length > 1 ? fam.sublist(1) : null,
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    var x = SvgLite._num(n.a['x']) ?? 0;
    final y = SvgLite._num(n.a['y']) ?? 0;
    if (s.anchor == 'middle') x -= tp.width / 2;
    if (s.anchor == 'end') x -= tp.width;
    tp.paint(c, Offset(x, y - tp.computeDistanceToActualBaseline(TextBaseline.alphabetic)));
  }

  Path? shape(SvgNode n) {
    double v(String k, [double def = 0]) => SvgLite._num(n.a[k]) ?? def;
    switch (n.tag) {
      case 'path':
        return svgPath(n.a['d'] ?? '');
      case 'rect':
        final w = v('width'), h = v('height');
        if (w <= 0 || h <= 0) return null;
        var rx = SvgLite._num(n.a['rx']), ry = SvgLite._num(n.a['ry']);
        rx ??= ry ?? 0;
        ry ??= rx;
        return Path()..addRRect(RRect.fromRectXY(Rect.fromLTWH(v('x'), v('y'), w, h), math.min(rx, w / 2), math.min(ry, h / 2)));
      case 'circle':
        return Path()..addOval(Rect.fromCircle(center: Offset(v('cx'), v('cy')), radius: v('r')));
      case 'ellipse':
        return Path()..addOval(Rect.fromCenter(center: Offset(v('cx'), v('cy')), width: v('rx') * 2, height: v('ry') * 2));
      case 'line':
        return Path()
          ..moveTo(v('x1'), v('y1'))
          ..lineTo(v('x2'), v('y2'));
      case 'polyline':
      case 'polygon':
        final p = (n.a['points'] ?? '').split(RegExp(r'[\s,]+')).where((x) => x.isNotEmpty).map((x) => double.tryParse(x) ?? 0).toList();
        if (p.length < 4) return null;
        final path = Path()..moveTo(p[0], p[1]);
        for (var i = 2; i + 1 < p.length; i += 2) {
          path.lineTo(p[i], p[i + 1]);
        }
        if (n.tag == 'polygon') path.close();
        return path;
    }
    return null;
  }
}

/// Путь из атрибута d: M L H V C S Q T A Z, большие и маленькие буквы.
Path svgPath(String d) {
  final p = Path();
  var i = 0;
  double cx = 0, cy = 0, sx = 0, sy = 0, lcx = 0, lcy = 0, lqx = 0, lqy = 0;
  var cmd = '', prev = '';
  void ws() {
    while (i < d.length && (d[i] == ' ' || d[i] == ',' || d[i] == '\n' || d[i] == '\t' || d[i] == '\r')) {
      i++;
    }
  }

  bool isNum() {
    ws();
    if (i >= d.length) return false;
    final ch = d.codeUnitAt(i);
    return (ch >= 48 && ch <= 57) || ch == 45 || ch == 43 || ch == 46;
  }

  double num() {
    ws();
    final m = RegExp(r'[-+]?(?:\d*\.\d+|\d+\.?)(?:[eE][-+]?\d+)?').matchAsPrefix(d, i);
    if (m == null) throw const FormatException('число');
    i = m.end;
    return double.parse(m.group(0)!);
  }

  bool flag() {
    ws();
    final f = d[i];
    i++;
    return f == '1';
  }

  while (true) {
    ws();
    if (i >= d.length) break;
    final ch = d[i];
    if (RegExp(r'[MmLlHhVvCcSsQqTtAaZz]').hasMatch(ch)) {
      cmd = ch;
      i++;
    } else if (!isNum() || cmd.isEmpty) {
      break;
    }
    final rel = cmd == cmd.toLowerCase();
    final up = cmd.toUpperCase();
    final ox = rel ? cx : 0.0, oy = rel ? cy : 0.0;
    try {
      switch (up) {
        case 'M':
          cx = ox + num();
          cy = oy + num();
          sx = cx;
          sy = cy;
          p.moveTo(cx, cy);
          cmd = rel ? 'l' : 'L';
        case 'L':
          cx = ox + num();
          cy = oy + num();
          p.lineTo(cx, cy);
        case 'H':
          cx = ox + num();
          p.lineTo(cx, cy);
        case 'V':
          cy = (rel ? cy : 0) + num();
          p.lineTo(cx, cy);
        case 'C':
          final x1 = ox + num(), y1 = oy + num(), x2 = ox + num(), y2 = oy + num();
          cx = ox + num();
          cy = oy + num();
          p.cubicTo(x1, y1, x2, y2, cx, cy);
          lcx = x2;
          lcy = y2;
        case 'S':
          final rx = 'CS'.contains(prev) ? 2 * cx - lcx : cx, ry = 'CS'.contains(prev) ? 2 * cy - lcy : cy;
          final x2 = ox + num(), y2 = oy + num();
          cx = ox + num();
          cy = oy + num();
          p.cubicTo(rx, ry, x2, y2, cx, cy);
          lcx = x2;
          lcy = y2;
        case 'Q':
          lqx = ox + num();
          lqy = oy + num();
          cx = ox + num();
          cy = oy + num();
          p.quadraticBezierTo(lqx, lqy, cx, cy);
        case 'T':
          lqx = 'QT'.contains(prev) ? 2 * cx - lqx : cx;
          lqy = 'QT'.contains(prev) ? 2 * cy - lqy : cy;
          cx = ox + num();
          cy = oy + num();
          p.quadraticBezierTo(lqx, lqy, cx, cy);
        case 'A':
          final rx = num().abs(), ry = num().abs(), rot = num();
          final large = flag(), sweep = flag();
          cx = ox + num();
          cy = oy + num();
          if (rx == 0 || ry == 0) {
            p.lineTo(cx, cy);
          } else {
            p.arcToPoint(Offset(cx, cy), radius: Radius.elliptical(rx, ry), rotation: rot, largeArc: large, clockwise: sweep);
          }
        case 'Z':
          p.close();
          cx = sx;
          cy = sy;
      }
    } catch (_) {
      break;
    }
    prev = up;
    if (up == 'Z') cmd = '';
  }
  return p;
}

/// Общий набор иконок: SIcons.имя (внутренность SVG поля 24×24). SIcons.all — все по имени.
class SIcons {
  static const plus = '<path d="M12 5v14M5 12h14"/>';
  static const close = '<path d="M6 6l12 12M18 6L6 18"/>';
  static const check = '<path d="M5 12.5l4.5 4.5L19 7.5"/>';
  static const search = '<circle cx="11" cy="11" r="6.5"/><path d="M16 16l4 4"/>';
  static const edit = '<path d="M4 20h4L19 9l-4-4L4 16z"/><path d="M13.5 6.5l4 4"/>';
  static const trash = '<path d="M4 7h16M9 7V5h6v2M6.5 7l1 13h9l1-13M10 11v5M14 11v5"/>';
  static const copy = '<rect x="8" y="8" width="12" height="12" rx="2"/><path d="M16 8V5a1 1 0 0 0-1-1H5a1 1 0 0 0-1 1v10a1 1 0 0 0 1 1h3"/>';
  static const download = '<path d="M12 4v10M8 10l4 4 4-4M5 19h14"/>';
  static const share = '<circle cx="6" cy="12" r="2.5"/><circle cx="17" cy="6" r="2.5"/><circle cx="17" cy="18" r="2.5"/><path d="M8.2 10.8l6.6-3.6M8.2 13.2l6.6 3.6"/>';
  static const link = '<path d="M10 14a4 4 0 0 0 5.7 0l3-3a4 4 0 0 0-5.7-5.7l-1 1"/><path d="M14 10a4 4 0 0 0-5.7 0l-3 3a4 4 0 0 0 5.7 5.7l1-1"/>';
  static const more = '<path d="M5 12h.01M12 12h.01M19 12h.01" stroke-width="3"/>';
  static const refresh = '<path d="M4.5 12a7.5 7.5 0 1 0 2.2-5.3M4.5 4v4h4"/>';
  static const chevronLeft = '<path d="M15 6l-6 6 6 6"/>';
  static const chevronRight = '<path d="M9 6l6 6-6 6"/>';
  static const chevronDown = '<path d="M6 9l6 6 6-6"/>';
  static const arrowRight = '<path d="M5 12h14M13 6l6 6-6 6"/>';
  static const sort = '<path d="M8 9l4-4 4 4M8 15l4 4 4-4"/>';
  static const external = '<path d="M14 4h6v6M20 4l-9 9M18 14v5a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1V7a1 1 0 0 1 1-1h5"/>';
  static const logout = '<path d="M14 4h5v16h-5M10 8l-4 4 4 4M6 12h10"/>';
  static const file = '<path d="M14 3H7a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V8z"/><path d="M14 3v5h5"/>';
  static const image = '<rect x="3" y="4" width="18" height="16" rx="3.5"/><circle cx="15.5" cy="9.5" r="1.6"/><path d="M4 17.5l4.6-4.8a1 1 0 0 1 1.5.1l2.4 3.1 1.8-2.3a1 1 0 0 1 1.5 0L20 16"/>';
  static const video = '<rect x="2.5" y="6" width="13" height="12" rx="3"/><path d="M15.5 10.5l4.3-2.6a.8.8 0 0 1 1.2.7v6.8a.8.8 0 0 1-1.2.7l-4.3-2.6"/><path d="M7.5 10v4l3.2-2z"/>';
  static const code = '<path d="M8 7l-5 5 5 5M16 7l5 5-5 5M13.5 5l-3 14"/>';
  static const chart = '<path d="M4 20V10M10 20V4M16 20v-7M21 20H3"/>';
  static const play = '<path d="M8 5.5v13l10-6.5z"/>';
  static const pause = '<path d="M9 5v14M15 5v14"/>';
  static const user = '<circle cx="12" cy="12" r="9"/><circle cx="12" cy="10" r="3"/><path d="M6.6 18.4a6.5 6.5 0 0 1 10.8 0"/>';
  static const chat = '<path d="M4 5h16v11H9l-5 4z"/><path d="M8 9.5h8M8 12.5h5"/>';
  static const call = '<path d="M5 4h3.5l1.5 4-2 1.5a11 11 0 0 0 6.5 6.5L16 14l4 1.5V19a1 1 0 0 1-1 1A15 15 0 0 1 4 5a1 1 0 0 1 1-1z"/>';
  static const message = '<path d="M4 12a8 8 0 1 1 3.2 6.4L4 19.5l1.1-3.2A8 8 0 0 1 4 12z"/>';
  static const smile = '<circle cx="12" cy="12" r="8.5"/><path d="M9 10h.01M15 10h.01M8.8 14a4.3 4.3 0 0 0 6.4 0"/>';
  static const info = '<circle cx="12" cy="12" r="9"/><path d="M12 11v5M12 8h.01"/>';
  static const error = '<circle cx="12" cy="12" r="9"/><path d="M12 8v5M12 16h.01"/>';
  static const lock = '<rect x="5" y="11" width="14" height="9" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/>';
  static const eye = '<path d="M2.5 12S6 5.5 12 5.5 21.5 12 21.5 12 18 18.5 12 18.5 2.5 12 2.5 12z"/><circle cx="12" cy="12" r="3"/>';
  static const eyeOff = '<path d="M3 3l18 18M10.6 6a9.5 9.5 0 0 1 1.4-.1c6 0 9.5 6.6 9.5 6.6a16 16 0 0 1-2.3 3M6.6 6.7C4 8.4 2.5 12 2.5 12S6 18.5 12 18.5c1.6 0 3-.4 4.2-1.1M9.9 9.9a3 3 0 0 0 4.2 4.2"/>';
  static const shield = '<path d="M12 3l7 3v5c0 4.5-3 8-7 10-4-2-7-5.5-7-10V6z"/>';
  static const clock = '<circle cx="12" cy="13" r="7.5"/><path d="M12 9.5V13l2.5 1.5M5 4.5L3 6.5M19 4.5l2 2"/>';
  static const bolt = '<path d="M13 3L5 13.5h6L10.5 21 19 10.5h-6z"/>';
  static const wallet = '<path d="M4 7.5A2.5 2.5 0 0 1 6.5 5H18v3"/><rect x="4" y="8" width="16" height="11" rx="2.5"/><path d="M16 13.5h.01"/>';
  static const card = '<rect x="3" y="5.5" width="18" height="13" rx="2.5"/><path d="M3 10h18M7 15h3"/>';
  static const cart = '<path d="M3 4h2l2.2 10.2a1.5 1.5 0 0 0 1.5 1.2h8.6a1.5 1.5 0 0 0 1.5-1.1L20.5 8H6.2"/><circle cx="9.5" cy="19.5" r="1.3"/><circle cx="16.5" cy="19.5" r="1.3"/>';
  static const tag = '<path d="M20.6 13.4l-7.2 7.2a2 2 0 0 1-2.8 0L3 13V3h10l7.6 7.6a2 2 0 0 1 0 2.8z"/><circle cx="7.5" cy="7.5" r="1.3"/>';
  static const mic = '<rect x="9" y="3" width="6" height="11" rx="3"/><path d="M5 11a7 7 0 0 0 14 0M12 18v3"/>';
  static const star = '<path d="M12 4l2.4 5 5.4.6-4 3.7 1.1 5.4L12 16l-4.9 2.7 1.1-5.4-4-3.7 5.4-.6z"/>';
  static const bell = '<path d="M6 16v-5a6 6 0 0 1 12 0v5l1.5 2h-15z"/><path d="M10 20a2 2 0 0 0 4 0"/>';
  static const target = '<circle cx="12" cy="12" r="8"/><circle cx="12" cy="12" r="3.5"/>';
  static const chevronUp = '<path d="M6 15l6-6 6 6"/>';
  static const backspace = '<path d="M9 6h10v12H9l-5-6z"/><path d="M12 10l4 4M16 10l-4 4"/>';
  static const settings = '<path d="M5 7h9M18 7h1M5 17h1M10 17h9"/><circle cx="16" cy="7" r="2"/><circle cx="8" cy="17" r="2"/>';

  static const all = <String, String>{
    'plus': plus,
    'close': close,
    'check': check,
    'search': search,
    'edit': edit,
    'trash': trash,
    'copy': copy,
    'download': download,
    'share': share,
    'link': link,
    'more': more,
    'refresh': refresh,
    'chevron-left': chevronLeft,
    'chevron-right': chevronRight,
    'chevron-down': chevronDown,
    'arrow-right': arrowRight,
    'sort': sort,
    'external': external,
    'logout': logout,
    'file': file,
    'image': image,
    'video': video,
    'code': code,
    'chart': chart,
    'play': play,
    'pause': pause,
    'user': user,
    'chat': chat,
    'call': call,
    'message': message,
    'smile': smile,
    'info': info,
    'error': error,
    'lock': lock,
    'eye': eye,
    'eye-off': eyeOff,
    'shield': shield,
    'clock': clock,
    'bolt': bolt,
    'wallet': wallet,
    'card': card,
    'cart': cart,
    'tag': tag,
    'mic': mic,
    'star': star,
    'bell': bell,
    'target': target,
    'chevron-up': chevronUp,
    'backspace': backspace,
    'settings': settings,
  };
}
