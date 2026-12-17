import 'package:geolocator/geolocator.dart';

/// Errore "nostro", con un messaggio da mostrare all'utente.
class PosizioneException implements Exception {
  final String messaggio;
  PosizioneException(this.messaggio);
}

/// Restituisce la posizione attuale, chiedendo il permesso se serve.
Future<Position> ottieniPosizione() async {
  // 1. La localizzazione è attiva sul dispositivo?
  final attiva = await Geolocator.isLocationServiceEnabled();
  if (!attiva) {
    throw PosizioneException('Attiva la localizzazione per vedere gli orari.');
  }

  // 2. Abbiamo il permesso? Se no, lo chiediamo
  var permesso = await Geolocator.checkPermission();
  if (permesso == LocationPermission.denied) {
    permesso = await Geolocator.requestPermission();
  }

  // 3. Se l'utente ha detto di no, ci fermiamo
  if (permesso == LocationPermission.denied ||
      permesso == LocationPermission.deniedForever) {
    throw PosizioneException(
      'Senza il permesso alla posizione non posso calcolare gli orari.',
    );
  }

  // 4. Tutto ok: leggiamo la posizione
  return await Geolocator.getCurrentPosition();
}