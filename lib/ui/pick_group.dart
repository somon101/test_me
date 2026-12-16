// Группа с выбором (из GuYo). Нужен tokens.dart.
import 'package:flutter/material.dart';
import 'tokens.dart';

class PickItem {
  const PickItem(this.title, {this.subtitle, this.enabled = true});
  final String title;
  final String? subtitle;
  final bool enabled;
}

class PickGroup extends StatelessWidget {
  const PickGroup({super.key, this.header, required this.items, required this.value, required this.onChanged});
  final String? header;
  final List<PickItem> items;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      if (header != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 8, 6),
          child: Text(header!.toUpperCase(), style: TextStyle(fontSize: 12.5, letterSpacing: .4, fontWeight: FontWeight.w600, color: p.mut)),
        ),
      Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: p.card, border: Border.all(color: p.line), borderRadius: BorderRadius.circular(Radii.item)),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, indent: 16, color: p.line),
            _PickRow(item: items[i], selected: i == value, onTap: () => onChanged(i)),
          ],
        ]),
      ),
    ]);
  }
}

class _PickRow extends StatelessWidget {
  const _PickRow({required this.item, required this.selected, required this.onTap});
  final PickItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Opacity(
      opacity: item.enabled ? 1 : .4,
      child: InkWell(
        onTap: item.enabled ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                Text(item.title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: p.ink)),
                if (item.subtitle != null)
                  Padding(padding: const EdgeInsets.only(top: 2), child: Text(item.subtitle!, style: TextStyle(fontSize: 13.5, color: p.mut))),
              ]),
            ),
            const SizedBox(width: 12),
            PickDot(selected: selected),
          ]),
        ),
      ),
    );
  }
}

/// Круглая галочка выбора.
class PickDot extends StatelessWidget {
  const PickDot({super.key, required this.selected});
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return AnimatedContainer(
      duration: Motion.normal,
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? p.brand : Colors.transparent,
        border: Border.all(color: selected ? p.brand : p.off, width: 1.6),
      ),
      child: selected ? Icon(Icons.check_rounded, size: 16, color: p.card) : null,
    );
  }
}
