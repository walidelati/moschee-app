import 'dart:convert';
import 'package:http/http.dart' as http;

/// Gli orari di un giorno, con la sua data nel calendario islamico.
class OrariGiorno {
  final Map<String, String> orari;
  final String dataHijri; // es. "28 Jumada al-Akhirah 1448"

  OrariGiorno({required this.orari, required this.dataHijri});
}

/// Scarica gli orari delle preghiere del [giorno] per le coordinate date.
Future<OrariGiorno> scaricaOrari(
  double lat,
  double lon, {
  required DateTime giorno,
}) async {
  // 1. Costruisco l'indirizzo della richiesta, con la data GG-MM-AAAA
  final gg = giorno.day.toString().padLeft(2, '0');
  final mm = giorno.month.toString().padLeft(2, '0');
  final url = Uri.parse(
    'https://api.aladhan.com/v1/timings/$gg-$mm-${giorno.year}'
    '?latitude=$lat&longitude=$lon&method=3',
  );

  // 2. Faccio la richiesta e aspetto la risposta
  final risposta = await http.get(url);

  // 3. Controllo che sia andata bene (200 = OK)
  if (risposta.statusCode != 200) {
    throw Exception('Il server ha risposto con errore ${risposta.statusCode}');
  }

  // 4. Trasformo il testo JSON in una mappa Dart
  final json = jsonDecode(risposta.body);
  final timings = json['data']['timings'];

  // 5. La data islamica, che sta in data -> date -> hijri
  final hijri = json['data']['date']['hijri'];
  final dataHijri = '${hijri['day']} ${hijri['month']['en']} ${hijri['year']}';

  // 6. Restituisco gli orari che ci interessano e la data islamica
  return OrariGiorno(
    orari: {
      'Fajr': timings['Fajr'],
      'Alba': timings['Sunrise'],
      'Dhuhr': timings['Dhuhr'],
      'Asr': timings['Asr'],
      'Maghrib': timings['Maghrib'],
      'Isha': timings['Isha'],
    },
    dataHijri: dataHijri,
  );
}