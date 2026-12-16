import 'package:flutter/material.dart';
import '../data.dart';
import '../ui/bottom_nav.dart';
import '../ui/tokens.dart';
import 'goals.dart';
import 'home.dart';
import 'settings.dart';
import 'summary.dart';

/// Текущая вкладка: нужна, чтобы экран вопроса мог вернуть на нужное место.
final tab = ValueNotifier<int>(0);

class Shell extends StatelessWidget {
  const Shell({super.key, required this.store});
  final Store store;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        bottom: false,
        child: ValueListenableBuilder<int>(
          valueListenable: tab,
          builder: (c, i, _) => Stack(children: [
            Positioned.fill(
              child: ListenableBuilder(
                listenable: store,
                builder: (c, _) => switch (i) {
                  0 => HomeTab(store: store),
                  1 => SummaryTab(store: store),
                  2 => GoalsTab(store: store),
                  _ => SettingsTab(store: store),
                },
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 12 + MediaQuery.of(c).padding.bottom,
              child: Center(
                child: BottomDock(
                  index: i,
                  onTap: (n) => tab.value = n,
                  icons: const [Icons.chat_bubble_outline_rounded, Icons.bar_chart_rounded, Icons.track_changes_rounded, Icons.tune_rounded],
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
