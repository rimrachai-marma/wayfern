import 'package:wayfern/domain/models/live_state.dart';

/// Who is online and who is typing.
abstract class LiveRepository {
  /// The current user's id, as it appears in [LiveState.online].
  String get myId;

  /// Joins [topic] and shows the current user as there.
  LiveRoom join(String topic);
}

abstract class LiveRoom {
  /// The latest picture, sent again after every change.
  Stream<LiveState> get states;

  void setOnline(bool online);

  /// Safe to call on every key press.
  void setTyping(bool typing, {required String name});

  Future<void> close();
}
