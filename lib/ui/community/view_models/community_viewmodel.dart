import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/data/services/service_providers.dart';
import 'package:wayfern/domain/models/post.dart';

/// Posting, liking and commenting need an account, except in demo mode.
final canPostProvider = Provider.autoDispose<bool>((ref) {
  final account = ref.watch(authRepositoryProvider).account;
  return account != null || ref.read(authRepositoryProvider.notifier).isDemo;
});

/// The feed: loading, posts or error. No automatic retry: the screen offers a
/// button instead.
final communityViewModelProvider =
    AsyncNotifierProvider.autoDispose<CommunityViewModel, List<Post>>(
      CommunityViewModel.new,
      retry: (_, _) => null,
    );

class CommunityViewModel extends AsyncNotifier<List<Post>> {
  @override
  Future<List<Post>> build() {
    // Loads again after logging in or out, so "mine" and "liked" are right.
    ref.watch(authRepositoryProvider.select((auth) => auth.account?.email));
    return ref.watch(communityRepositoryProvider).posts();
  }

  /// Photos from the device, at most [limit] at once.
  Future<List<PickedPhoto>> pickPhotos({required int limit}) =>
      ref.read(photoPickerServiceProvider).pickMany(limit: limit);

  /// Returns false when the post could not be sent.
  Future<bool> create(String text, List<PickedPhoto> photos) {
    final account = ref.read(authRepositoryProvider).account;
    final repository = ref.read(communityRepositoryProvider);
    return _change(
      () => repository.createPost(
        author: account?.publicName ?? 'Guest traveler',
        text: text.trim(),
        photos: photos,
      ),
    );
  }

  Future<bool> delete(Post post) {
    final repository = ref.read(communityRepositoryProvider);
    return _change(() => repository.deletePost(post));
  }

  /// Reports the post. It then disappears from this user's feed.
  Future<bool> report(Post post, String reason) {
    final repository = ref.read(communityRepositoryProvider);
    return _change(() => repository.reportPost(post, reason: reason));
  }

  /// The heart changes at once, and changes back if saving fails.
  Future<bool> toggleLike(Post post) async {
    final liked = !post.liked;
    _replace(post.copyWith(liked: liked, likes: post.likes + (liked ? 1 : -1)));
    try {
      await ref
          .read(communityRepositoryProvider)
          .setLike(post.id, liked: liked);
      return true;
    } on Exception {
      if (ref.mounted) _replace(post);
      return false;
    }
  }

  void _replace(Post post) {
    final posts = state.value;
    if (posts == null) return;
    state = AsyncData([for (final p in posts) p.id == post.id ? post : p]);
  }

  Future<bool> _change(Future<void> Function() change) async {
    try {
      await change();
    } on Exception {
      return false;
    }
    if (ref.mounted) ref.invalidateSelf();
    return true;
  }
}
