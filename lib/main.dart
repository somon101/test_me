import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'data.dart';
import 'screens/lock.dart';
import 'screens/shell.dart';
import 'services.dart';
import 'ui/tokens.dart';

late Store store;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  store = await Store.load();
  runApp(const YearReviewApp());
  Notifier.sync(store);
}

class YearReviewApp extends StatefulWidget {
  const YearReviewApp({super.key});
  @override
  State<YearReviewApp> createState() => _YearReviewAppState();
}

class _YearReviewAppState extends State<YearReviewApp> with WidgetsBindingObserver {
  bool locked = store.hasPin;
  DateTime? _away;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    store.addListener(_sync);
  }

  void _sync() => setState(() {});

  @override
  void dispose() {
    store.removeListener(_sync);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.paused) {
      _away = DateTime.now();
    } else if (s == AppLifecycleState.resumed) {
      final a = _away;
      _away = null;
      if (a != null && store.hasPin && DateTime.now().difference(a).inSeconds > 30) setState(() => locked = true);
      Notifier.sync(store);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Итоги года',
      debugShowCheckedModeBanner: false,
      theme: studioTheme(Brightness.light),
      darkTheme: studioTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      home: (locked && store.hasPin) ? LockScreen(store: store, onOpen: () => setState(() => locked = false)) : Shell(store: store),
    );
  }
}
