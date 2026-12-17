import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'package:web/web.dart' as web;

/// Legge la bussola del telefono dal browser.
/// [direzione] manda i gradi verso cui punta il telefono
/// (0 = Nord, in senso orario).
class Bussola {
  final _controller = StreamController<double>.broadcast();
  late final JSFunction _ascoltatore = _suEvento.toJS;

  Stream<double> get direzione => _controller.stream;

  /// Su iPhone (Safari) il sito deve chiedere il permesso all'utente.
  bool get serveConsenso {
    final classe = globalContext['DeviceOrientationEvent'];
    if (classe.isUndefinedOrNull) return false;
    return (classe as JSObject).has('requestPermission');
  }

  /// Chiede il permesso (solo iPhone). Va chiamata dopo un tocco dell'utente.
  Future<bool> chiediConsenso() async {
    final classe = globalContext['DeviceOrientationEvent'] as JSObject;
    final promessa =
        classe.callMethod<JSPromise<JSString>>('requestPermission'.toJS);
    final esito = await promessa.toDart;
    return esito.toDart == 'granted';
  }

  /// Inizia ad ascoltare i sensori.
  void avvia() {
    // Android (Chrome): direzione assoluta rispetto al Nord
    web.window.addEventListener('deviceorientationabsolute', _ascoltatore);
    // iPhone (Safari): direzione della bussola in webkitCompassHeading
    web.window.addEventListener('deviceorientation', _ascoltatore);
  }

  /// Smette di ascoltare (da chiamare quando la pagina si chiude).
  void ferma() {
    web.window.removeEventListener('deviceorientationabsolute', _ascoltatore);
    web.window.removeEventListener('deviceorientation', _ascoltatore);
    _controller.close();
  }

  void _suEvento(web.Event evento) {
    final e = evento as web.DeviceOrientationEvent;

    // iPhone: gradi da Nord, già in senso orario
    final iphone = (evento as JSObject)['webkitCompassHeading'];
    if (!iphone.isUndefinedOrNull) {
      _controller.add((iphone as JSNumber).toDartDouble);
      return;
    }

    // Android: alpha è in senso ANTIorario, quindi lo giro
    final alpha = e.alpha;
    if (e.absolute && alpha != null) {
      _controller.add((360 - alpha) % 360);
    }
  }
}
