import 'package:flutter/material.dart';
import '../data.dart';
import '../services.dart';
import '../ui/button.dart';
import '../ui/list.dart';
import '../ui/pick_group.dart';
import '../ui/toast.dart';
import '../ui/toggle.dart';
import '../ui/tokens.dart';
import 'common.dart';
import 'editor.dart';
import 'lock.dart';

class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key, required this.store});
  final Store store;

  Future<void> _time(BuildContext context) async {
    final parts = store.time.split(':');
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: int.tryParse(parts[0]) ?? 9, minute: int.tryParse(parts[1]) ?? 0),
      builder: (c, w) => MediaQuery(data: MediaQuery.of(c).copyWith(alwaysUse24HourFormat: true), child: w!),
    );
    if (t == null) return;
    store.setTime('${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}');
    Notifier.sync(store);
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
    return Body(bottom: 80, children: [
      const Top('Настройки', big: true),
      gap(4),
      Group([
        Row2('Вопрос в день', subtitle: 'По одному вопросу в день',
            right: Toggle(
              value: s.daily,
              onChanged: (v) async {
                s.setDaily(v);
                if (v) await Notifier.askPermission();
                Notifier.sync(s);
              },
            )),
        if (s.daily) Row2('Время напоминания', right: Text(s.time, style: TextStyle(fontSize: FontSize.body, fontWeight: FontWeight.w700, color: p.ink)), onTap: () => _time(context)),
      ]),
      gap(16),
      PickGroup(
        header: 'Обращение',
        items: const [PickItem('Она'), PickItem('Он')],
        value: s.female ? 0 : 1,
        onChanged: (i) => s.setFemale(i == 0),
      ),
      gap(16),
      Group([
        Row2('Мои вопросы', subtitle: '${s.questions.length} вопросов${s.custom != null ? ', изменены' : ''}', right: Icon(Icons.chevron_right_rounded, color: p.mut), onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => QuestionsScreen(store: s)))),
        Row2('Код на вход', subtitle: 'Ответы видны только вам',
            right: Toggle(
              value: s.hasPin,
              onChanged: (v) => v ? _setPin(context) : _clearPin(context),
            )),
        Row2('Сохранить в PDF', right: Icon(Icons.chevron_right_rounded, color: p.mut), onTap: () => _run(context, () => Exporter.sharePdf(s))),
        Row2('Поделиться текстом', right: Icon(Icons.chevron_right_rounded, color: p.mut), onTap: () => _run(context, () => Exporter.shareText(s))),
      ]),
      gap(16),
      Group([Row2('Удалить ответы за ${s.year}', titleColor: p.bad, onTap: () => _wipe(context))]),
    ]);
  }

  void _setPin(BuildContext context) {
    openSheet(context, (c) => PinSetup(onDone: (pin) {
          store.setPin(pin);
          Navigator.of(c).pop();
          toast(context, 'Код включён');
        }));
  }

  void _clearPin(BuildContext context) {
    final p = context.pal;
    bool ok = false;
    openSheet(context, (c) {
      bool bad = false;
      return StatefulBuilder(builder: (c, set) {
        return Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Введите код, чтобы выключить', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: p.ink)),
          if (bad) Padding(padding: const EdgeInsets.only(top: 6), child: Text('Неверный код', style: TextStyle(fontSize: FontSize.small, color: p.bad))),
          const SizedBox(height: 18),
          _PinEntry(
            onCode: (v) {
              if (store.checkPin(v)) {
                ok = true;
                store.clearPin();
                Navigator.of(c).pop();
              } else {
                set(() => bad = true);
              }
            },
            error: bad,
          ),
        ]);
      });
    }).whenComplete(() {
      if (ok && context.mounted) toast(context, 'Код выключен');
    });
  }

  void _wipe(BuildContext context) {
    final p = context.pal;
    openSheet(context, (c) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          sheetTitle(c, 'Удалить ответы за ${store.year}?'),
          Text('Ответы, оценки и звёздочки за этот год пропадут. Другие годы останутся.', style: TextStyle(fontSize: FontSize.body, height: 1.4, color: p.mut)),
          gap(16),
          Btn('Удалить', kind: BtnKind.danger, wide: true, onTap: () {
            store.wipeYear();
            Notifier.sync(store);
            Navigator.of(c).pop();
            toast(context, 'Ответы удалены');
          }),
          LinkBtn('Отмена', () => Navigator.of(c).pop()),
        ]));
  }
}

class _PinEntry extends StatefulWidget {
  const _PinEntry({required this.onCode, required this.error});
  final ValueChanged<String> onCode;
  final bool error;
  @override
  State<_PinEntry> createState() => _PinEntryState();
}

class _PinEntryState extends State<_PinEntry> {
  String code = '';
  @override
  Widget build(BuildContext context) => PinPadShim(
        code: code,
        error: widget.error,
        onChange: (v) {
          setState(() => code = v);
          if (v.length == 4) {
            Future.delayed(const Duration(milliseconds: 120), () {
              if (mounted) {
                widget.onCode(v);
                setState(() => code = '');
              }
            });
          }
        },
      );
}
