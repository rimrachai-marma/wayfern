import 'package:material_ui/material_ui.dart';
import 'package:wayfern/ui/core/ui/photo.dart';

/// Makes a destination's cover photo grow from a card into the details screen,
/// and shrink back when it closes.
///
/// The same place can be on screen twice (two home lists), and two heroes may
/// not share a tag. So only one card at a time has its hero switched on: the
/// last one that was tapped, which [claim] makes. The details screen passes no
/// owner, so its end always takes part.
class DestinationPhotoHero extends StatelessWidget {
  const DestinationPhotoHero({
    required this.id,
    required this.url,
    required this.child,
    this.owner,
    super.key,
  });

  final String id;
  final String url;
  final Widget child;

  /// The card this photo is on. Null on the details screen.
  final Object? owner;

  static String tag(String id) => 'destination-photo-$id';

  /// The photo while it flies, the same on both ends.
  static const flightKey = ValueKey('destination-photo-flight');

  static final _owner = ValueNotifier<Object?>(null);

  /// Called by a card as it opens the details screen. The photo stays switched
  /// on until another card is tapped, so it is still there for the way back.
  static void claim(Object owner) => _owner.value = owner;

  @override
  Widget build(BuildContext context) {
    final hero = Hero(
      tag: tag(id),
      // Only the photo flies: not the counter, dots or buttons on top of it.
      flightShuttleBuilder: (_, _, _, _, _) => Photo(url, key: flightKey),
      child: child,
    );
    final owner = this.owner;
    if (owner == null) return hero;
    return ValueListenableBuilder<Object?>(
      valueListenable: _owner,
      child: hero,
      builder: (_, current, hero) =>
          HeroMode(enabled: current == owner, child: hero!),
    );
  }
}
