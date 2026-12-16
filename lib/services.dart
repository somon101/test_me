// Системное: напоминания, голос, PDF, картинка, «Поделиться».
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'data.dart';

/// Напоминания: «Вопрос дня» на ближайшие 7 дней и «Проверить цели» в июне.
class Notifier {
  static final _p = FlutterLocalNotificationsPlugin();
  static bool _ready = false;
  static const _dailyBase = 100; // 100..106
  static const _goalsId = 2;

  static Future<void> init() async {
    if (_ready || kIsWeb) return;
    try {
      tzdata.initializeTimeZones();
      final name = (await FlutterTimezone.getLocalTimezone()).identifier;
      tz.setLocalLocation(tz.getLocation(name));
      await _p.initialize(settings: const InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher')));
      _ready = true;
    } catch (e) {
      debugPrint('Напоминания не запустились: $e');
    }
  }

  /// Просит разрешение на уведомления (Android 13+). Возвращает, разрешены ли они.
  static Future<bool> askPermission() async {
    await init();
    if (!_ready) return false;
    final a = _p.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    return await a?.requestNotificationsPermission() ?? true;
  }

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails('daily', 'Вопрос дня',
        channelDescription: 'Напоминание ответить на вопрос дня', importance: Importance.defaultImportance, priority: Priority.defaultPriority),
  );
  static const _goalDetails = NotificationDetails(
    android: AndroidNotificationDetails('goals', 'Проверка целей',
        channelDescription: 'Напоминание проверить цели в июне', importance: Importance.defaultImportance, priority: Priority.defaultPriority),
  );

  /// Пересоздаёт все напоминания по текущим данным. Вызывается при запуске и после каждого ответа.
  static Future<void> sync(Store s) async {
    await init();
    if (!_ready) return;
    try {
      for (var i = 0; i < 7; i++) {
        await _p.cancel(id: _dailyBase + i);
      }
      await _p.cancel(id: _goalsId);
      final now = tz.TZDateTime.now(tz.local);
      if (s.daily && s.isCurrentYear) {
        final hm = s.time.split(':');
        final h = int.tryParse(hm[0]) ?? 9, m = int.tryParse(hm.length > 1 ? hm[1] : '0') ?? 0;
        var day = tz.TZDateTime(tz.local, now.year, now.month, now.day, h, m);
        if (!day.isAfter(now) || s.answeredToday) day = day.add(const Duration(days: 1));
        final left = s.ordered.where((q) => !s.has(q.id)).take(7).toList();
        for (var i = 0; i < left.length; i++) {
          final when = tz.TZDateTime(tz.local, day.year, day.month, day.day + i, h, m);
          await _p.zonedSchedule(
            id: _dailyBase + i,
            scheduledDate: when,
            notificationDetails: _details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            title: 'Вопрос дня',
            body: s.text(left[i]),
          );
        }
      }
      if (s.remind && s.goals.isNotEmpty) {
        final when = tz.TZDateTime(tz.local, s.year + 1, 6, 16, 10);
        if (when.isAfter(now)) {
          await _p.zonedSchedule(
            id: _goalsId,
            scheduledDate: when,
            notificationDetails: _goalDetails,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            title: 'Проверьте цели на ${s.year + 1} год',
            body: 'Прошло полгода. Отметьте, что уже получилось.',
          );
        }
      }
    } catch (e) {
      debugPrint('Не удалось поставить напоминания: $e');
    }
  }
}

/// Ответ голосом: распознаёт речь и отдаёт текст по мере произнесения.
class Voice {
  final _stt = SpeechToText();
  bool _ok = false;
  bool listening = false;

  /// null = готово, иначе текст ошибки для сообщения владельцу.
  Future<String?> start({required void Function(String text) onText, required VoidCallback onStop}) async {
    try {
      if (!_ok) {
        _ok = await _stt.initialize(
          onStatus: (st) {
            if (st == 'done' || st == 'notListening') {
              listening = false;
              onStop();
            }
          },
          onError: (_) {
            listening = false;
            onStop();
          },
        );
      }
      if (!_ok) return 'Голосовой ввод недоступен: разрешите микрофон и включите распознавание речи в настройках телефона';
      listening = true;
      await _stt.listen(
        onResult: (r) => onText(r.recognizedWords),
        localeId: 'ru_RU',
        listenOptions: SpeechListenOptions(partialResults: true, listenMode: ListenMode.dictation, pauseFor: const Duration(seconds: 4)),
      );
      return null;
    } catch (e) {
      listening = false;
      return 'Голосовой ввод не запустился';
    }
  }

  Future<void> stop() async {
    listening = false;
    try {
      await _stt.stop();
    } catch (_) {}
  }
}

class Exporter {
  static Future<File> _file(String name, List<int> bytes) async {
    final dir = await getTemporaryDirectory();
    final f = File('${dir.path}/$name');
    await f.writeAsBytes(bytes, flush: true);
    return f;
  }

  static Future<void> shareText(Store s) =>
      SharePlus.instance.share(ShareParams(text: s.exportText(), subject: 'Итоги ${s.year}'));

  /// PDF со всеми вопросами и ответами года. Кириллица: шрифт Inter из ресурсов приложения.
  static Future<void> sharePdf(Store s) async {
    final reg = pw.Font.ttf(await rootBundle.load('fonts/Inter-400.ttf'));
    final bold = pw.Font.ttf(await rootBundle.load('fonts/Inter-700.ttf'));
    final doc = pw.Document(theme: pw.ThemeData.withFont(base: reg, bold: bold));
    final grey = PdfColor.fromInt(0xFF6B7280);
    doc.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(40),
      build: (_) => [
        pw.Text('Итоги ${s.year}', style: pw.TextStyle(font: bold, fontSize: 28)),
        for (var t = 0; t < topics.length; t++)
          if (s.inTopic(t).isNotEmpty) ...[
            pw.SizedBox(height: 20),
            pw.Text('${topics[t].name}${s.rating(t) > 0 ? ' · ${s.rating(t)}/10' : ''}', style: pw.TextStyle(font: bold, fontSize: 16)),
            for (final q in s.inTopic(t)) ...[
              pw.SizedBox(height: 8),
              pw.Text(s.text(q), style: pw.TextStyle(fontSize: 10.5, color: grey)),
              pw.Text(s.has(q.id) ? s.answer(q.id) : 'нет ответа', style: const pw.TextStyle(fontSize: 12.5, lineSpacing: 2)),
            ],
          ],
      ],
    ));
    final f = await _file('Итоги-${s.year}.pdf', await doc.save());
    await SharePlus.instance.share(ShareParams(files: [XFile(f.path, mimeType: 'application/pdf')], subject: 'Итоги ${s.year}'));
  }

  /// Открытка: картинка из виджета, помеченного ключом.
  static Future<void> shareCard(GlobalKey key, int year) async {
    final ro = key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (ro == null) return;
    final img = await ro.toImage(pixelRatio: 3);
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    if (data == null) return;
    final Uint8List bytes = data.buffer.asUint8List();
    final f = await _file('Мой-год-$year.png', bytes);
    await SharePlus.instance.share(ShareParams(files: [XFile(f.path, mimeType: 'image/png')]));
  }
}
