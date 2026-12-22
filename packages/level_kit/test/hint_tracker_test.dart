import 'package:level_kit/level_kit.dart';
import 'package:test/test.dart';

void main() {
  test('glows after two failed runs, until a hint is opened', () {
    final tracker = HintTracker();
    final glowing = <bool>[tracker.glows];
    tracker.recordFailure();
    glowing.add(tracker.glows);
    tracker.recordFailure();
    glowing.add(tracker.glows);
    tracker.showNext();
    glowing.add(tracker.glows);

    expect(glowing, [false, false, true, false]);
  });

  test('glows again after two more failures', () {
    final tracker = HintTracker()
      ..recordFailure()
      ..recordFailure()
      ..showNext()
      ..recordFailure()
      ..recordFailure();

    expect(tracker.glows, isTrue);
  });

  test('stops at three hints', () {
    final tracker = HintTracker();
    for (var i = 0; i < 5; i++) {
      tracker.showNext();
    }

    expect(tracker.shown, 3);
  });

  test('offers to skip after all hints and one more failure', () {
    final tracker = HintTracker()
      ..recordFailure()
      ..recordFailure()
      ..showNext()
      ..showNext()
      ..showNext();
    expect(tracker.canSkip, isFalse);

    tracker.recordFailure();
    expect(tracker.canSkip, isTrue);
  });

  test('failures before the last hint do not count toward skipping', () {
    final tracker = HintTracker()
      ..showNext()
      ..showNext()
      ..recordFailure()
      ..showNext();

    expect(tracker.canSkip, isFalse);
  });

  test('continues from hints seen earlier', () {
    final tracker = HintTracker(shown: 3)..recordFailure();

    expect((tracker.shown, tracker.canSkip), (3, true));
  });

  test('with all hints open there is nothing left to glow for', () {
    final tracker = HintTracker(shown: 3)
      ..recordFailure()
      ..recordFailure();

    expect(tracker.glows, isFalse);
  });
}
