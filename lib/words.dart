// The words of the app. English is written in the code; other languages are tables with the same sentences.
import 'dart:convert';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

/// A language is offered as soon as its table lies in assets/lang. Arabic, Urdu and Persian run from right to left by themselves.
const languages = {'en': 'English', 'ar': 'العربية', 'es': 'Español', 'fr': 'Français'};

Map<String, String> _now = const {};
String lang = 'en';

Future<void> useLanguage(String want) async {
  final l = want == 'auto' ? PlatformDispatcher.instance.locale.languageCode : want;
  lang = languages.containsKey(l) ? l : 'en';
  await initializeDateFormatting(lang);
  _now = lang == 'en' ? const {} : {for (final e in (jsonDecode(await rootBundle.loadString('assets/lang/$lang.json')) as Map).entries) '${e.key}': '${e.value}'};
}

/// {0}, {1} stand for what is filled in.
String tr(String s, [List<Object?> a = const []]) {
  final t = _now[s] ?? s;
  return a.isEmpty ? t : t.replaceAllMapped(RegExp(r'\{(\d)\}'), (m) => '${a[int.parse(m[1]!)]}');
}

String longDay(DateTime d) => DateFormat('EEEE d MMMM', lang).format(d);
String shortDay(DateTime d) => DateFormat('EEE d MMM', lang).format(d);
String monthName(DateTime d) => DateFormat('MMMM yyyy', lang).format(d);
String monthDay(DateTime d) => DateFormat('d MMMM', lang).format(d);
String weekday(int n) => DateFormat('EEE', lang).format(DateTime(2024, 1, n));
String weekdayLong(DateTime d) => DateFormat('EEEE', lang).format(d);

/// Today, tomorrow, or the day by name.
String nearDay(DateTime d, DateTime now) {
  final n = DateTime.utc(d.year, d.month, d.day).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
  return switch (n) { 0 => tr('Today'), 1 => tr('Tomorrow'), -1 => tr('Yesterday'), > 1 && < 7 => weekdayLong(d), _ => shortDay(d) };
}
