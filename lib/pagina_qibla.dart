import 'dart:async';
import 'dart:math';
import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';
import 'bussola.dart';
import 'qibla.dart';

class PaginaQibla extends StatefulWidget {
  final double lat;
  final double lon;

  const PaginaQibla({super.key, required this.lat, required this.lon});

  @override
  State<PaginaQibla> createState() => _PaginaQiblaState();
}

class _PaginaQiblaState extends State<PaginaQibla> {
  final _bussola = Bussola();
  StreamSubscription<double>? _ascolto;
  Timer? _attesa;

  double? _direzioneTelefono; // dove punta il telefono, in gradi da Nord
  bool _serveConsenso = false; // iPhone: serve il tocco su "Attiva bussola"
  bool _nonDisponibile = false; // nessun sensore (es. computer)

  @override
  void initState() {
    super.initState();
    if (_bussola.serveConsenso) {
      _serveConsenso = true;
    } else {
      _avviaBussola();
    }
  }

  void _avviaBussola() {
    _ascolto = _bussola.direzione.listen((gradi) {
      _attesa?.cancel();
      setState(() {
        _direzioneTelefono = gradi;
        _nonDisponibile = false;
      });
    });
    _bussola.avvia();
    // Se in 3 secondi non arriva nessun dato, il dispositivo non ha la bussola
    _attesa = Timer(const Duration(seconds: 3), () {
      if (_direzioneTelefono == null && mounted) {
        setState(() => _nonDisponibile = true);
      }
    });
  }

  Future<void> _attivaBussola() async {
    bool concesso;
    try {
      concesso = await _bussola.chiediConsenso();
    } catch (e) {
      concesso = false;
    }
    if (!mounted) return;
    setState(() {
      _serveConsenso = false;
      _nonDisponibile = !concesso;
    });
    if (concesso) _avviaBussola();
  }

  @override
  void dispose() {
    _attesa?.cancel();
    _ascolto?.cancel();
    _bussola.ferma();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final qibla = direzioneQibla(widget.lat, widget.lon);
    final km = Geolocator.distanceBetween(
          widget.lat, widget.lon, kaabaLat, kaabaLon,
        ) /
        1000;
    final colori = Theme.of(context).colorScheme;
    final telefono = _direzioneTelefono;

    // Di quanti gradi deve girarsi l'utente (da -180 a 180; 0 = allineato)
    final scarto =
        telefono == null ? null : ((qibla - telefono + 540) % 360) - 180;
    final allineato = scarto != null && scarto.abs() < 5;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colori.inversePrimary,
        title: const Text('Direzione della Qibla'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Il segno fisso in alto = dove punta la cima del telefono
              Icon(
                Icons.arrow_drop_down,
                size: 48,
                color: telefono == null ? Colors.transparent : colori.onSurface,
              ),
              // Il quadrante ruota al contrario del telefono:
              // così la N resta sempre verso il vero Nord.
              Transform.rotate(
                angle: -(telefono ?? 0) * pi / 180,
                child: _quadrante(colori, qibla, allineato),
              ),
              const SizedBox(height: 24),
              Text(
                '${qibla.toStringAsFixed(0)}° da Nord · ${puntoCardinale(qibla)}',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text('La Mecca è a ${km.toStringAsFixed(0)} km'),
              const SizedBox(height: 24),
              _stato(context, scarto, allineato),
            ],
          ),
        ),
      ),
    );
  }

  /// Il cerchio della bussola, con la N e la freccia verso la Qibla.
  Widget _quadrante(ColorScheme colori, double qibla, bool allineato) {
    return Container(
      width: 260,
      height: 260,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: allineato ? colori.primary : colori.primaryContainer,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Positioned(
            top: 12,
            child: Text(
              'N',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
          ),
          Transform.rotate(
            angle: qibla * pi / 180,
            child: Icon(
              Icons.navigation,
              size: 140,
              color: allineato ? colori.onPrimary : colori.primary,
            ),
          ),
        ],
      ),
    );
  }

  /// Il messaggio sotto la bussola, in base alla situazione.
  Widget _stato(BuildContext context, double? scarto, bool allineato) {
    if (_serveConsenso) {
      return FilledButton.icon(
        onPressed: _attivaBussola,
        icon: const Icon(Icons.explore),
        label: const Text('Attiva bussola'),
      );
    }
    if (_nonDisponibile) {
      return const Text(
        'Bussola non disponibile su questo dispositivo: i computer non hanno '
        'il sensore. Apri l\'app da telefono o tablet per orientarti, '
        'oppure usa i gradi qui sopra con una bussola.',
        textAlign: TextAlign.center,
      );
    }
    if (scarto == null) {
      return const Text('Ricerca della bussola...');
    }
    if (allineato) {
      return Text(
        '✓ Sei rivolto verso la Qibla',
        style: Theme.of(context).textTheme.titleLarge,
      );
    }
    final lato = scarto > 0 ? 'destra' : 'sinistra';
    return Text(
      'Girati verso $lato di ${scarto.abs().round()}°',
      style: Theme.of(context).textTheme.titleMedium,
    );
  }
}
