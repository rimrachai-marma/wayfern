import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Goes up when destinations were fetched again after the first load, so what
/// watches them draws the new numbers.
final destinationRevisionProvider = NotifierProvider<DestinationRevision, int>(
  DestinationRevision.new,
);

class DestinationRevision extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}
