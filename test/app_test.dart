import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:year_review/data.dart';
import 'package:year_review/screens/shell.dart';
import 'package:year_review/ui/tokens.dart';

Future<Store> fresh() async {
  SharedPreferences.setMockInitialValues({});
  return Store.load();
}

Widget app(Store s, {Brightness b = Brightness.light}) => MaterialApp(theme: studioTheme(b), home: Shell(store: s));

void main() {
  test('вопросы: 27, цели из ответов, звёзды до 5', () async {
    final s = await fresh();
    expect(s.questions.length, 27);
    s.setAnswer('q22', 'Пить воду\nГулять');
    expect(s.goals.length, 2);
    for (var i = 1; i <= 6; i++) {
      s.setAnswer('q$i', 'ответ');
    }
    for (var i = 1; i <= 5; i++) {
      expect(s.toggleStar('q$i'), true);
    }
    expect(s.toggleStar('q6'), false);
    s.setPin('1234');
    expect(s.checkPin('1234'), true);
    expect(s.checkPin('0000'), false);
    s.wipeYear();
    expect(s.has('q1'), false);
  });

  for (final w in [320.0, 390.0]) {
    testWidgets('все вкладки без переполнения, ширина ${w.toInt()}', (t) async {
      final s = await fresh();
      s.setAnswer('q1', 'Очень длинный ответ ' * 20);
      s.setRating(0, 8);
      t.view.physicalSize = Size(w, 800);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(app(s));
      for (var i = 0; i < 4; i++) {
        tab.value = i;
        await t.pump(const Duration(milliseconds: 300));
        expect(t.takeException(), isNull, reason: 'вкладка $i');
      }
      tab.value = 0;
    });
  }
}
