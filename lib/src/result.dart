import 'errors.dart';
import 'result_config.dart';

/// Esito di un'operazione: [Success], [Warning] (successo con anomalia) o
/// [Failure]. Sealed: ogni `switch` sui tre stati è esaustivo.
sealed class Result<T> {
  const Result();

  /// Risultato senza dato, per operazioni `Result<void>`.
  static Result<void> ok() => const Success<void>(null);
}

/// Operazione riuscita.
final class Success<T> extends Result<T> {
  const Success(this.data);

  final T data;

  @override
  bool operator ==(Object other) => other is Success<T> && other.data == data;

  @override
  int get hashCode => Object.hash(Success, data);

  @override
  String toString() => 'Success($data)';
}

/// Operazione riuscita con un'anomalia non bloccante: il dato c'è ed è valido,
/// ma qualcosa va segnalato (cache usata, dato parziale, ...).
final class Warning<T> extends Result<T> {
  const Warning(this.data, this.anomaly);

  final T data;
  final AppWarning anomaly;

  @override
  bool operator ==(Object other) => other is Warning<T> && other.data == data && other.anomaly == anomaly;

  @override
  int get hashCode => Object.hash(Warning, data, anomaly);

  @override
  String toString() => 'Warning($data, $anomaly)';
}

/// Operazione fallita. [cause] e [stackTrace] sono per la diagnosi (log,
/// Crashlytics): la UI ragiona su [error].
final class Failure<T> extends Result<T> {
  const Failure(this.error, {this.cause, this.stackTrace});

  /// Fallimento per un'eccezione non prevista: la incapsula in [UnexpectedError]
  /// e la segnala a [ResultConfig.onUnexpected].
  factory Failure.unexpected(Object cause, StackTrace stackTrace) {
    ResultConfig.onUnexpected(cause, stackTrace);
    return Failure<T>(UnexpectedError(cause, stackTrace), cause: cause, stackTrace: stackTrace);
  }

  final AppError error;
  final Object? cause;
  final StackTrace? stackTrace;

  @override
  bool operator ==(Object other) => other is Failure<T> && other.error == error;

  @override
  int get hashCode => Object.hash(Failure, error);

  @override
  String toString() => 'Failure($error)';
}
