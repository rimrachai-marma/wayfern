/// What is happening right now in one chat, or across the app.
class LiveState {
  const LiveState({this.online = const {}, this.typing = const {}});

  /// Ids of the people connected to it.
  final Set<String> online;

  /// Who is typing, as id to name. Never includes the current user.
  final Map<String, String> typing;
}

/// The names of the live connections. Supabase decides who may join each one
/// by its name (see supabase/live_chat.sql).
abstract final class LiveTopics {
  /// Everyone who has the app open.
  static const online = 'online';

  /// A destination's chat room.
  static String room(String destinationId) => 'room:$destinationId';

  /// A private conversation. Both people get the same name.
  static String direct(String a, String b) =>
      'dm:${([a, b]..sort()).join(':')}';
}
