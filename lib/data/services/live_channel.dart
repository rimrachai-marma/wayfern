/// An open live connection to one topic. Nothing sent over it is saved.
abstract class LiveChannel {
  /// Whether others see the current user as here.
  void setOnline(bool online);

  /// Tells the others that this person started or stopped typing.
  void sendTyping(Map<String, dynamic> event);

  Future<void> close();
}
