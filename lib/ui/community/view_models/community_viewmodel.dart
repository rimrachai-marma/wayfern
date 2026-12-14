import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/community/community_repository.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/data/services/service_providers.dart';
import 'package:wayfern/domain/models/post.dart';

/// Posting, liking and commenting need an account, except in demo mode.
final canPostProvider = Provider.autoDispose<bool>((ref) {
  final account = ref.watch(authRepositoryProvider).account;
  return account != null || ref.read(authRepositoryProvider.notifier).isDemo;
});

/// The feed: loading, the pages loaded so far, or error. No automatic retry: the screen offers a
/// button instead.
final communityViewModelProvider =
    AsyncNotifierProvider.autoDispose<CommunityViewModel, PostPage>(
      CommunityViewModel.new,
      retry: (_, _) => null,
    );

class CommunityViewModel extends AsyncNotifier<PostPage> {
  /// Goes up when the feed is loaded afresh, so a page still on its way for
  /// the old list is thrown away.
  var _generation = 0;

  @override
  Future<PostPage> build() {
    _generation++;
    // Loads again after logging in or out, so "mine" and "liked" are right.
    ref.watch(authRepositoryProvider.select((auth) => auth.account?.email));
    return ref.watch(communityRepositoryProvider).posts();
  }

  /// Adds the next, older page. Returns false when it could not be loaded.
  Future<bool> loadMore() async {
    final page = state.value;
    if (page == null || page.next == null || page.loadingMore) return true;
    final generation = _generation;
    state = AsyncData(page.copyWith(loadingMore: true));
    PostPage? older;
    try {
      older = await ref
          .read(communityRepositoryProvider)
          .posts(after: page.next);
    } on Exception {
      // The button stays, so it can be tried again.
    }
    if (!ref.mounted || generation != _generation) return true;
    // The list as it is now: a like may have changed it meanwhile.
    final current = state.value!;
    if (older == null) {
      state = AsyncData(current.copyWith(loadingMore: false));
      return false;
    }
    final shown = {for (final post in current.posts) post.id};
    state = AsyncData(
      PostPage([
        ...current.posts,
        ...older.posts.where((post) => !shown.contains(post.id)),
      ], next: older.next),
    );
    return true;
  }

  /// Loads what is on screen again, after something in it changed. The older
  /// pages the user has opened stay open.
  Future<void> reload() async {
    final shown = state.value?.posts.length ?? 0;
    final generation = ++_generation;
    try {
      final page = await ref
          .read(communityRepositoryProvider)
          .posts(
            limit: shown > CommunityRepository.pageSize
                ? shown
                : CommunityRepository.pageSize,
          );
      if (ref.mounted && generation == _generation) state = AsyncData(page);
    } on Exception {
      // The change is saved. Pulling down shows it later.
    }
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

  /// Changes an own post, where it is in the feed: its text, and its photos,
  /// which become [keptPhotos] followed by [newPhotos]. Returns false when it
  /// could not be saved.
  Future<bool> edit(
    Post post, {
    required String text,
    required List<PostPhoto> keptPhotos,
    List<PickedPhoto> newPhotos = const [],
  }) async {
    final changed = text.trim();
    final samePhotos =
        newPhotos.isEmpty && keptPhotos.length == post.photos.length;
    if (changed.isEmpty || (changed == post.text && samePhotos)) return true;
    try {
      await ref
          .read(communityRepositoryProvider)
          .editPost(
            post,
            text: changed,
            keptPhotos: keptPhotos,
            newPhotos: newPhotos,
          );
    } on Exception {
      return false;
    }
    if (!ref.mounted) return true;
    // The post as it is now: a like may have changed it meanwhile.
    for (final current in state.value?.posts ?? const <Post>[]) {
      if (current.id == post.id) {
        _replace(
          current.copyWith(text: changed, photos: keptPhotos, isEdited: true),
        );
      }
    }
    // New photos get their addresses from the server.
    if (newPhotos.isNotEmpty) await reload();
    return true;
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
    final page = state.value;
    if (page == null) return;
    state = AsyncData(
      page.copyWith(
        posts: [for (final p in page.posts) p.id == post.id ? post : p],
      ),
    );
  }

  Future<bool> _change(Future<void> Function() change) async {
    try {
      await change();
    } on Exception {
      return false;
    }
    if (ref.mounted) await reload();
    return true;
  }
}
