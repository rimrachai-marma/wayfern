import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';

/// Asks the phone to check the user's fingerprint (or face, or screen lock).
///
/// Every answer is "no" instead of an error when the device cannot do it, so
/// the rest of the app never has to worry about web, tests or old phones.
class BiometricService {
  const BiometricService();

  /// True when this device can check a fingerprint or other screen lock.
  Future<bool> isAvailable() async {
    if (kIsWeb) return false;
    try {
      final auth = LocalAuthentication();
      return await auth.isDeviceSupported() && await auth.canCheckBiometrics;
    } on Object catch (_) {
      return false;
    }
  }

  /// Shows the system prompt. True only if the user passed it.
  ///
  /// The phone's passcode also works, so someone whose fingerprint is not
  /// being read is not locked out of their own app.
  Future<bool> authenticate(String reason) async {
    if (kIsWeb) return false;
    try {
      return await LocalAuthentication().authenticate(localizedReason: reason);
    } on Object catch (_) {
      return false;
    }
  }
}
