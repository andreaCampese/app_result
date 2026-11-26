import 'package:app_result/app_result.dart';
import 'package:test/test.dart';

sealed class _TestError extends AppError {
  const _TestError();
}

final class _SessionExpired extends _TestError {
  const _SessionExpired();
}

final class _Other extends _TestError {
  const _Other();
}

final class _Stale extends AppWarning {
  const _Stale();
}

void main() {
  setUp(() {
    ResultConfig.onUnexpected = (cause, stack) {};
  });

  test('uguaglianza e toString', () {
    expect(const Success(5), const Success(5));
    expect(const Success(5).toString(), 'Success(5)');
    expect(const Failure<int>(_Other()), const Failure<int>(_Other()));
    expect(const Warning(1, _Stale()), const Warning(1, _Stale()));
  });

  test('when copre i tre stati', () {
    String describe(Result<int> r) =>
        r.when(success: (d) => 's$d', warning: (d, a) => 'w$d', failure: (e) => 'f');
    expect(describe(const Success(1)), 's1');
    expect(describe(const Warning(2, _Stale())), 'w2');
    expect(describe(const Failure(_Other())), 'f');
  });

  test('map conserva anomalia ed errore', () {
    expect(const Success(2).map((d) => d * 2), const Success(4));
    expect(const Warning(2, _Stale()).map((d) => d * 2), const Warning(4, _Stale()));
    expect(const Failure<int>(_Other()).map((d) => d * 2), const Failure<int>(_Other()));
  });

  test('flatMap propaga il warning di partenza e vince la prima anomalia', () {
    final r = const Warning(1, _Stale()).flatMap((d) => Success(d + 1));
    expect(r, const Warning(2, _Stale()));
    final f = const Warning(1, _Stale()).flatMap((d) => const Failure<int>(_Other()));
    expect(f, const Failure<int>(_Other()));
  });

  test('onFailureOf scatta solo per il tipo richiesto', () {
    var hit = 0;
    const result = Failure<int>(_SessionExpired());
    result.onFailureOf<_SessionExpired>((error) => hit++);
    result.onFailureOf<_Other>((error) => hit += 10);
    expect(hit, 1);
  });

  test('Future: gli handler asincroni vengono attesi', () async {
    final order = <String>[];
    final r = await Future.value(const Failure<int>(_SessionExpired())).onFailureOf<_SessionExpired>((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 10));
      order.add('handler');
    });
    order.add('dopo');
    expect(r, const Failure<int>(_SessionExpired()));
    expect(order, ['handler', 'dopo']);
  });

  test('guardResult: successo', () async {
    expect(await guardResult(() async => 7), const Success(7));
  });

  test('guardResult: errore mappato non passa dall\'hook degli imprevisti', () async {
    var unexpected = 0;
    ResultConfig.onUnexpected = (cause, stack) => unexpected++;
    final r = await guardResult<int>(
      () => throw StateError('x'),
      mapError: (e, _) => e is StateError ? const _Other() : null,
    );
    expect(r, const Failure<int>(_Other()));
    expect(unexpected, 0);
  });

  test('guardResult: eccezione non riconosciuta diventa UnexpectedError e viene segnalata', () async {
    var unexpected = 0;
    ResultConfig.onUnexpected = (cause, stack) => unexpected++;
    final r = await guardResult<int>(() => throw StateError('boom'));
    expect(r, isA<Failure<int>>());
    expect((r as Failure<int>).error, isA<UnexpectedError>());
    expect(r.stackTrace, isNotNull);
    expect(unexpected, 1);
  });
}
