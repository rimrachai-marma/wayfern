import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/data/services/service_providers.dart';

final splashViewModelProvider =
    NotifierProvider.autoDispose<SplashViewModel, void>(SplashViewModel.new);

class SplashViewModel extends Notifier<void> {
  /// Long enough for the logo animation to finish.
  static const minimumDuration = Duration(milliseconds: 2200);

  @override
  void build() {}

  Future<void> load() => Future.wait([
    ref.read(authRepositoryProvider.notifier).restore(),
    ref.read(destinationRepositoryProvider).load(),
    ref.read(countryRepositoryProvider).load(),
    ref.read(categoryRepositoryProvider).load(),
    ref.read(listingRepositoryProvider).load(),
    ref.read(offerRepositoryProvider).load(),
    // With the database, the photos come with each destination.
    if (ref.read(supabaseServiceProvider) == null)
      ref.read(destinationImageRepositoryProvider).load(),
    Future<void>.delayed(minimumDuration),
  ]);
}
