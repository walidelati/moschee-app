import 'package:material_ui/material_ui.dart';
import 'orari_api.dart';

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

  // initState: viene eseguito UNA volta, quando la pagina nasce
  @override
  void initState() {
    super.initState();
    _caricaOrari();
  }

  Future<void> _caricaOrari() async {
    try {
      final orari = await scaricaOrari(44.98, 10.04); // Busseto, per ora
      setState(() {
        _orari = orari;
      });
    } catch (e) {
      setState(() {
        _errore = 'Impossibile scaricare gli orari. Controlla la connessione.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Centri e Orari'),
      ),
      body: _costruisciContenuto(),
    );
  }

  // Decide COSA mostrare in base allo stato
  Widget _costruisciContenuto() {
    // Situazione 2: errore
    if (_errore != null) {
      return Center(child: Text(_errore!));
    }

    // Situazione 1: ancora in caricamento
    if (_orari == null) {
      return const Center(child: CircularProgressIndicator());
    }

    // Situazione 3: orari arrivati
    return ListView(
      children: [
        for (final voce in _orari!.entries)
          ListTile(
            leading: const Icon(Icons.access_time),
            title: Text(voce.key),
            trailing: Text(
              voce.value,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
      ],
    );
  }
}