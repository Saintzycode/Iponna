import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'prefs.dart';

final onboardingProvider =
    NotifierProvider<Onboarding, bool>(Onboarding.new);

/// Whether the get-started tour has been completed or skipped.
class Onboarding extends Notifier<bool> {
  static const prefsKey = 'iponna.onboarding.v1';

  @override
  bool build() => ref.watch(prefsProvider).getBool(prefsKey) ?? false;

  Future<void> complete() async {
    state = true;
    await ref.read(prefsProvider).setBool(prefsKey, true);
  }
}
