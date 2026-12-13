import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';

final profileViewModelProvider =
    NotifierProvider.autoDispose<ProfileViewModel, ProfileState>(
      ProfileViewModel.new,
    );

typedef ProfileState = ({
  String name,
  String email,
  bool isGuest,
  int favoriteCount,
  int tripCount,
  int bookingCount,
});

class ProfileViewModel extends Notifier<ProfileState> {
  @override
  ProfileState build() {
    final auth = ref.watch(authRepositoryProvider);
    return (
      name: auth.account?.name ?? 'Guest traveler',
      email: auth.account?.email ?? 'Not signed in',
      isGuest: auth.isGuest,
      favoriteCount: ref.watch(favoriteRepositoryProvider).length,
      tripCount: ref.watch(tripRepositoryProvider).length,
      bookingCount: ref.watch(bookingRepositoryProvider).length,
    );
  }

  Future<void> signOut() => ref.read(authRepositoryProvider.notifier).signOut();
}
