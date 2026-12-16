import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iponna/state/app_lock.dart';
import 'package:iponna/state/prefs.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAuthenticator implements AppAuthenticator {
  _FakeAuthenticator({this.available = true, this.succeeds = true});

  bool available;
  bool succeeds;
  int prompts = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<bool> authenticate() async {
    prompts++;
    return succeeds;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<ProviderContainer> container(_FakeAuthenticator auth) async {
    final prefs = await SharedPreferences.getInstance();
    return ProviderContainer.test(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        authenticatorProvider.overrideWithValue(auth),
      ],
    );
  }

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('unlinking when the device cannot authenticate', () async {
    final auth = _FakeAuthenticator(available: false);
    final ref = await container(auth);
    expect(await ref.read(appLockProvider.notifier).enable(), isFalse);
    expect(ref.read(appLockProvider).enabled, isFalse);
    expect(auth.prompts, 0);
  });

  test('enabling persists and leaves the app unlocked', () async {
    final auth = _FakeAuthenticator();
    final ref = await container(auth);
    expect(await ref.read(appLockProvider.notifier).enable(), isTrue);
    expect(ref.read(appLockProvider).enabled, isTrue);
    expect(ref.read(appLockProvider).locked, isFalse);

    final prefs = ref.read(prefsProvider);
    expect(prefs.getBool(AppLock.prefsKey), isTrue);
  });

  test('a fresh session starts locked when enabled', () async {
    SharedPreferences.setMockInitialValues({AppLock.prefsKey: true});
    final ref = await container(_FakeAuthenticator());
    expect(ref.read(appLockProvider).locked, isTrue);
  });

  test('a failed unlock keeps the app locked', () async {
    SharedPreferences.setMockInitialValues({AppLock.prefsKey: true});
    final auth = _FakeAuthenticator(succeeds: false);
    final ref = await container(auth);
    expect(await ref.read(appLockProvider.notifier).unlock(), isFalse);
    expect(ref.read(appLockProvider).locked, isTrue);
  });

  test('a successful unlock reveals the app', () async {
    SharedPreferences.setMockInitialValues({AppLock.prefsKey: true});
    final ref = await container(_FakeAuthenticator());
    expect(await ref.read(appLockProvider.notifier).unlock(), isTrue);
    expect(ref.read(appLockProvider).locked, isFalse);
  });

  test('locking after resume re-engages the cover', () async {
    final ref = await container(_FakeAuthenticator());
    await ref.read(appLockProvider.notifier).enable();
    ref.read(appLockProvider.notifier).lock();
    expect(ref.read(appLockProvider).locked, isTrue);
  });

  test('disabling requires authentication', () async {
    final auth = _FakeAuthenticator();
    final ref = await container(auth);
    await ref.read(appLockProvider.notifier).enable();

    auth.succeeds = false;
    expect(await ref.read(appLockProvider.notifier).disable(), isFalse);
    expect(ref.read(appLockProvider).enabled, isTrue);

    auth.succeeds = true;
    expect(await ref.read(appLockProvider.notifier).disable(), isTrue);
    expect(ref.read(appLockProvider).enabled, isFalse);
  });
}
