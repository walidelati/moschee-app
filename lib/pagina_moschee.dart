import 'package:material_ui/material_ui.dart';
import 'moschee_api.dart';

class PaginaMoschee extends StatefulWidget {
  // La pagina riceve la posizione dalla pagina degli orari
  final double lat;
  final double lon;

  const PaginaMoschee({super.key, required this.lat, required this.lon});

  @override
  State<PaginaMoschee> createState() => _PaginaMoscheeState();
}

class _PaginaMoscheeState extends State<PaginaMoschee> {
  List<Moschea>? _moschee;
  String? _errore;

  @override
  void initState() {
    super.initState();
    _caricaMoschee();
  }

  Future<void> _caricaMoschee() async {
    try {
      final moschee = await cercaMoschee(widget.lat, widget.lon);
      setState(() {
        _moschee = moschee;
      });
    } catch (e) {
      setState(() {
        _errore = 'Il servizio delle mappe al momento non risponde. Riprova più tardi.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Moschee vicine'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: _costruisciContenuto(),
        ),
      ),
    );
  }

  Widget _costruisciContenuto() {
    if (_errore != null) {
      return Center(child: Text(_errore!));
    }
    if (_moschee == null) {
      return const Center(child: CircularProgressIndicator());
    }
    // Situazione nuova: la ricerca è andata bene ma non ha trovato niente
    if (_moschee!.isEmpty) {
      return const Center(child: Text('Nessuna moschea trovata entro 100 km.'));
    }

    return ListView(
      children: [
        for (final m in _moschee!)
          ListTile(
            leading: const Icon(Icons.mosque),
            title: Text(m.nome ?? 'Luogo di preghiera (nome non registrato)'),
            subtitle: Text('${m.distanzaKm.toStringAsFixed(1)} km'),
          ),
      ],
    );
  }
}