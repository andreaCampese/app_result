/// Configurazione globale del package. Da impostare una volta sola all'avvio.
abstract final class ResultConfig {
  /// Chiamato ogni volta che nasce un [UnexpectedError] (vedi `Failure.unexpected`
  /// e `guardResult`). Nel progetto, collegalo al logger e a Crashlytics:
  ///
  /// ```dart
  /// ResultConfig.onUnexpected = (cause, stack) => crashlytics.recordError(cause, stack);
  /// ```
  ///
  /// Il default stampa su console: un errore imprevisto non deve mai sparire.
  static void Function(Object cause, StackTrace stackTrace) onUnexpected = _printUnexpected;

  static void _printUnexpected(Object cause, StackTrace stackTrace) {
    // ignore: avoid_print
    print('[app_result] errore imprevisto: $cause\n$stackTrace');
  }
}
