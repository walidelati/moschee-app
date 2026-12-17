/// Trasforma un orario "16:39" nella data-ora del [giorno] indicato.
DateTime orarioDel(DateTime giorno, String hhmm) {
  final parti = hhmm.split(':'); // "16:39" -> ["16", "39"]
  return DateTime(
    giorno.year,
    giorno.month,
    giorno.day,
    int.parse(parti[0]),
    int.parse(parti[1].substring(0, 2)),
  );
}

/// Nome della prossima preghiera tra gli orari del [giorno],
/// oppure null se sono già passate tutte.
String? prossimaPreghiera(Map<String, String> orari, DateTime giorno) {
  final adesso = DateTime.now();
  for (final voce in orari.entries) {
    if (voce.key == 'Alba') continue; // l'alba non è una preghiera
    if (orarioDel(giorno, voce.value).isAfter(adesso)) {
      return voce.key;
    }
  }
  return null;
}

/// Trasforma una durata in testo: "2 h 05 min 09 s".
String formattaDurata(Duration d) {
  final ore = d.inHours;
  final minuti = (d.inMinutes % 60).toString().padLeft(2, '0');
  final secondi = (d.inSeconds % 60).toString().padLeft(2, '0');
  if (ore > 0) return '$ore h $minuti min $secondi s';
  return '$minuti min $secondi s';
}

const _giorni = [
  'lunedì', 'martedì', 'mercoledì', 'giovedì', 'venerdì', 'sabato', 'domenica',
];
const _mesi = [
  'gennaio', 'febbraio', 'marzo', 'aprile', 'maggio', 'giugno',
  'luglio', 'agosto', 'settembre', 'ottobre', 'novembre', 'dicembre',
];

/// "venerdì 18 dicembre 2026"
String dataItaliana(DateTime d) =>
    '${_giorni[d.weekday - 1]} ${d.day} ${_mesi[d.month - 1]} ${d.year}';