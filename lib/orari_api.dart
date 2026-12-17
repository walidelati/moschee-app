import 'dart:convert';
import 'package:http/http.dart' as http;

/// Scarica gli orari delle preghiere di oggi per le coordinate date.
Future<Map<String, String>> scaricaOrari(double lat, double lon) async {
  // 1. Costruisco l'indirizzo della richiesta
  final url = Uri.parse(
    'https://api.aladhan.com/v1/timings?latitude=$lat&longitude=$lon&method=3',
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

  // 5. Restituisco solo gli orari che ci interessano
  return {
    'Fajr': timings['Fajr'],
    'Alba': timings['Sunrise'],
    'Dhuhr': timings['Dhuhr'],
    'Asr': timings['Asr'],
    'Maghrib': timings['Maghrib'],
    'Isha': timings['Isha'],
  };
}