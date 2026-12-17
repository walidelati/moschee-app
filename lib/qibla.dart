import 'dart:math';

/// Coordinate della Kaaba, alla Mecca.
const kaabaLat = 21.4225;
const kaabaLon = 39.8262;

double _radianti(double gradi) => gradi * pi / 180;

/// Direzione della Qibla in gradi da Nord, in senso orario (0–360).
double direzioneQibla(double lat, double lon) {
  final phi1 = _radianti(lat);
  final phi2 = _radianti(kaabaLat);
  final deltaLon = _radianti(kaabaLon - lon);

  final y = sin(deltaLon) * cos(phi2);
  final x = cos(phi1) * sin(phi2) - sin(phi1) * cos(phi2) * cos(deltaLon);

  final gradi = atan2(y, x) * 180 / pi;
  return (gradi + 360) % 360; // da -180..180 a 0..360
}

const _punti = [
  'Nord', 'Nord-Est', 'Est', 'Sud-Est', 'Sud', 'Sud-Ovest', 'Ovest', 'Nord-Ovest',
];

/// Il punto cardinale più vicino: 124° -> "Sud-Est".
String puntoCardinale(double gradi) => _punti[((gradi + 22.5) ~/ 45) % 8];