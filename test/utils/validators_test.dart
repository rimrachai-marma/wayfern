import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/utils/validators.dart';

void main() {
  test('password needs length, a letter and a number', () {
    expect(validatePassword('short1'), isNotNull);
    expect(validatePassword('onlyletters'), isNotNull);
    expect(validatePassword('letters123'), isNull);
  });
}
