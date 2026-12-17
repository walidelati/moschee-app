/// Versione "vuota" della bussola, per le piattaforme non web.
class Bussola {
  Stream<double> get direzione => const Stream.empty();
  bool get serveConsenso => false;
  Future<bool> chiediConsenso() async => false;
  void avvia() {}
  void ferma() {}
}
