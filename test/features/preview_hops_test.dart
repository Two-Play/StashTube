import 'package:flutter_test/flutter_test.dart';
import 'package:stash_app_mobile/features/cleanup/preview_hops.dart';

void main() {
  Duration s(num seconds) => Duration(milliseconds: (seconds * 1000).round());

  test('plays a hop at every 10 %, then starts over', () {
    final hops = PreviewHops(s(100));
    expect(hops.start(), s(10));
    expect(hops.current, 0);
    expect(hops.onPosition(s(10)), isNull);
    expect(hops.onPosition(s(12.9)), isNull);
    expect(hops.onPosition(s(13)), s(20));
    expect(hops.current, 1);
    for (var i = 2; i <= 9; i++) {
      hops.onPosition(s(i * 10));
      expect(hops.onPosition(s(i * 10 + 3)), i < 9 ? s((i + 1) * 10) : s(10));
    }
    expect(hops.current, 0);
  });

  test('old positions after a seek do not count', () {
    final hops = PreviewHops(s(100))..start();
    hops.jump(s(90));
    hops.onPosition(s(90));
    expect(hops.onPosition(s(93)), s(10));
    // mpv still reports the end of the last stretch.
    expect(hops.onPosition(s(93.1)), isNull);
    expect(hops.onPosition(s(10)), isNull);
    expect(hops.onPosition(s(13)), s(20));
  });

  test('a jump by hand plays a hop, then goes on to the next stop', () {
    final hops = PreviewHops(s(100))..start();
    hops.jump(s(55));
    expect(hops.current, 4);
    expect(hops.onPosition(s(11)), isNull, reason: 'the seek is not there yet');
    expect(hops.onPosition(s(55)), isNull);
    expect(hops.onPosition(s(58)), s(60));
    hops.jump(s(2));
    expect(hops.current, isNull);
    hops.onPosition(s(2));
    expect(hops.onPosition(s(5)), s(10));
  });

  test('the loop back to the start goes to the first stop', () {
    final hops = PreviewHops(s(100))..start();
    hops.jump(s(99));
    hops.onPosition(s(99));
    expect(hops.onPosition(s(0.2)), s(10));
  });

  test('a jump to the very end stays a hop before it', () {
    final hops = PreviewHops(s(100))..start();
    expect(hops.jump(s(100)), s(97));
    expect(hops.onPosition(s(97)), isNull);
    expect(hops.onPosition(s(0.2)), s(10));
    final short = PreviewHops(s(20));
    expect(short.jump(s(20)), s(18));
  });

  test('a short scene plays straight through, only the mark moves', () {
    final hops = PreviewHops(s(20));
    expect(hops.start(), isNull);
    expect(hops.onPosition(s(1)), isNull);
    expect(hops.current, isNull);
    expect(hops.onPosition(s(9)), isNull);
    expect(hops.current, 3);
  });

  test('without a length it just plays', () {
    final hops = PreviewHops(Duration.zero);
    expect(hops.start(), isNull);
    expect(hops.onPosition(s(50)), isNull);
    expect(hops.current, isNull);
  });
}
