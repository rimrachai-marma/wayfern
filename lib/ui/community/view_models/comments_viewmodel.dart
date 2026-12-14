import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/domain/models/post.dart';
import 'package:wayfern/ui/community/view_models/community_viewmodel.dart';

/// The comments on one post, by post id.
final commentsViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<CommentsViewModel, List<Comment>, String>(
      CommentsViewModel.new,
      retry: (_, _) => null,
    );

class CommentsViewModel extends AsyncNotifier<List<Comment>> {
  CommentsViewModel(this.postId);

  final String postId;

  @override
  Future<List<Comment>> build() =>
      ref.watch(communityRepositoryProvider).comments(postId);

  /// A reply when [parentId] is given. Returns false when it could not be
  /// sent.
  Future<bool> add(String text, {String? parentId}) {
    final account = ref.read(authRepositoryProvider).account;
    final repository = ref.read(communityRepositoryProvider);
    return _change(
      () => repository.addComment(
        postId,
        author: account?.publicName ?? 'Guest traveler',
        text: text.trim(),
        parentId: parentId,
      ),
    );
  }

  Future<bool> delete(Comment comment) {
    final repository = ref.read(communityRepositoryProvider);
    return _change(() => repository.deleteComment(comment));
  }

  Future<bool> _change(Future<void> Function() change) async {
    try {
      await change();
    } on Exception {
      return false;
    }
    if (ref.mounted) {
      ref.invalidateSelf();
      // The feed shows how many comments each post has.
      unawaited(ref.read(communityViewModelProvider.notifier).reload());
    }
    return true;
  }
}
