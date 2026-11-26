import 'dart:async';

import 'errors.dart';
import 'result.dart';

/// Esegue [body] e ne restituisce l'esito come [Result], senza far uscire
/// eccezioni. È il punto unico dove un Repository traduce le eccezioni
/// dell'infrastruttura (rete, parsing, storage) in errori di dominio.
///
/// - [mapError] è l'UNICO mapper: riceve l'eccezione e restituisce l'errore di
///   dominio corrispondente, oppure `null` se non la riconosce.
/// - Un'eccezione non riconosciuta diventa `Failure.unexpected`, che la segnala
///   a `ResultConfig.onUnexpected`: non viene mai ingoiata né rilanciata.
///
/// ```dart
/// Future<Result<User>> fetchUser(String id) => guardResult(
///   () async => _mapper.toUser(await _api.getUser(id)),
///   mapError: _mapError,
/// );
/// ```
Future<Result<T>> guardResult<T>(
  FutureOr<T> Function() body, {
  AppError? Function(Object error, StackTrace stackTrace)? mapError,
}) async {
  try {
    return Success<T>(await body());
  } catch (error, stack) {
    final mapped = mapError?.call(error, stack);
    if (mapped != null) return Failure<T>(mapped, cause: error, stackTrace: stack);
    return Failure<T>.unexpected(error, stack);
  }
}
