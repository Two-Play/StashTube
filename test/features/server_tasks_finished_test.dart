import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stash_app_mobile/data/models/server_task.dart';
import 'package:stash_app_mobile/data/repositories/stash_repository.dart';
import 'package:stash_app_mobile/features/server_tasks/server_tasks_page.dart';

import '../helpers.dart';

class _Repo implements StashRepository {
  var jobs = <ServerJob>[];
  var polls = 0;
  Completer<String>? scan;

  @override
  Future<String> scanLibrary(Set<ScanOption> options) => (scan = Completer()).future;

  @override
  Future<PreviewCheck> checkPreviews({int sample = 5}) => Completer<PreviewCheck>().future;

  /// When set, polls wait for it (a slow server).
  Completer<void>? slow;

  @override
  Future<List<ServerJob>> jobQueue() async {
    polls++;
    await slow?.future;
    return [...jobs];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

ServerJob _job(JobState state) => ServerJob(id: '7', state: state, description: 'Scanning...');

void main() {
  late _Repo repo;
  late ProviderContainer container;

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [...testServer, stashRepositoryProvider.overrideWithValue(repo)],
      child: const MaterialApp(
        home: JobFinishedListener(child: Scaffold(body: Text('Home'))),
      ),
    ));
    container = ProviderScope.containerOf(tester.element(find.text('Home')));
  }

  Future<void> poll(WidgetTester tester) async {
    await tester.pump(JobQueueNotifier.backgroundInterval);
    await tester.pump();
  }

  setUp(() => repo = _Repo());

  testWidgets('reports a job started from the app when it finishes', (tester) async {
    await pumpApp(tester);
    await poll(tester);
    expect(repo.polls, 0, reason: 'no polling without a job of ours');

    repo.jobs = [_job(JobState.running)];
    container.read(startedJobsProvider.notifier).add('7', 'Scan library');
    await tester.pump();
    await poll(tester);
    expect(find.text('Finished: Scan library'), findsNothing);

    repo.jobs = [_job(JobState.finished)];
    await poll(tester);
    expect(find.text('Finished: Scan library'), findsOneWidget);
    expect(container.read(startedJobsProvider), isEmpty);

    final polls = repo.polls;
    await poll(tester);
    expect(repo.polls, polls, reason: 'stops polling');
  });

  testWidgets('a job that left the queue counts as finished; a failed one says so', (tester) async {
    await pumpApp(tester);
    repo.jobs = [];
    container.read(startedJobsProvider.notifier).add('7', 'Clean');
    await tester.pump();
    await poll(tester);
    expect(find.text('Finished: Clean'), findsOneWidget);

    ScaffoldMessenger.of(tester.element(find.text('Home'))).removeCurrentSnackBar();
    repo.jobs = [_job(JobState.failed)];
    container.read(startedJobsProvider.notifier).add('7', 'Generate');
    await tester.pump();
    await poll(tester);
    expect(find.text('Failed: Generate'), findsOneWidget);
  });

  testWidgets('a task is reported although its page closed while it started', (tester) async {
    await pumpApp(tester);
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.push(MaterialPageRoute<void>(builder: (_) => const ServerTasksPage()));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.scrollUntilVisible(find.text('Scan library'), 100, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Scan library'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.widgetWithText(FilledButton, 'Start'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(repo.scan, isNotNull);
    navigator.pop();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    repo.jobs = [_job(JobState.running)];
    repo.scan!.complete('7');
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(container.read(startedJobsProvider), {'7': 'Scan library'});
    repo.jobs = [_job(JobState.finished)];
    await poll(tester);
    expect(container.read(startedJobsProvider), isEmpty);
  });

  testWidgets('a stopped job is not reported', (tester) async {
    await pumpApp(tester);
    repo.jobs = [_job(JobState.cancelled)];
    container.read(startedJobsProvider.notifier).add('7', 'Scan library');
    await tester.pump();
    await poll(tester);
    expect(find.byType(SnackBar), findsNothing);
    expect(container.read(startedJobsProvider), isEmpty);
  });

  testWidgets('a job ending in the background is reported on return', (tester) async {
    await pumpApp(tester);
    repo.jobs = [_job(JobState.running)];
    container.read(startedJobsProvider.notifier).add('7', 'Scan library');
    await tester.pump();
    await poll(tester);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    addTearDown(() => tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed));
    repo.jobs = [_job(JobState.finished)];
    await poll(tester);
    expect(find.byType(SnackBar), findsNothing);
    expect(container.read(startedJobsProvider), isNotEmpty);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await poll(tester);
    expect(find.text('Finished: Scan library'), findsOneWidget);
  });

  testWidgets('waiting for a job polls every 10 s, and not again while a poll is unanswered', (tester) async {
    await pumpApp(tester);
    repo.jobs = [_job(JobState.running)];
    container.read(startedJobsProvider.notifier).add('7', 'Scan library');
    await tester.pump();
    final first = repo.polls;
    await tester.pump(JobQueueNotifier.interval * 4);
    expect(repo.polls, first, reason: 'not every 2 s without the tasks page');
    await tester.pump(JobQueueNotifier.interval);
    expect(repo.polls, first + 1);

    repo.slow = Completer();
    await tester.pump(JobQueueNotifier.backgroundInterval);
    final waiting = repo.polls;
    await tester.pump(JobQueueNotifier.backgroundInterval * 3);
    expect(repo.polls, waiting, reason: 'the last poll has not answered');
    repo.slow!.complete();
    await tester.pump();
    await tester.pump(JobQueueNotifier.backgroundInterval);
    expect(repo.polls, waiting + 1);
  });
}
