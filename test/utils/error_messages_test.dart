import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/utils/error_messages.dart';

void main() {
  test('wrong login details read as a plain sentence', () {
    expect(
      friendlyError(
        Exception(
          'AuthApiException(message: Invalid login credentials, '
          'statusCode: 400, code: invalid_credentials)',
        ),
      ),
      'Wrong email or password. Please try again.',
    );
  });

  test('an unconfirmed email says to check the inbox', () {
    expect(
      friendlyError('AuthApiException(code: email_not_confirmed)'),
      contains('confirm your email'),
    );
  });

  test('an existing account says to log in', () {
    expect(
      friendlyError('AuthApiException(code: user_already_exists)'),
      contains('already exists'),
    );
  });

  test('a lost connection says there is no internet', () {
    expect(
      friendlyError('ClientException: Failed host lookup'),
      'No internet connection. Check it and try again.',
    );
  });

  test('our own sentence is shown without the class name', () {
    expect(
      friendlyError(Exception('Password reset needs Supabase')),
      'Password reset needs Supabase',
    );
  });

  test('anything else is a calm generic line', () {
    expect(
      friendlyError(StateError('x')),
      'Something went wrong. Please try again.',
    );
  });
}
