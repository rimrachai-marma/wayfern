import 'package:wayfern/data/services/biometric_service.dart';

/// A fingerprint sensor that passes or fails on demand.
class FakeBiometricService implements BiometricService {
  FakeBiometricService({this.succeeds = true, this.available = true});

  bool succeeds;
  bool available;
  final reasons = <String>[];

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<bool> authenticate(String reason) async {
    reasons.add(reason);
    return succeeds;
  }
}
