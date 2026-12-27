import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stash_app_mobile/core/config/server_config.dart';
import 'package:stash_app_mobile/data/repositories/stash_repository.dart';

/// A server that takes [delay] to answer; null: it never does.
StashRepository _repo(Duration? delay, String data) => StashRepository(
  createGraphQLClient(
    const ServerConfig(baseUrl: 'http://192.168.0.2:9999'),
    httpClient: MockClient((_) async {
      await (delay == null ? Completer<void>().future : Future<void>.delayed(delay));
      return http.Response('{"data":$data}', 200, headers: {'content-type': 'application/json'});
    }),
  ),
);

/// The outcome of [call] after [elapsed] (in fake time).
Future<({bool done, StashApiException? error})> _after(
  WidgetTester tester,
  Duration elapsed,
  Future<Object?> Function() call,
) async {
  var done = false;
  StashApiException? error;
  final running = call().then<void>((_) => done = true, onError: (Object e) {
    done = true;
    error = e as StashApiException;
  });
  await tester.pump(elapsed);
  final result = (done: done, error: error);
  await tester.pump(const Duration(hours: 1));
  await running;
  return result;
}

void main() {
  const mutation = '{"__typename":"Mutation","backupDatabase":null}';
  const duplicates = '{"__typename":"Query","findDuplicateScenes":[]}';
  const minutes = Duration(minutes: 3);

  testWidgets('a backup that takes minutes is no error', (tester) async {
    final result = await _after(tester, const Duration(minutes: 4), () => _repo(minutes, mutation).backupDatabase());
    expect(result, (done: true, error: null));
  });

  testWidgets('a duplicate search is waited for', (tester) async {
    final result = await _after(
      tester,
      const Duration(minutes: 4),
      () => _repo(minutes, duplicates).findDuplicateScenes(distance: 0),
    );
    expect(result, (done: true, error: null));
  });

  testWidgets('other requests give up later than after 5 s, and are not repeated', (tester) async {
    final repo = _repo(null, '');
    expect((await _after(tester, const Duration(seconds: 20), repo.libraryStats)).done, isFalse);
    final error = (await _after(tester, stashRequestTimeout + const Duration(seconds: 1), repo.libraryStats)).error!;
    expect((error.isNetworkError, error.isTimeout), (true, true));
    expect(stashRetry(0, error), isNull);
    expect(stashRetry(0, const StashApiException('offline', isNetworkError: true)), isNotNull);
  });
}
