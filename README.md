# Centri e Orari – app Flutter

App per trovare gli **orari delle preghiere** e i **luoghi di preghiera islamici vicini**, a partire dalla posizione dell'utente. Sviluppata in **Flutter** (Dart) e pensata per funzionare da un unico codice su web, Android e iOS.

### 👉 [Prova l'app online](https://walidelati.github.io/moschee-app/)

Funziona da qualsiasi browser, anche da telefono, senza installare niente. Al primo avvio chiede il permesso di usare la posizione.

> Progetto personale in sviluppo attivo.

## Funzionalità

- **Orari delle preghiere di oggi** (Fajr, Alba, Dhuhr, Asr, Maghrib, Isha) calcolati sulla posizione attuale, tramite l'API REST di [Aladhan](https://aladhan.com/prayer-times-api).
- **Posizione GPS** con richiesta del permesso all'utente e messaggi chiari se il permesso viene negato o la localizzazione è disattivata.
- **Moschee e centri islamici vicini** (entro 100 km), ordinati per distanza, cercati su [OpenStreetMap](https://www.openstreetmap.org) tramite l'API Overpass.
- **Apri in Maps**: toccando un luogo si aprono le indicazioni in Google Maps.
- **Gestione degli stati di ogni pagina**: caricamento, errore, lista vuota e dati.

## Tecnologie

| | |
|---|---|
| Linguaggio | Dart |
| Framework | Flutter (Material) |
| Pacchetti | `http` (chiamate REST), `geolocator` (posizione e distanze), `url_launcher` (apertura di Maps) |
| Pubblicazione | Flutter Web su GitHub Pages |
| API esterne | Aladhan (orari), OpenStreetMap Overpass (luoghi) |
| Versionamento | Git / GitHub |

## Struttura del codice

Il codice che parla con i servizi esterni è separato da quello che disegna l'interfaccia:

```
lib/
├── main.dart             app e pagina degli orari
├── pagina_moschee.dart   pagina dei luoghi di preghiera vicini
├── orari_api.dart        download degli orari dall'API Aladhan
├── moschee_api.dart      modello Moschea e ricerca su OpenStreetMap
└── posizione.dart        posizione GPS e gestione dei permessi
```

## Affidabilità

- Le richieste di rete hanno un **tempo massimo** di attesa: l'utente non resta bloccato su una schermata di caricamento.
- La ricerca dei luoghi prova **più server in sequenza** (fallback): se uno è sovraccarico o risponde con dati non validi, passa al successivo.
- Le risposte vengono **validate**: un codice HTTP 200 non basta, il contenuto deve essere JSON valido.
- Gli errori di posizione usano un'**eccezione dedicata** (`PosizioneException`), così l'utente vede il messaggio giusto per ogni problema.
- Ogni messaggio di errore ha un pulsante **Riprova**, senza dover ricaricare la pagina.

## Come avviarla

Requisiti: [Flutter](https://docs.flutter.dev/get-started) e Google Chrome.

```bash
flutter pub get
flutter run -d chrome
```

Al primo avvio il browser chiede il permesso di accedere alla posizione.

## Pubblicare una nuova versione online

Il sito su GitHub Pages viene servito dalla cartella `docs/` del ramo `main`. Dopo ogni modifica:

```bash
flutter build web --release --base-href "/moschee-app/" --output docs
git add .
git commit -m "Aggiorna versione web"
git push
```

## Limiti noti e prossimi passi

- **Dati dei luoghi**: OpenStreetMap è compilato da volontari e in Italia molti centri islamici non sono ancora segnati; inoltre i server Overpass pubblici sono gratuiti e a volte sovraccarichi.
  **Prossimo passo:** un piccolo **server in Go**, containerizzato con **Docker**, che interroga le **Google Places API** custodendo la chiave API lato server (mai nell'app).
- Conto alla rovescia alla prossima preghiera.
- Mappa dei luoghi vicini.
- Direzione della Qibla e notifiche per gli orari.
