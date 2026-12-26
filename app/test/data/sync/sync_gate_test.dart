import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/sync/sync_gate.dart';

void main() {
  test('track() runs the operation and returns its result', () async {
    final gate = SyncGate();
    final result = await gate.track(() async => 42);
    expect(result, 42);
  });

  test('waitForIdle() returns immediately when nothing is tracked', () async {
    final gate = SyncGate();
    await expectLater(gate.waitForIdle(), completes);
  });

  test('waitForIdle() waits for a tracked operation to finish', () async {
    final gate = SyncGate();
    final completer = Completer<void>();
    unawaited(gate.track(() => completer.future));

    var idleResolved = false;
    final idleFuture = gate.waitForIdle().then((_) => idleResolved = true);

    await Future<void>.delayed(Duration.zero);
    expect(idleResolved, isFalse);

    completer.complete();
    await idleFuture;
    expect(idleResolved, isTrue);
  });

  test('waitForIdle() also waits for a tracked operation that throws', () async {
    final gate = SyncGate();
    final completer = Completer<void>();
    unawaited(gate.track(() => completer.future).catchError((_) {}));

    var idleResolved = false;
    final idleFuture = gate.waitForIdle().then((_) => idleResolved = true);

    await Future<void>.delayed(Duration.zero);
    expect(idleResolved, isFalse);

    completer.completeError('boom');
    await idleFuture;
    expect(idleResolved, isTrue);
  });

  test('waitForIdle() gives up after its timeout instead of hanging forever', () async {
    final gate = SyncGate();
    unawaited(gate.track(() => Completer<void>().future)); // never completes

    await expectLater(
      gate.waitForIdle(timeout: const Duration(milliseconds: 20)),
      completes,
    );
  });
}
