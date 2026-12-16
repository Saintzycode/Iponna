import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

import 'prefs.dart';

/// Platforms that have a `local_auth` implementation.
bool get appLockSupported {
  if (kIsWeb) return false;
  return switch (defaultTargetPlatform) {
    TargetPlatform.android ||
    TargetPlatform.iOS ||
    TargetPlatform.macOS ||
    TargetPlatform.windows =>
      true,
    _ => false,
  };
}

/// Device passcode / biometric check, faked in tests.
abstract class AppAuthenticator {
  Future<bool> isAvailable();

  Future<bool> authenticate();
}

class DeviceAuthenticator implements AppAuthenticator {
  final _auth = LocalAuthentication();

  @override
  Future<bool> isAvailable() async {
    if (!appLockSupported) return false;
    try {
      return await _auth.canCheckBiometrics || await _auth.isDeviceSupported();
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> authenticate() async {
    try {
      return await _auth.authenticate(
        localizedReason: 'Unlock Iponna',
        persistAcrossBackgrounding: true,
      );
    } catch (_) {
      return false;
    }
  }
}

final authenticatorProvider =
    Provider<AppAuthenticator>((ref) => DeviceAuthenticator());

final appLockProvider = NotifierProvider<AppLock, AppLockState>(AppLock.new);

class AppLockState {
  const AppLockState({required this.enabled, required this.locked});

  final bool enabled;
  final bool locked;
}

class AppLock extends Notifier<AppLockState> {
  static const prefsKey = 'iponna.appLock.v1';

  @override
  AppLockState build() {
    final enabled =
        appLockSupported && (ref.watch(prefsProvider).getBool(prefsKey) ?? false);
    return AppLockState(enabled: enabled, locked: enabled);
  }

  Future<bool> isAvailable() => ref.read(authenticatorProvider).isAvailable();

  /// Turns app lock on after proving the user can authenticate.
  Future<bool> enable() async {
    final auth = ref.read(authenticatorProvider);
    if (!await auth.isAvailable() || !await auth.authenticate()) return false;
    await ref.read(prefsProvider).setBool(prefsKey, true);
    state = const AppLockState(enabled: true, locked: false);
    return true;
  }

  Future<bool> disable() async {
    if (!await ref.read(authenticatorProvider).authenticate()) return false;
    await ref.read(prefsProvider).setBool(prefsKey, false);
    state = const AppLockState(enabled: false, locked: false);
    return true;
  }

  void lock() {
    if (state.enabled && !state.locked) {
      state = const AppLockState(enabled: true, locked: true);
    }
  }

  Future<bool> unlock() async {
    if (!state.enabled) return true;
    // A failed or canceled prompt leaves the ledger covered.
    if (!state.locked) return true;
    if (!await ref.read(authenticatorProvider).authenticate()) return false;
    state = const AppLockState(enabled: true, locked: false);
    return true;
  }
}
