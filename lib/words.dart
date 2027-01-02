// The words of the app. English is written in the code; other languages are tables with the same sentences.
import 'dart:convert';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

/// A language is offered as soon as its table lies in assets/lang. Arabic, Urdu and Persian run from right to left by themselves.
const languages = {'en': 'English', 'ar': 'العربية', 'es': 'Español', 'fr': 'Français'};

/// What English says in Canada. The words in the code are only the numbers of things and never change, so every list stays as it is.
const canadian = <String, String>{
  'Courgettes': 'Zucchini',
  'Aubergines': 'Eggplant',
  'Crisps': 'Chips',
  'Chips': 'Fries',
  'Biscuits': 'Cookies',
  'Minced beef': 'Ground beef',
  'Minced chicken': 'Ground chicken',
  'Minced lamb': 'Ground lamb',
  'Tinned tomatoes': 'Canned tomatoes',
  'Tinned salmon': 'Canned salmon',
  'Tinned chickpeas': 'Canned chickpeas',
  'Nappies': 'Diapers',
  'Nappy cream': 'Diaper cream',
  'Plasters': 'Adhesive bandages',
  'Washing-up liquid': 'Dish soap',
  'Washing powder': 'Laundry detergent',
  'Laundry liquid': 'Liquid laundry detergent',
  'Bin bags': 'Garbage bags',
  'Trousers': 'Pants',
  'Trainers': 'Running shoes',
  'Jumper': 'Sweater',
  'Torch': 'Flashlight',
  'Petrol station': 'Gas station',
  'Spanner': 'Wrench',
  'Cling film': 'Plastic wrap',
  'Baking paper': 'Parchment paper',
  'Cornflour': 'Cornstarch',
  'Rocket': 'Arugula',
  'Beetroot': 'Beets',
  'Sweetcorn': 'Corn',
  'Wholemeal bread': 'Whole wheat bread',
  'Ice lollies': 'Ice pops',
  'Frozen prawns': 'Frozen shrimps',
  'Secateurs': 'Pruning shears',
  'Extension lead': 'Extension cord',
  'Hand wash': 'Hand soap',
  'Wall plugs': 'Wall anchors',
  'Sticky tape': 'Tape',
  'Hummus': 'Hommos',
  'Baba ganoush': 'Baba ghanoush',
  'Pita': 'Lebanese bread',
  'Flat bread': 'Markouk',
  'Coppa': 'Capocollo',
  'Serrano ham': 'Jamón serrano',
  'Tomato passata': 'Tomato sauce (passata)',
  'Emmenthal': 'Emmenthal (Swiss cheese)',
  'Red caviar': 'Red caviar (salmon roe)',
  'Seeds': 'Garden seeds',
  'Aubergine jam': 'Eggplant jam',
  'Roti': 'Roti (chapati)',
  'Egyptian bread': 'Egyptian bread (aish baladi)',
  'Football': 'Soccer',
  'Cinema': 'Movie theatre',
  'Nursery': 'Daycare',
  'Parents’ evening': 'Parent-teacher night',
  'Town hall': 'City hall',
  'School shop': 'School and office shop',
  'Maths': 'Math',
  'For example: Maths, page 42': 'For example: Math, page 42',
  'Take out the rubbish': 'Take out the garbage',
  'Aeroplane': 'Airplane',
  'In the trolley: {0}': 'In the cart: {0}',
  'Telephone': 'Phone number',
};

Map<String, String> _now = canadian;
String lang = 'en';

Future<void> useLanguage(String want) async {
  final l = want == 'auto' ? PlatformDispatcher.instance.locale.languageCode : want;
  lang = languages.containsKey(l) ? l : 'en';
  await initializeDateFormatting(lang);
  _now = lang == 'en' ? canadian : {for (final e in (jsonDecode(await rootBundle.loadString('assets/lang/$lang.json')) as Map).entries) '${e.key}': '${e.value}'};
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
