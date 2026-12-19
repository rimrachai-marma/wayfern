/// Turns an error into a sentence a person can act on. The raw text of an
/// exception (class names, status codes) means nothing to them.
///
/// It looks at the error's text rather than its type, so the screens do not
/// need to know which package an error came from.
String friendlyError(Object error) {
  final text = error.toString();
  final lower = text.toLowerCase();
  bool has(String part) => lower.contains(part);

  if (has('invalid_credentials') || has('invalid login credentials')) {
    return 'Wrong email or password. Please try again.';
  }
  if (has('email_not_confirmed') || has('email not confirmed')) {
    return 'Please confirm your email first. Check your inbox for the link.';
  }
  if (has('user_already_exists') ||
      has('already registered') ||
      has('already been registered')) {
    return 'An account with this email already exists. Try logging in.';
  }
  if (has('weak_password') || has('password should be at least')) {
    return 'Choose a stronger password (at least 6 characters).';
  }
  if (has('rate_limit') ||
      has('rate limit') ||
      has('too many requests') ||
      has('statuscode: 429')) {
    return 'Too many tries. Please wait a minute and try again.';
  }
  if (has('socketexception') ||
      has('failed host lookup') ||
      has('clientexception') ||
      has('no internet') ||
      has('timeoutexception') ||
      has('network')) {
    return 'No internet connection. Check it and try again.';
  }
  // Our own errors carry a sentence already: show that, without the class.
  const prefix = 'Exception: ';
  if (text.startsWith(prefix) && !has('(')) {
    return text.substring(prefix.length);
  }
  return 'Something went wrong. Please try again.';
}
