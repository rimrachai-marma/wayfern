import 'package:wayfern/data/repositories/live/live_repository.dart';
import 'package:wayfern/domain/models/live_state.dart';

/// Demo mode: there is no one else to be online or typing.
class LiveRepositoryLocal implements LiveRepository {
  @override
  String get myId => 'me';

  @override
  LiveRoom join(String topic) => _EmptyRoom();
}

class _EmptyRoom implements LiveRoom {
  @override
  Stream<LiveState> get states => const Stream.empty();

  @override
  void setOnline(bool online) {}

  @override
  void setTyping(bool typing, {required String name}) {}

  @override
  Future<void> close() async {}
}
