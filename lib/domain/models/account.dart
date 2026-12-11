/// A signed-in user.
class Account {
  const Account({required this.name, required this.email});

  final String name;
  final String email;

  /// The name other people see. An account without a name is named after its
  /// email, which should not be shown to others.
  String get publicName => name == email.split('@').first ? 'Traveler' : name;
}
