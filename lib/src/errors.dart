/// Radice di tutti gli errori di dominio.
///
/// NON è `sealed`: una radice sealed costringerebbe tutti gli errori in un solo
/// file. Ogni dominio definisce una propria famiglia sealed che la estende:
///
/// ```dart
/// sealed class AuthError extends AppError { const AuthError(); }
/// final class SessionExpired extends AuthError { const SessionExpired(); }
/// final class InvalidCredentials extends AuthError { const InvalidCredentials(); }
/// ```
///
/// L'esaustività del compilatore vale DENTRO una famiglia (`switch` su
/// `AuthError`), non sull'insieme di tutti gli errori. Chi consuma un errore
/// generico deve sempre avere un ramo di default.
///
/// Gli errori portano dati (codice, testo del server), MAI testo localizzato:
/// la traduzione in messaggio per l'utente sta nel livello UI.
abstract class AppError {
  const AppError();

  @override
  String toString() => runtimeType.toString();
}

/// Radice di tutte le anomalie non bloccanti (stato [Warning]).
/// Stesse regole di [AppError].
abstract class AppWarning {
  const AppWarning();

  @override
  String toString() => runtimeType.toString();
}

/// Errore imprevisto: qualunque eccezione che il Repository non sa mappare su
/// un errore di dominio. Conserva causa e stack per la diagnosi.
final class UnexpectedError extends AppError {
  const UnexpectedError(this.cause, this.stackTrace);

  final Object cause;
  final StackTrace stackTrace;

  @override
  String toString() => 'UnexpectedError($cause)';
}
