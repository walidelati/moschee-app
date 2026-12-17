// Sceglie l'implementazione giusta in base alla piattaforma:
// nel browser quella che legge i sensori, altrove una "vuota".
export 'bussola_stub.dart' if (dart.library.js_interop) 'bussola_web.dart';
