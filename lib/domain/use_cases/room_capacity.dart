/// The most guests one room takes when nothing else is set.
const defaultGuestsPerRoom = 2;

/// How many rooms [guests] need when a room holds at most [perRoom] people.
int roomsNeeded(int guests, int perRoom) {
  final size = perRoom < 1 ? 1 : perRoom;
  final rooms = (guests + size - 1) ~/ size;
  return rooms < 1 ? 1 : rooms;
}
