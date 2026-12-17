import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

/// Server Overpass da provare, in ordine.
const _serverOverpass = [
  'https://overpass.private.coffee/api/interpreter',
  'https://overpass-api.de/api/interpreter',
];

/// Una moschea trovata su OpenStreetMap.
class Moschea {
  final String? nome; // su OpenStreetMap a volte il nome manca
  final double lat;
  final double lon;
  final double distanzaKm;

  Moschea({
    required this.nome,
    required this.lat,
    required this.lon,
    required this.distanzaKm,
  });
}

/// Cerca le moschee entro [raggioKm] km, ordinate dalla più vicina.
Future<List<Moschea>> cercaMoschee(
  double lat,
  double lon, {
  int raggioKm = 100,
}) async {
  final raggioMetri = raggioKm * 1000;

  // La "domanda" per OpenStreetMap, nel suo linguaggio (Overpass QL)
  final query = '''
[out:json][timeout:25];
(
  node["amenity"="place_of_worship"]["religion"="muslim"](around:$raggioMetri,$lat,$lon);
  way["amenity"="place_of_worship"]["religion"="muslim"](around:$raggioMetri,$lat,$lon);
);
out center;
''';

  List? elementi;

  // Provo i server uno alla volta finché uno risponde con dati validi
  for (final server in _serverOverpass) {
    try {
      final url = Uri.parse(server).replace(queryParameters: {'data': query});
      final risposta = await http
          .get(url)
          .timeout(const Duration(seconds: 30));

      if (risposta.statusCode == 200) {
        final json = jsonDecode(risposta.body); // se non è JSON, va nel catch
        elementi = json['elements'];
        break; // dati validi: smetto di cercare
      }
    } catch (e) {
      // Questo server non ha funzionato: provo il prossimo
    }
  }

  if (elementi == null) {
    throw Exception('Nessun server ha risposto con dati validi');
  }

  final moschee = <Moschea>[];

  for (final e in elementi) {
    // Un luogo può essere un punto (lat/lon) o un edificio (center)
    final centro = e['center'];
    final num? mLat = e['lat'] ?? centro?['lat'];
    final num? mLon = e['lon'] ?? centro?['lon'];
    if (mLat == null || mLon == null) continue; // dati incompleti: salto

    final metri = Geolocator.distanceBetween(
      lat, lon, mLat.toDouble(), mLon.toDouble(),
    );

    moschee.add(Moschea(
      nome: e['tags']?['name'],
      lat: mLat.toDouble(),
      lon: mLon.toDouble(),
      distanzaKm: metri / 1000,
    ));
  }

  // Ordino dalla più vicina alla più lontana
  moschee.sort((a, b) => a.distanzaKm.compareTo(b.distanzaKm));

  return moschee;
}
