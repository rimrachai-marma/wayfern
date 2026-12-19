import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wayfern/data/services/live_channel.dart';
import 'package:wayfern/data/services/supabase_service.dart';
import 'package:wayfern/domain/models/message.dart';
import 'package:wayfern/domain/models/post.dart';
import 'package:wayfern/domain/models/user_location.dart';

/// Pretends to be the server, keeping its tables in memory.
class FakeSupabaseService extends Fake implements SupabaseService {
  final rows = <Map<String, dynamic>>[];
  final trips = <Map<String, dynamic>>[];
  final reviews = <Map<String, dynamic>>[];
  final favorites = <String>{};
  final destinations = <Map<String, dynamic>>[];
  final posts = <Map<String, dynamic>>[];
  final photos = <String>{};
  final messages = <Map<String, dynamic>>[];
  final _messageChanges = StreamController<void>.broadcast();

  /// Makes saving a post fail while uploads still work.
  bool rejectPosts = false;
  bool offline = false;
  User? _user;
  final _userChanges = StreamController<User?>.broadcast();

  /// True once the app has sent the user to Google's page.
  bool googleOpened = false;

  @override
  Stream<User?> get userChanges => _userChanges.stream;

  @override
  Future<void> signInWithGoogle() async => googleOpened = true;

  /// What happens when the browser sends the user back to the app.
  void finishGoogleSignIn(String email, {String? name}) {
    _user = User(
      id: 'id-of-$email',
      appMetadata: const {},
      userMetadata: {'full_name': ?name},
      aud: 'authenticated',
      email: email,
      createdAt: '2026-12-11T00:00:00Z',
    );
    _userChanges.add(_user);
  }

  @override
  User? get currentUser => _user;

  @override
  Future<void> signIn(String email, String password) async {
    _user = User(
      id: 'id-of-$email',
      appMetadata: const {},
      userMetadata: const {},
      aud: 'authenticated',
      email: email,
      createdAt: '2026-12-11T00:00:00Z',
    );
  }

  @override
  Future<void> signOut() async {
    _user = null;
    _userChanges.add(null);
  }

  @override
  Future<List<Map<String, dynamic>>> fetchBookings() async {
    _checkOnline();
    return [
      for (final row in rows) {...row},
    ];
  }

  @override
  Future<void> insertBooking(Map<String, dynamic> row) async {
    _checkOnline();
    rows.insert(0, {...row});
  }

  @override
  Future<void> cancelBooking(String id) async {
    _checkOnline();
    rows.firstWhere((row) => row['id'] == id)['cancelled'] = true;
  }

  @override
  Future<List<Map<String, dynamic>>> fetchTrips() async {
    _checkOnline();
    return [
      for (final row in trips) {...row},
    ];
  }

  @override
  Future<void> upsertTrip(Map<String, dynamic> row) async {
    _checkOnline();
    final index = trips.indexWhere((t) => t['id'] == row['id']);
    if (index < 0) {
      trips.insert(0, {...row});
    } else {
      trips[index] = {...row};
    }
  }

  @override
  Future<void> deleteTrip(String id) async {
    _checkOnline();
    trips.removeWhere((t) => t['id'] == id);
  }

  @override
  Future<List<Map<String, dynamic>>> fetchReviews() async {
    _checkOnline();
    return [
      for (final row in reviews) {...row},
    ];
  }

  @override
  Future<void> upsertReview(Map<String, dynamic> row) async {
    _checkOnline();
    reviews
      ..removeWhere((r) => _isMine(r, row['destination_id'] as String))
      ..insert(0, {...row, 'user_id': _user!.id});
  }

  @override
  Future<void> deleteReview(String destinationId) async {
    _checkOnline();
    reviews.removeWhere((r) => _isMine(r, destinationId));
  }

  bool _isMine(Map<String, dynamic> row, String destinationId) =>
      row['user_id'] == _user?.id && row['destination_id'] == destinationId;

  @override
  Future<List<Map<String, dynamic>>> fetchFavorites() async {
    _checkOnline();
    return [
      for (final id in favorites) {'destination_id': id},
    ];
  }

  @override
  Future<void> addFavorite(String destinationId) async {
    _checkOnline();
    favorites.add(destinationId);
  }

  @override
  Future<void> removeFavorite(String destinationId) async {
    _checkOnline();
    favorites.remove(destinationId);
  }

  /// Rows of the destination_images table, already in display order.
  final destinationImages = <Map<String, dynamic>>[];

  @override
  Future<List<Map<String, dynamic>>> fetchDestinationImages() async {
    _checkOnline();
    return [
      for (final row in destinationImages) {...row},
    ];
  }

  /// Rows of the offers table. A country offer carries the joined country
  /// as `countries: {name: ...}`.
  final offers = <Map<String, dynamic>>[];

  @override
  Future<List<Map<String, dynamic>>> fetchOffers() async {
    _checkOnline();
    return [
      for (final row in offers) {...row},
    ];
  }

  /// Rows of the listings table, already in display order.
  final listings = <Map<String, dynamic>>[];

  @override
  Future<List<Map<String, dynamic>>> fetchListings() async {
    _checkOnline();
    return [
      for (final row in listings) {...row},
    ];
  }

  /// Rows of the categories table, already in display order.
  final categories = <Map<String, dynamic>>[];

  @override
  Future<List<Map<String, dynamic>>> fetchCategories() async {
    _checkOnline();
    return [
      for (final row in categories) {...row},
    ];
  }

  /// Rows of the countries table, already in display order.
  final countries = <Map<String, dynamic>>[];

  @override
  Future<List<Map<String, dynamic>>> fetchCountries() async {
    _checkOnline();
    return [
      for (final row in countries) {...row},
    ];
  }

  /// Rows as the search function returns them, already in order.
  final searchRows = <Map<String, dynamic>>[];

  /// What the last search asked for.
  Map<String, Object?> lastSearch = const {};

  /// The extra things the last search asked for: where from, the places
  /// looked at, and whether only reviewed places count.
  Map<String, Object?> lastSearchExtras = const {};

  @override
  Future<List<Map<String, dynamic>>> searchDestinations({
    required String text,
    required String category,
    required String sort,
    required int limit,
    required int offset,
    double? maxPrice,
    UserLocation? from,
    List<String> viewed = const [],
    bool onlyReviewed = false,
  }) async {
    _checkOnline();
    lastSearch = {
      'text': text,
      'category': category,
      'sort': sort,
      'maxPrice': maxPrice,
    };
    lastSearchExtras = {
      'from': from?.label,
      'viewed': viewed,
      'onlyReviewed': onlyReviewed,
    };
    return [
      for (final row in searchRows.skip(offset).take(limit)) {...row},
    ];
  }

  /// Destination cards as the database view returns them.
  final cards = <Map<String, dynamic>>[];

  @override
  Future<List<Map<String, dynamic>>> fetchDestinationCards() async {
    _checkOnline();
    return [
      for (final row in cards) {...row},
    ];
  }

  @override
  Future<List<Map<String, dynamic>>> fetchDestinationCardsByIds(
    List<String> ids,
  ) async {
    _checkOnline();
    return [
      for (final row in cards.where((row) => ids.contains(row['id']))) {...row},
    ];
  }

  @override
  Future<List<Map<String, dynamic>>> fetchDestinationCard(String id) async {
    _checkOnline();
    return [
      for (final row in cards.where((row) => row['id'] == id)) {...row},
    ];
  }

  @override
  Future<List<Map<String, dynamic>>> fetchDestinations() async {
    _checkOnline();
    return [
      for (final row in destinations) {...row},
    ];
  }

  @override
  Future<List<Map<String, dynamic>>> fetchPosts({
    required int limit,
    PostCursor? after,
  }) async {
    _checkOnline();
    // Newest first, and by id when two were made at the same moment.
    int compare(String date, String id, String otherDate, String otherId) {
      final byDate = date.compareTo(otherDate);
      return byDate != 0 ? byDate : id.compareTo(otherId);
    }

    final sorted = [...posts]
      ..sort(
        (a, b) => compare(
          b['created_at'] as String,
          b['id'] as String,
          a['created_at'] as String,
          a['id'] as String,
        ),
      );
    return [
      for (final row
          in sorted
              .where(
                (row) =>
                    after == null ||
                    compare(
                          row['created_at'] as String,
                          row['id'] as String,
                          after.createdAt,
                          after.id,
                        ) <
                        0,
              )
              .take(limit))
        {...row},
    ];
  }

  @override
  Future<String> insertPost(Map<String, dynamic> row) async {
    _checkOnline();
    if (rejectPosts) throw Exception('Refused');
    final id = 'post-${posts.length}';
    posts.insert(0, {
      ...row,
      'id': id,
      'user_id': _user!.id,
      'created_at': '2026-12-11T10:00:00Z',
      'post_likes': <Map<String, dynamic>>[],
      'post_comments': [
        {'count': 0},
      ],
      'post_images': <Map<String, dynamic>>[],
    });
    return id;
  }

  /// Makes saving a post's photo rows fail while the post itself saves.
  bool rejectPostImages = false;

  @override
  Future<void> insertPostImages(List<Map<String, dynamic>> rows) async {
    _checkOnline();
    if (rejectPostImages) throw Exception('Refused');
    for (final row in rows) {
      (posts.firstWhere((p) => p['id'] == row['post_id'])['post_images']
              as List<Map<String, dynamic>>)
          .add({'path': row['path'], 'sort_order': row['sort_order']});
    }
  }

  /// Who reported which post: {post_id, user_id, reason}.
  final reports = <Map<String, dynamic>>[];

  @override
  Future<Set<String>> fetchReportedPostIds() async {
    _checkOnline();
    return {
      for (final report in reports)
        if (report['user_id'] == _user!.id) report['post_id'] as String,
    };
  }

  @override
  Future<void> reportPost(String postId, String reason) async {
    _checkOnline();
    reports.add({'post_id': postId, 'user_id': _user!.id, 'reason': reason});
  }

  @override
  Future<void> editPost(String id, String body, List<String> paths) async {
    _checkOnline();
    final row = posts.firstWhere(
      (row) => row['id'] == id && row['user_id'] == _user?.id,
      orElse: () => throw Exception('The post was not changed'),
    );
    row['body'] = body;
    row['post_images'] = <Map<String, dynamic>>[
      for (final (index, path) in paths.indexed)
        {'path': path, 'sort_order': index},
    ];
    row['edited_at'] = '2026-12-12T10:00:00Z';
  }

  @override
  Future<void> deletePost(String id) async {
    _checkOnline();
    posts.removeWhere((row) => row['id'] == id);
  }

  @override
  Future<String> uploadPhoto(PickedPhoto photo) async {
    _checkOnline();
    final tag = photo.shape == null ? '' : '_${photo.shape!.tag}';
    final path = '${_user!.id}/photo-${photos.length}$tag.jpeg';
    photos.add(path);
    return path;
  }

  @override
  String photoUrl(String path) => 'https://example.com/$path';

  @override
  Future<void> deletePhoto(String path) async {
    _checkOnline();
    photos.remove(path);
  }

  @override
  Future<void> addLike(String postId) async {
    _checkOnline();
    (posts.firstWhere((row) => row['id'] == postId)['post_likes']
            as List<Map<String, dynamic>>)
        .add({'user_id': _user!.id});
  }

  @override
  Stream<List<Map<String, dynamic>>> watchMessages(
    String destinationId, {
    required int limit,
  }) => Stream.multi((out) {
    void emit() => out.add(_room(destinationId).take(limit).toList());
    emit();
    final subscription = _messageChanges.stream.listen((_) => emit());
    out.onCancel = subscription.cancel;
  });

  @override
  Future<List<Map<String, dynamic>>> fetchOlderMessages(
    String destinationId, {
    required MessageCursor before,
    required int limit,
  }) async {
    _checkOnline();
    final room = _room(destinationId);
    final index = room.indexWhere((row) => row['id'] == before.id);
    return room
        .skip(index < 0 ? room.length : index + 1)
        .where((row) => row['deleted'] != true)
        .take(limit)
        .toList();
  }

  /// A room's rows, newest first: that is the order [messages] is kept in.
  List<Map<String, dynamic>> _room(String destinationId) => [
    for (final row in messages)
      if (row['destination_id'] == destinationId) {...row},
  ];

  @override
  Future<void> insertMessage(Map<String, dynamic> row) async {
    _checkOnline();
    messages.insert(0, {
      ...row,
      'id': 'message-${messages.length}',
      'user_id': _user!.id,
      'deleted': false,
      'created_at': '2026-12-11T10:00:00Z',
    });
    _messageChanges.add(null);
  }

  @override
  Future<void> deleteMessage(String id) async {
    _checkOnline();
    messages.firstWhere((row) => row['id'] == id)['deleted'] = true;
    _messageChanges.add(null);
  }

  /// Private messages: {id, sender_id, recipient_id, names, body, created_at}.
  final directMessages = <Map<String, dynamic>>[];

  /// The live channels that are open, by topic.
  final liveChannels = <String, FakeLiveChannel>{};

  @override
  LiveChannel openLiveChannel(
    String topic, {
    required String userId,
    required void Function(Set<String> ids) onOnline,
    required void Function(Map<String, dynamic> event) onTyping,
  }) => liveChannels[topic] = FakeLiveChannel(onOnline, onTyping);

  @override
  Future<void> markMessagesSeen(String partnerId) async {
    for (final row in directMessages) {
      if (row['recipient_id'] == _user?.id && row['sender_id'] == partnerId) {
        row['read_at'] ??= '2026-12-14T00:00:00Z';
      }
    }
  }

  @override
  Future<void> markMessagesDelivered() async {
    for (final row in directMessages) {
      if (row['recipient_id'] == _user?.id) {
        row['delivered_at'] ??= '2026-12-14T00:00:00Z';
      }
    }
  }

  /// Messages the app asked the server to send an alert about.
  final pushRequests = <String>[];

  /// Phone addresses saved for alerts.
  final deviceTokens = <String>{};

  @override
  Future<void> sendPush(String messageId) async => pushRequests.add(messageId);

  /// Comments saved: {id, post_id, author, body}.
  final comments = <Map<String, dynamic>>[];

  /// Comments the app asked the server to send an alert about.
  final commentPushRequests = <String>[];

  @override
  Future<String> insertComment(Map<String, dynamic> row) async {
    _checkOnline();
    final id = 'comment-${comments.length}';
    comments.add({
      ...row,
      'id': id,
      'user_id': _user?.id,
      // Each one a minute after the one before, so the order is clear.
      'created_at': DateTime.utc(
        2026,
        12,
        11,
        10,
        comments.length,
      ).toIso8601String(),
    });
    return id;
  }

  @override
  Future<List<Map<String, dynamic>>> fetchComments(String postId) async {
    _checkOnline();
    return [
      for (final row in comments)
        if (row['post_id'] == postId) {...row},
    ];
  }

  @override
  Future<void> sendCommentPush(String commentId) async =>
      commentPushRequests.add(commentId);

  @override
  Future<void> registerDevice(String token) async => deviceTokens.add(token);

  @override
  Future<void> unregisterDevice(String token) async =>
      deviceTokens.remove(token);
  final _directChanges = StreamController<void>.broadcast();

  /// The signed-in user's notifications, newest first, as the table holds them.
  final notifications = <Map<String, dynamic>>[];
  final _notificationChanges = StreamController<void>.broadcast();

  /// What the database does when something happens for the user.
  void addNotification(Map<String, dynamic> row) {
    notifications.insert(0, <String, dynamic>{
      'is_read': false,
      'body': '',
      'data': <String, dynamic>{},
      ...row,
    });
    _notificationChanges.add(null);
  }

  @override
  Stream<List<Map<String, dynamic>>> watchNotifications({required int limit}) =>
      Stream.multi((out) {
        void emit() => out.add([
          for (final row in notifications.take(limit)) {...row},
        ]);
        emit();
        final subscription = _notificationChanges.stream.listen((_) => emit());
        out.onCancel = subscription.cancel;
      });

  @override
  Future<void> markNotificationRead(String id) async {
    _checkOnline();
    for (final row in notifications.where((row) => row['id'] == id)) {
      row['is_read'] = true;
    }
    _notificationChanges.add(null);
  }

  @override
  Future<void> markAllNotificationsRead() async {
    _checkOnline();
    for (final row in notifications) {
      row['is_read'] = true;
    }
    _notificationChanges.add(null);
  }

  @override
  Future<void> deleteNotification(String id) async {
    _checkOnline();
    notifications.removeWhere((row) => row['id'] == id);
    _notificationChanges.add(null);
  }

  @override
  Stream<List<Map<String, dynamic>>> watchDirectMessages({
    required int limit,
  }) => Stream.multi((out) {
    void emit() => out.add(_myDirectMessages().take(limit).toList());
    emit();
    final subscription = _directChanges.stream.listen((_) => emit());
    out.onCancel = subscription.cancel;
  });

  @override
  Future<List<Map<String, dynamic>>> fetchOlderDirectMessages({
    required MessageCursor before,
    required int limit,
    String? partnerId,
  }) async {
    _checkOnline();
    final mine = _myDirectMessages();
    final index = mine.indexWhere((row) => row['id'] == before.id);
    return mine
        .skip(index < 0 ? mine.length : index + 1)
        .where(
          (row) =>
              partnerId == null ||
              row['sender_id'] == partnerId ||
              row['recipient_id'] == partnerId,
        )
        .take(limit)
        .toList();
  }

  /// Like the real server, only the signed-in user's own messages. Kept newest
  /// first.
  List<Map<String, dynamic>> _myDirectMessages() => [
    for (final row in directMessages)
      if (row['sender_id'] == _user?.id || row['recipient_id'] == _user?.id)
        {...row},
  ];

  /// Private message photos in storage, by path.
  final messagePhotos = <String>[];

  /// Makes the next private message fail to save, to test clean-up.
  bool rejectDirectMessages = false;

  @override
  Future<String> uploadMessagePhoto(PickedPhoto photo) async {
    _checkOnline();
    final path = '${_user!.id}/message-${messagePhotos.length}.jpeg';
    messagePhotos.add(path);
    return path;
  }

  @override
  Future<String> messagePhotoUrl(String path) async =>
      'https://example.com/private/$path?token=abc';

  @override
  Future<void> deleteMessagePhoto(String path) async =>
      messagePhotos.remove(path);

  @override
  Future<String> insertDirectMessage(Map<String, dynamic> row) async {
    _checkOnline();
    if (rejectDirectMessages) throw Exception('Refused');
    directMessages.insert(0, {
      ...row,
      'id': 'direct-${directMessages.length}',
      'sender_id': _user!.id,
      'created_at': '2026-12-11T10:00:00Z',
    });
    _directChanges.add(null);
    return directMessages.first['id'] as String;
  }

  void _checkOnline() {
    if (offline) throw Exception('No internet');
  }
}

class FakeLiveChannel implements LiveChannel {
  FakeLiveChannel(this.hearOnline, this.hearTyping);

  /// Pretend the server reports these people, or passes on a typing event.
  final void Function(Set<String> ids) hearOnline;
  final void Function(Map<String, dynamic> event) hearTyping;

  final sent = <Map<String, dynamic>>[];
  bool online = true;
  bool closed = false;

  @override
  void setOnline(bool value) => online = value;

  @override
  void sendTyping(Map<String, dynamic> event) => sent.add(event);

  @override
  Future<void> close() async => closed = true;
}
