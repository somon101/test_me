// Данные «Итогов года»: темы, вопросы, ответы за годы, настройки. Всё хранится на телефоне.
import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Topic {
  const Topic(this.name, this.short);
  final String name; // полное название темы
  final String short; // подпись на колесе года
}

const topics = [
  Topic('О себе и своих изменениях', 'Я'),
  Topic('О событиях и достижениях', 'События'),
  Topic('Об эмоциях и внутреннем состоянии', 'Эмоции'),
  Topic('Об отношениях', 'Отношения'),
  Topic('О будущем и желаниях', 'Будущее'),
  Topic('Письмо себе', 'Письмо'),
];
const ratedTopics = 5; // темы с оценкой: первые пять
const letterTopic = 5;

class Q {
  const Q(this.id, this.t, this.x);
  final String id;
  final int t; // номер темы
  final String x; // текст; обращение в фигурных скобках: {вошла/вошёл}
  Map<String, dynamic> toJson() => {'id': id, 't': t, 'x': x};
  factory Q.fromJson(Map<String, dynamic> j) => Q(j['id'] as String, j['t'] as int, j['x'] as String);
}

const defaultQuestions = <Q>[
  Q('q1', 0, '{Какой/Каким} я {вошла/вошёл} в этот год и {какой/каким} выхожу из него?'),
  Q('q2', 0, 'Что нового я {узнала/узнал} о себе?'),
  Q('q3', 0, 'В чём я {стала/стал} увереннее?'),
  Q('q4', 0, 'Какие свои качества я {научилась/научился} ценить?'),
  Q('q5', 0, 'В каких ситуациях я {смогла/смог} отстоять свои границы?'),
  Q('q6', 1, 'Какое событие этого года стало для меня самым значимым?'),
  Q('q7', 1, 'Каким своим достижением я особенно горжусь?'),
  Q('q8', 1, 'Что получилось лучше, чем я {ожидала/ожидал}?'),
  Q('q9', 1, 'Какой момент я {хотела/хотел} бы пережить ещё раз?'),
  Q('q10', 1, 'Что я {сделала/сделал} впервые?'),
  Q('q11', 2, 'Какие эмоции я {испытывала/испытывал} чаще всего?'),
  Q('q12', 2, 'Что приносило мне радость и чувство спокойствия?'),
  Q('q13', 2, 'Что забирало больше всего моей энергии?'),
  Q('q14', 2, 'В какие моменты я {чувствовала/чувствовал} себя по-настоящему {счастливой/счастливым}?'),
  Q('q15', 2, 'Как я {справлялась/справлялся} с трудностями?'),
  Q('q16', 3, 'Кто был моей главной поддержкой в этом году?'),
  Q('q17', 3, 'Какие отношения стали для меня особенно ценными?'),
  Q('q18', 3, '{Научилась/Научился} ли я говорить «нет», когда мне этого хотелось?'),
  Q('q19', 3, 'С кем мне хочется проводить больше времени?'),
  Q('q20', 3, 'Какие отношения или ситуации я {готова/готов} отпустить?'),
  Q('q21', 4, 'Что я больше не хочу повторять в следующем году?'),
  Q('q22', 4, 'Какие привычки я хочу сохранить или сформировать?'),
  Q('q23', 4, 'Чему я хочу уделять больше внимания?'),
  Q('q24', 4, 'Что я давно откладываю, но действительно хочу попробовать?'),
  Q('q25', 4, 'Каким я хочу видеть своё внутреннее состояние в следующем году?'),
  Q('q26', 4, 'Какое обещание я хочу дать {самой/самому} себе?'),
  Q('q27', 5, 'Если бы я {могла/мог} обратиться к себе в начале этого года, что бы я {сказала/сказал}?'),
];

/// Ответы на эти вопросы становятся целями на следующий год (каждая строка — цель).
const goalQuestionIds = ['q22', 'q23', 'q24', 'q26'];

final _gender = RegExp(r'\{([^/}]*)/([^}]*)\}');
String genderText(String s, bool female) => s.replaceAllMapped(_gender, (m) => female ? m[1]! : m[2]!);

class YearData {
  YearData();
  final Map<String, String> a = {}; // ответы по id вопроса
  final Map<int, int> r = {}; // оценки тем 1..10
  final List<String> star = []; // любимые ответы для открытки (до 5)
  Map<String, dynamic> toJson() => {'a': a, 'r': r.map((k, v) => MapEntry('$k', v)), 'star': star};
  factory YearData.fromJson(Map<String, dynamic> j) {
    final y = YearData();
    (j['a'] as Map? ?? {}).forEach((k, v) => y.a['$k'] = '$v');
    (j['r'] as Map? ?? {}).forEach((k, v) => y.r[int.parse('$k')] = (v as num).toInt());
    y.star.addAll(((j['star'] as List?) ?? []).map((e) => '$e'));
    return y;
  }
}

class Goal {
  const Goal(this.key, this.text, this.from);
  final String key;
  final String text;
  final String from; // вопрос, из которого цель, или «Своя цель»
}

class Store extends ChangeNotifier {
  Store._(this._prefs);
  final SharedPreferences _prefs;
  static const _key = 'year_review_v1';
  static const maxStars = 5;

  static Future<Store> load() async {
    final s = Store._(await SharedPreferences.getInstance());
    s._read();
    return s;
  }

  int year = DateTime.now().year; // открытый год
  final Map<int, YearData> years = {};
  bool female = true;
  bool daily = true;
  String time = '09:00';
  String? pinHash;
  String? pinSalt;
  bool remind = true; // проверить цели в июне
  final Map<String, bool> goalsDone = {}; // «2026|q22:Пить воду» -> выполнено
  final Map<int, List<String>> goalsExtra = {};
  List<Q>? custom; // свои вопросы; null = исходные 27
  String today = ''; // день, когда отвечали на вопрос дня

  void _read() {
    final raw = _prefs.getString(_key);
    if (raw == null) {
      years[year] = YearData();
      return;
    }
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      year = j['year'] as int? ?? year;
      (j['years'] as Map? ?? {}).forEach((k, v) => years[int.parse('$k')] = YearData.fromJson(Map<String, dynamic>.from(v as Map)));
      female = j['female'] as bool? ?? true;
      daily = j['daily'] as bool? ?? true;
      time = j['time'] as String? ?? '09:00';
      pinHash = j['pinHash'] as String?;
      pinSalt = j['pinSalt'] as String?;
      remind = j['remind'] as bool? ?? true;
      (j['goalsDone'] as Map? ?? {}).forEach((k, v) => goalsDone['$k'] = v == true);
      (j['goalsExtra'] as Map? ?? {}).forEach((k, v) => goalsExtra[int.parse('$k')] = [for (final e in v as List) '$e']);
      final c = j['custom'] as List?;
      custom = c == null ? null : [for (final e in c) Q.fromJson(Map<String, dynamic>.from(e as Map))];
      today = j['today'] as String? ?? '';
    } catch (_) {
      // повреждённые данные не затираем молча: оставляем как есть и начинаем с пустого
    }
    years.putIfAbsent(year, YearData.new);
  }

  void _save() {
    _prefs.setString(
        _key,
        jsonEncode({
          'year': year,
          'years': years.map((k, v) => MapEntry('$k', v.toJson())),
          'female': female,
          'daily': daily,
          'time': time,
          'pinHash': pinHash,
          'pinSalt': pinSalt,
          'remind': remind,
          'goalsDone': goalsDone,
          'goalsExtra': goalsExtra.map((k, v) => MapEntry('$k', v)),
          'custom': custom?.map((q) => q.toJson()).toList(),
          'today': today,
        }));
    notifyListeners();
  }

  YearData get cur => years.putIfAbsent(year, YearData.new);
  bool get isCurrentYear => year == DateTime.now().year;

  // ---------- вопросы ----------
  List<Q> get questions => custom ?? defaultQuestions;
  List<Q> get ordered => [for (var t = 0; t < topics.length; t++) ...questions.where((q) => q.t == t)];
  List<Q> inTopic(int t) => questions.where((q) => q.t == t).toList();
  List<Q> get main => ordered.where((q) => q.t < letterTopic).toList();
  String text(Q q) => genderText(q.x, female);

  bool has(String id) => (cur.a[id] ?? '').trim().isNotEmpty;
  String answer(String id) => (cur.a[id] ?? '').trim();
  Q? get nextQuestion {
    for (final q in ordered) {
      if (!has(q.id)) return q;
    }
    return null;
  }

  String? yearAnswer(int y, String id) {
    final a = (years[y]?.a[id] ?? '').trim();
    return a.isEmpty ? null : a;
  }

  void setAnswer(String id, String v) {
    if (v.trim().isEmpty) {
      cur.a.remove(id);
      cur.star.remove(id);
    } else {
      cur.a[id] = v;
    }
    _save();
  }

  /// Ответили на вопрос сегодня: следующий вопрос дня будет завтра.
  void markToday() {
    final d = DateTime.now();
    today = '${d.year}-${d.month}-${d.day}';
    _save();
  }

  bool get answeredToday {
    final d = DateTime.now();
    return today == '${d.year}-${d.month}-${d.day}';
  }

  int rating(int topic) => cur.r[topic] ?? 0;
  void setRating(int topic, int v) {
    cur.r[topic] = v;
    _save();
  }

  bool starred(String id) => cur.star.contains(id);
  bool toggleStar(String id) {
    if (cur.star.remove(id)) {
      _save();
      return true;
    }
    if (cur.star.length >= maxStars) return false;
    cur.star.add(id);
    _save();
    return true;
  }

  // ---------- годы ----------
  List<int> get yearList => years.keys.toList()..sort((a, b) => b.compareTo(a));
  void selectYear(int y) {
    year = y;
    years.putIfAbsent(y, YearData.new);
    _save();
  }

  int startNextYear() {
    final n = yearList.first + 1;
    years[n] = YearData();
    year = n;
    _save();
    return n;
  }

  bool get canStartNextYear => !years.containsKey(yearList.first + 1);

  void wipeYear() {
    years[year] = YearData();
    goalsDone.removeWhere((k, _) => k.startsWith('$year|'));
    goalsExtra.remove(year);
    if (isCurrentYear) today = '';
    _save();
  }

  // ---------- цели ----------
  List<Goal> get goals {
    final out = <Goal>[];
    for (final id in goalQuestionIds) {
      final q = questions.where((e) => e.id == id).firstOrNull;
      if (q == null) continue;
      for (final line in answer(id).split(RegExp(r'\n+'))) {
        final t = line.trim();
        if (t.isNotEmpty) out.add(Goal('$year|$id:$t', t, text(q)));
      }
    }
    for (final t in goalsExtra[year] ?? const <String>[]) {
      out.add(Goal('$year|x:$t', t, 'Своя цель'));
    }
    return out;
  }

  bool goalDone(Goal g) => goalsDone[g.key] == true;
  void toggleGoal(Goal g) {
    goalsDone[g.key] = !goalDone(g);
    _save();
  }

  void addGoal(String t) {
    (goalsExtra[year] ??= []).add(t);
    _save();
  }

  // ---------- настройки ----------
  void setFemale(bool v) {
    female = v;
    _save();
  }

  void setDaily(bool v) {
    daily = v;
    _save();
  }

  void setTime(String v) {
    time = v;
    _save();
  }

  void setRemind(bool v) {
    remind = v;
    _save();
  }

  // ---------- свои вопросы ----------
  List<Q> _own() => custom ??= List<Q>.of(defaultQuestions);
  void editQuestion(String? id, int topic, String textNew) {
    final l = _own();
    if (id == null) {
      l.add(Q('c${DateTime.now().microsecondsSinceEpoch}', topic, textNew));
    } else {
      final i = l.indexWhere((q) => q.id == id);
      if (i >= 0) {
        // текст не меняли: оставляем форму с обращением как была
        final same = textNew == genderText(l[i].x, female);
        l[i] = Q(id, topic, same ? l[i].x : textNew);
      }
    }
    _save();
  }

  void deleteQuestion(String id) {
    _own().removeWhere((q) => q.id == id);
    _save();
  }

  void moveQuestion(String id, int dir) {
    final l = _own();
    final i = l.indexWhere((q) => q.id == id);
    if (i < 0) return;
    final same = [for (var k = 0; k < l.length; k++) if (l[k].t == l[i].t) k];
    final p = same.indexOf(i) + dir;
    if (p < 0 || p >= same.length) return;
    final j = same[p];
    final t = l[i];
    l[i] = l[j];
    l[j] = t;
    _save();
  }

  void resetQuestions() {
    custom = null;
    _save();
  }

  // ---------- код ----------
  bool get hasPin => pinHash != null;
  String _hash(String pin, String salt) => sha256.convert(utf8.encode('$salt:$pin')).toString();
  void setPin(String pin) {
    final r = Random.secure();
    pinSalt = base64Url.encode([for (var i = 0; i < 12; i++) r.nextInt(256)]);
    pinHash = _hash(pin, pinSalt!);
    _save();
  }

  bool checkPin(String pin) => pinHash != null && _hash(pin, pinSalt ?? '') == pinHash;
  void clearPin() {
    pinHash = null;
    pinSalt = null;
    _save();
  }

  // ---------- текст для «Поделиться» ----------
  String exportText() {
    final b = StringBuffer('Итоги $year\n');
    for (var t = 0; t < topics.length; t++) {
      final qs = inTopic(t);
      if (qs.isEmpty) continue;
      final r = cur.r[t];
      b.write('\n${topics[t].name}${r != null && r > 0 ? ' · $r/10' : ''}\n');
      for (final q in qs) {
        b.write('— ${text(q)}\n${has(q.id) ? answer(q.id) : 'нет ответа'}\n');
      }
    }
    return b.toString().trimRight();
  }
}
