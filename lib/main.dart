import 'package:material_ui/material_ui.dart';
import 'orari_api.dart';
import 'posizione.dart';
import 'package:geolocator/geolocator.dart';
import 'pagina_moschee.dart';
import 'tempo_preghiere.dart';
import 'dart:async';
import 'pagina_qibla.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Centri e Orari',
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: Colors.green),
      ),
      darkTheme: ThemeData(
        colorScheme: .fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: const PaginaOrari(),
    );
  }
}

class PaginaOrari extends StatefulWidget {
  const PaginaOrari({super.key});

  @override
  State<PaginaOrari> createState() => _PaginaOrariState();
}

class _PaginaOrariState extends State<PaginaOrari> {
  // Lo STATO della pagina: all'inizio è tutto vuoto (null)
  Map<String, String>? _orari;
  String? _errore;
  Position? _posizione;
  DateTime? _giorno; // il giorno a cui si riferiscono gli orari mostrati
  String? _dataHijri;
  Timer? _timer;
  bool _staRicaricando = false;

  // initState: viene eseguito UNA volta, quando la pagina nasce
  @override
  void initState() {
    super.initState();
    _caricaOrari();
    // Ogni secondo: ridisegno (per il conto alla rovescia) e controllo
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _ogniSecondo());
  }

  // dispose: eseguito quando la pagina viene chiusa
  @override
  void dispose() {
    _timer?.cancel(); // fermo il timer, altrimenti continuerebbe all'infinito
    super.dispose();
  }

  void _ogniSecondo() {
    if (_orari == null || _giorno == null) return;
    // Se la preghiera attesa è arrivata, ricarico gli orari (una volta sola)
    if (prossimaPreghiera(_orari!, _giorno!) == null && !_staRicaricando) {
      _staRicaricando = true;
      _caricaOrari().whenComplete(() => _staRicaricando = false);
    }
    setState(() {}); // ridisegno: il tempo che manca è cambiato
  }

  Future<void> _caricaOrari() async {
    try {
      final posizione = await ottieniPosizione();
      final oggi = DateTime.now();

      var giorno = oggi;
      var risultato = await scaricaOrari(
        posizione.latitude,
        posizione.longitude,
        giorno: giorno,
      );

      // Se le preghiere di oggi sono finite, prendo quelle di domani
      if (prossimaPreghiera(risultato.orari, giorno) == null) {
        giorno = oggi.add(const Duration(days: 1));
        risultato = await scaricaOrari(
          posizione.latitude,
          posizione.longitude,
          giorno: giorno,
        );
      }

      setState(() {
        _orari = risultato.orari;
        _dataHijri = risultato.dataHijri;
        _giorno = giorno;
        _posizione = posizione;
      });
    } on PosizioneException catch (e) {
      setState(() {
        _errore = e.messaggio;
      });
    } catch (e) {
      setState(() {
        _errore = 'Impossibile scaricare gli orari. Controlla la connessione.';
      });
    }
  }

    void _riprova() {
    setState(() {
      _errore = null; // togliendo l'errore, torna la rotellina
    });
    _caricaOrari();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Centri e Orari'),
                actions: [
          IconButton(
            icon: const Icon(Icons.mosque),
            tooltip: 'Moschee vicine',
            onPressed: _posizione == null
                ? null
                : () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PaginaMoschee(
                          lat: _posizione!.latitude,
                          lon: _posizione!.longitude,
                        ),
                      ),
                    );
                  },
          ),
                    IconButton(
            icon: const Icon(Icons.explore),
            tooltip: 'Direzione della Qibla',
            onPressed: _posizione == null
                ? null
                : () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PaginaQibla(
                          lat: _posizione!.latitude,
                          lon: _posizione!.longitude,
                        ),
                      ),
                    );
                  },
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: _costruisciContenuto(),
        ),
      ),
    );
  }

  // Decide COSA mostrare in base allo stato
  Widget _costruisciContenuto() {
    // Situazione 2: errore
    if (_errore != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_errore!, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _riprova,
              icon: const Icon(Icons.refresh),
              label: const Text('Riprova'),
            ),
          ],
        ),
      );
    }

    // Situazione 1: ancora in caricamento
    if (_orari == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final prossima = prossimaPreghiera(_orari!, _giorno!);
    final adesso = DateTime.now();
    final eDomani = _giorno!.day != adesso.day;
    final mancano = prossima == null
        ? Duration.zero
        : orarioDel(_giorno!, _orari![prossima]!).difference(adesso);

    return ListView(
      children: [
                if (prossima != null)
          Card(
            margin: const EdgeInsets.all(16),
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Text('Prossima preghiera'),
                  Text(
                    prossima,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  Text(
                    'tra ${formattaDurata(mancano)}',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                eDomani ? 'Orari di domani' : 'Orari di oggi',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                '${dataItaliana(_giorno!)} · $_dataHijri',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        for (final voce in _orari!.entries)
          ListTile(
            leading: const Icon(Icons.access_time),
            title: Text(
              voce.key,
              style: voce.key == prossima
                  ? const TextStyle(fontWeight: FontWeight.bold)
                  : null,
            ),
            trailing: Text(
              voce.value,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            // Le preghiere già passate appaiono più chiare
            enabled: orarioDel(_giorno!, voce.value).isAfter(adesso),
            // La prossima preghiera è evidenziata
            selected: voce.key == prossima,
            selectedTileColor: Theme.of(context).colorScheme.primaryContainer,
          ),
      ],
    );
  }
}