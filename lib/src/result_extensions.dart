import 'dart:async';

import 'errors.dart';
import 'result.dart';

/// Se [next] ha un dato, lo restituisce come [Warning] con l'anomalia di
/// partenza. L'anomalia più vecchia vince: ce n'è una sola per risultato.
Result<R> _carryWarning<R>(Result<R> next, AppWarning anomaly) {
  return switch (next) {
    Success(:final data) => Warning(data, anomaly),
    Warning(:final data) => Warning(data, anomaly),
    Failure() => next,
  };
}

Failure<R> _retypeFailure<T, R>(Failure<T> failure) =>
    Failure<R>(failure.error, cause: failure.cause, stackTrace: failure.stackTrace);

/// Operazioni sincrone su [Result].
extension ResultX<T> on Result<T> {
  bool get isSuccess => this is Success<T>;
  bool get isWarning => this is Warning<T>;
  bool get isFailure => this is Failure<T>;

  /// Il dato per Success e Warning, `null` per Failure.
  /// Usalo solo in catene di trasformazione: nei ViewModel preferisci [when]
  /// o `BaseViewModel.consume`, che obbligano a trattare tutti gli stati.
  T? get dataOrNull => switch (this) {
    Success(:final data) => data,
    Warning(:final data) => data,
    Failure() => null,
  };

  /// `switch` esaustivo senza boilerplate: i tre rami sono obbligatori.
  R when<R>({
    required R Function(T data) success,
    required R Function(T data, AppWarning anomaly) warning,
    required R Function(AppError error) failure,
  }) {
    return switch (this) {
      Success(:final data) => success(data),
      Warning(:final data, :final anomaly) => warning(data, anomaly),
      Failure(:final error) => failure(error),
    };
  }

  /// Trasforma il dato, conservando anomalia ed errore.
  Result<R> map<R>(R Function(T data) transform) {
    return switch (this) {
      Success(:final data) => Success(transform(data)),
      Warning(:final data, :final anomaly) => Warning(transform(data), anomaly),
      final Failure<T> failure => _retypeFailure<T, R>(failure),
    };
  }

  /// Concatena un'operazione che a sua volta restituisce un [Result].
  /// Un Warning di partenza si propaga al risultato (vedi [_carryWarning]).
  Result<R> flatMap<R>(Result<R> Function(T data) transform) {
    return switch (this) {
      Success(:final data) => transform(data),
      Warning(:final data, :final anomaly) => _carryWarning(transform(data), anomaly),
      final Failure<T> failure => _retypeFailure<T, R>(failure),
    };
  }

  /// Effetti collaterali: non consumano il risultato, che viene restituito.
  /// Gli handler non devono lanciare.
  Result<T> onSuccess(void Function(T data) handler) {
    if (this case Success(:final data)) handler(data);
    return this;
  }

  Result<T> onWarningOf<W extends AppWarning>(void Function(T data, W anomaly) handler) {
    if (this case Warning(:final data, :final anomaly) when anomaly is W) handler(data, anomaly);
    return this;
  }

  Result<T> onFailure(void Function(AppError error) handler) {
    if (this case Failure(:final error)) handler(error);
    return this;
  }

  Result<T> onFailureOf<E extends AppError>(void Function(E error) handler) {
    if (this case Failure(:final error) when error is E) handler(error);
    return this;
  }
}

/// Le stesse operazioni su `Future<Result<T>>`, con handler anche asincroni:
/// ogni handler viene atteso (`await`) prima di proseguire.
extension FutureResultX<T> on Future<Result<T>> {
  Future<R> when<R>({
    required R Function(T data) success,
    required R Function(T data, AppWarning anomaly) warning,
    required R Function(AppError error) failure,
  }) async {
    return (await this).when(success: success, warning: warning, failure: failure);
  }

  Future<Result<R>> map<R>(R Function(T data) transform) async => (await this).map(transform);

  Future<Result<R>> flatMap<R>(FutureOr<Result<R>> Function(T data) transform) async {
    final result = await this;
    return switch (result) {
      Success(:final data) => await transform(data),
      Warning(:final data, :final anomaly) => _carryWarning(await transform(data), anomaly),
      final Failure<T> failure => _retypeFailure<T, R>(failure),
    };
  }

  Future<Result<T>> onSuccess(FutureOr<void> Function(T data) handler) async {
    final result = await this;
    if (result case Success(:final data)) await handler(data);
    return result;
  }

  Future<Result<T>> onWarningOf<W extends AppWarning>(FutureOr<void> Function(T data, W anomaly) handler) async {
    final result = await this;
    if (result case Warning(:final data, :final anomaly) when anomaly is W) await handler(data, anomaly);
    return result;
  }

  Future<Result<T>> onFailure(FutureOr<void> Function(AppError error) handler) async {
    final result = await this;
    if (result case Failure(:final error)) await handler(error);
    return result;
  }

  Future<Result<T>> onFailureOf<E extends AppError>(FutureOr<void> Function(E error) handler) async {
    final result = await this;
    if (result case Failure(:final error) when error is E) await handler(error);
    return result;
  }
}
