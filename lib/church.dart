// The Orthodox calendar of the day: feast, saint and fast. Everything is worked out on the device.
import 'data.dart';
import 'words.dart';

/// Pascha on the civil calendar, by the Julian reckoning (Meeus). The same day for both calendars.
/// Right from March 1900 to February 2100, as long as the old calendar is 13 days behind. Checked by tests for 2024 to 2040.
DateTime pascha(int y) {
  final d = (19 * (y % 19) + 15) % 30, e = (2 * (y % 4) + 4 * (y % 7) + 6 * d + 6) % 7;
  return DateTime(y, 3, 22 + d + e + 13);
}

const _moving = {
  -70: 'Sunday of the Publican and the Pharisee', -63: 'Sunday of the Prodigal Son', -57: 'Saturday of Souls', -56: 'Sunday of the Last Judgement',
  -49: 'Forgiveness Sunday', -48: 'Clean Monday', -42: 'Sunday of Orthodoxy', -35: 'Saint Gregory Palamas', -28: 'Sunday of the Holy Cross',
  -21: 'Saint John of the Ladder', -14: 'Saint Mary of Egypt', -8: 'Lazarus Saturday', -7: 'Palm Sunday', -6: 'Holy Monday', -5: 'Holy Tuesday',
  -4: 'Holy Wednesday', -3: 'Holy Thursday', -2: 'Holy Friday', -1: 'Holy Saturday', 0: 'Holy Pascha', 1: 'Bright Monday', 7: 'Thomas Sunday',
  14: 'Sunday of the Myrrh-bearing Women', 21: 'Sunday of the Paralytic', 24: 'Mid-Pentecost', 28: 'Sunday of the Samaritan Woman',
  35: 'Sunday of the Blind Man', 39: 'Ascension of the Lord', 42: 'Sunday of the Holy Fathers', 48: 'Saturday of Souls', 49: 'Holy Pentecost',
  50: 'Monday of the Holy Spirit', 56: 'Sunday of All Saints',
};

const _great = {
  '01-01': 'Circumcision of the Lord, Saint Basil the Great', '01-06': 'Holy Theophany', '02-02': 'Meeting of the Lord',
  '03-25': 'Annunciation of the Mother of God', '06-24': 'Birth of Saint John the Baptist', '06-29': 'Saints Peter and Paul',
  '08-06': 'Transfiguration of the Lord', '08-15': 'Dormition of the Mother of God', '08-29': 'Beheading of Saint John the Baptist',
  '09-08': 'Birth of the Mother of God', '09-14': 'Elevation of the Holy Cross', '11-21': 'Entry of the Mother of God into the Temple',
  '12-25': 'Nativity of Christ',
};

const _saints = {
  '01-07': 'Synaxis of Saint John the Baptist', '01-17': 'Saint Anthony the Great', '01-18': 'Saints Athanasius and Cyril', '01-20': 'Saint Euthymius the Great',
  '01-25': 'Saint Gregory the Theologian', '01-28': 'Saint Ephraim the Syrian', '01-30': 'The Three Holy Hierarchs', '02-03': 'Saints Symeon and Anna',
  '02-10': 'Saint Haralambos', '02-17': 'Saint Theodore the Recruit', '03-09': 'The Forty Martyrs of Sebaste', '03-17': 'Saint Patrick, Enlightener of Ireland',
  '03-26': 'Synaxis of the Archangel Gabriel', '04-23': 'Saint George the Great Martyr', '04-25': 'Saint Mark the Evangelist', '04-30': 'Saint James the Apostle',
  '05-05': 'Saint Irene the Great Martyr', '05-08': 'Saint John the Theologian', '05-11': 'Saints Cyril and Methodius', '05-21': 'Saints Constantine and Helen',
  '06-11': 'Saints Bartholomew and Barnabas', '06-30': 'Synaxis of the Twelve Apostles', '07-01': 'Saints Cosmas and Damian of Rome', '07-08': 'Saint Procopius the Great Martyr',
  '07-17': 'Saint Marina the Great Martyr', '07-20': 'Prophet Elijah', '07-22': 'Saint Mary Magdalene', '07-25': 'Dormition of Saint Anna', '07-26': 'Saint Paraskevi',
  '07-27': 'Saint Panteleimon', '08-01': 'Procession of the Holy Cross', '08-30': 'Saint Alexander', '09-01': 'Beginning of the Church year, Saint Symeon the Stylite',
  '09-05': 'Saints Zechariah and Elizabeth', '09-09': 'Saints Joachim and Anna', '09-16': 'Saint Euphemia', '09-17': 'Saints Sophia, Faith, Hope and Love',
  '09-20': 'Saint Eustathius', '09-24': 'Saint Thecla', '09-26': 'Saint John the Theologian', '10-01': 'Holy Protection, Saint Romanos the Melodist',
  '10-06': 'Saint Thomas the Apostle', '10-07': 'Saints Sergius and Bacchus', '10-18': 'Saint Luke the Evangelist', '10-23': 'Saint James, Brother of the Lord',
  '10-26': 'Saint Demetrius the Great Martyr', '11-01': 'Saints Cosmas and Damian', '11-08': 'Synaxis of the Archangels', '11-09': 'Saint Nektarios of Aegina',
  '11-13': 'Saint John Chrysostom', '11-14': 'Saint Philip the Apostle', '11-16': 'Saint Matthew the Evangelist', '11-25': 'Saint Catherine the Great Martyr',
  '11-30': 'Saint Andrew the First-called', '12-04': 'Saint Barbara, Saint John of Damascus', '12-05': 'Saint Savvas the Sanctified', '12-06': 'Saint Nicholas the Wonderworker',
  '12-09': 'Conception by Saint Anna', '12-12': 'Saint Spyridon', '12-17': 'Prophet Daniel and the Three Holy Youths', '12-26': 'Synaxis of the Mother of God',
  '12-27': 'Saint Stephen the First Martyr', '12-31': 'Saint Melania',
};

enum Fast { none, free, fast, fish, dairy }

class ChurchDay {
  final String name;
  final bool great;
  final Fast fast;

  /// The family set this day by hand, as their parish keeps it.
  final bool own;
  const ChurchDay(this.name, this.great, this.fast, {this.own = false});

  String get rule => switch (fast) {
        Fast.fast => tr('Fast day'),
        Fast.fish => tr('Fast day, fish allowed'),
        Fast.dairy => tr('No meat this week'),
        Fast.free => tr('No fast this week'),
        Fast.none => '',
      };
  bool get fasting => fast == Fast.fast || fast == Fast.fish || fast == Fast.dairy;
}

ChurchDay churchDay(DateTime d, {bool old = false}) {
  final p = pascha(d.year), n = daysBetween(p, d);
  // The day as the church counts it: the old calendar is 13 days behind.
  final c = old ? plus(d, -13) : dayOf(d), md = dayKey(c).substring(5);
  bool from(String a, String b) => md.compareTo(a) >= 0 && md.compareTo(b) <= 0;

  var great = '', saint = '';
  final move = _moving[n];
  if (_great[md] case final g?) great = g;
  // When Pascha is on 23 April or later, Saint George is kept on Bright Monday and Saint Mark on Bright Tuesday.
  // When Pascha is earlier, both keep their own days, so one condition is right for both.
  final g = old ? plus(DateTime(d.year, 4, 23), 13) : DateTime(d.year, 4, 23), waits = daysBetween(p, g) < 1;
  if (waits && n == 1) saint = _saints['04-23']!;
  if (waits && n == 2) saint = _saints['04-25']!;
  if (!(waits && (md == '04-23' || md == '04-25'))) saint = saint.isEmpty ? _saints[md] ?? '' : saint;
  final bigMove = const {-7, 0, 39, 49}.contains(n);
  final parts = [if (bigMove) move!, if (great.isNotEmpty) great, if (move != null && !bigMove) move, if (great.isEmpty && !bigMove && (move == null || n < -6 || n > 0)) saint];

  final w = d.weekday, wf = w == 3 || w == 5, weekend = w >= 6;
  Fast f;
  if (n >= -48 && n < 0) {
    f = md == '03-25' && n < -6 || n == -7 ? Fast.fish : Fast.fast;
  } else if (n >= -55 && n <= -49) {
    f = Fast.dairy;
  } else if (n >= -69 && n <= -64 || n >= 0 && n <= 6 || n >= 50 && n <= 55 || from('12-25', '12-31') || from('01-01', '01-04')) {
    f = Fast.free;
  } else if (md == '01-05' || md == '08-29' || md == '09-14') {
    f = Fast.fast;
  } else if (md == '08-06') {
    f = Fast.fish;
  } else if (from('08-01', '08-14') || n >= 57 && md.compareTo('06-29') < 0 && md.compareTo('05-01') > 0) {
    f = Fast.fast;
  } else if (from('11-15', '12-24')) {
    // Many families keep fish on weekends until the middle of December.
    f = md == '11-21' || weekend && from('11-15', '12-12') ? Fast.fish : Fast.fast;
  } else if (wf && md != '01-06' && md != '08-15') {
    f = md == '06-29' || md == '06-24' || md == '02-02' || md == '09-08' || n == 24 ? Fast.fish : Fast.fast;
  } else {
    f = Fast.none;
  }
  return ChurchDay([for (final x in parts) if (x.isNotEmpty) tr(x)].join(', '), great.isNotEmpty || bigMove, f);
}

/// The next great feast, not today.
(DateTime, String)? nextFeast(DateTime d, {bool old = false}) {
  for (var i = 1; i < 120; i++) {
    final x = plus(d, i), c = churchDay(x, old: old);
    if (c.great) return (x, c.name);
  }
  return null;
}

/// Short prayers for the home. Bible verses from the King James Version.
const prayers = [
  ('In the morning', 'O Lord, grant us to greet the coming day in peace. Help us in all things to rely upon Thy holy will. Teach us to treat all that comes to us with peace of soul. Bless our going out and our coming in. Amen.'),
  ('Our Father', 'Our Father which art in heaven, Hallowed be thy name. Thy kingdom come. Thy will be done in earth, as it is in heaven. Give us this day our daily bread. And forgive us our debts, as we forgive our debtors. And lead us not into temptation, but deliver us from evil: For thine is the kingdom, and the power, and the glory, for ever. Amen.\n(Matthew 6:9-13)'),
  ('Before a meal', 'The eyes of all wait upon thee; and thou givest them their meat in due season. Thou openest thine hand, and satisfiest the desire of every living thing.\n(Psalm 145:15-16)\n\nO Christ our God, bless the food and drink of Thy servants, for Thou art holy, always, now and ever, and unto ages of ages. Amen.'),
  ('After a meal', 'We thank Thee, O Christ our God, that Thou hast satisfied us with Thine earthly gifts. Deprive us not of Thy heavenly kingdom. Amen.'),
  ('Before school or work', 'O Lord Jesus Christ our God, bless our work and our learning. Give us a clear mind, willing hands and a kind heart. Amen.'),
  ('For the children', 'O Lord our God, keep our children in Thy care. Guard them from all evil, make them strong in faith, and let them grow in wisdom and love. Amen.'),
  ('The Jesus Prayer', 'Lord Jesus Christ, Son of God, have mercy on me, a sinner.'),
  ('Before sleep', 'I will both lay me down in peace, and sleep: for thou, LORD, only makest me dwell in safety.\n(Psalm 4:8)\n\nInto Thy hands, O Lord, we commend our souls and bodies. Bless us, have mercy on us, and grant us life eternal. Amen.'),
];
