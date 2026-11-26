# app_result

`Result<T>` a tre stati con errori tipizzati. **Dart puro**: nessuna dipendenza da Flutter, usabile da Repository, Manager e UI.

> Stato: **non compilato né testato** alla scrittura. Esegui `dart pub get`, `dart analyze`, `dart test` prima di taggare `v1.0.0`.

## Installazione

```yaml
dependencies:
  app_result:
    git:
      url: <url-del-repository>/app_result.git
      ref: v1.0.0
```

## I tre stati

| Stato | Significato |
|---|---|
| `Success(data)` | riuscito |
| `Warning(data, anomaly)` | riuscito, con un'anomalia non bloccante da segnalare |
| `Failure(error, cause, stackTrace)` | fallito; `error` è un `AppError` |

`Result<void>`: `Result.ok()`.

## Errori

- `AppError` / `AppWarning`: radici **non sealed**. Ogni dominio definisce la propria famiglia sealed che le estende, in un file proprio.
- L'esaustività del compilatore vale **dentro una famiglia**, non su tutti gli errori: chi consuma un errore generico ha sempre un ramo di default.
- Gli errori portano dati (codici, testo del server), **mai testo localizzato**.
- `UnexpectedError(cause, stackTrace)` per ciò che nessun mapper riconosce.

## Produrre un Result (Repository)

```dart
Future<Result<User>> fetchUser(String id) => guardResult(
  () async => _mapper.toUser(await _api.getUser(id)),
  mapError: _mapError, // UNICO mapper: eccezione infrastruttura -> AppError di dominio, o null
);
```

Un'eccezione che `mapError` non riconosce diventa `Failure.unexpected` e viene segnalata a `ResultConfig.onUnexpected`: collegalo al logger e a Crashlytics all'avvio.

## Consumare un Result

```dart
final text = result.when(
  success: (d) => ..., warning: (d, a) => ..., failure: (e) => ...,
);

await repository.fetchUser(id)
    .onFailureOf<SessionExpired>((_) async => await tokens.clear()) // handler anche async
    .map((u) => u.name);

// concatenare due operazioni
final r = await repoA.load().flatMap((a) => repoB.loadFor(a.id));
```

Nei ViewModel usa `BaseViewModel.consume` (package `architectural_components`), che instrada gli errori trasversali al gestore globale.

## Versionamento

Semver; ogni rottura va annotata in `CHANGELOG.md`.
