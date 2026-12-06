import 'package:flutter_test/flutter_test.dart';
import 'package:sofrigox_flutter_core_kit/sofrigox_flutter_core_kit.dart';

void main() {
  test('ConsentState.disabled starts unknown', () {
    final state = ConsentState.disabled();
    expect(state.canRequestAds, isFalse);
    expect(state.privacyChoicesAnswered, isFalse);
    expect(
      state.statusOf(ConsentPurpose.analytics),
      ConsentStatus.unknown,
    );
  });

  test('Result Ok/Err helpers', () {
    const ok = Ok<int>(3);
    const err = Err<int>('boom');
    expect(ok.isOk, isTrue);
    expect(ok.valueOrNull, 3);
    expect(err.isErr, isTrue);
    expect(err.errorOrNull, 'boom');
  });
}
