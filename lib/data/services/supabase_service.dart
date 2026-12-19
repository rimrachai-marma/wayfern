import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wayfern/config/environment.dart';
import 'package:wayfern/data/services/destination_row.dart';
import 'package:wayfern/data/services/live_channel.dart';
import 'package:wayfern/domain/models/message.dart';
import 'package:wayfern/domain/models/post.dart';
import 'package:wayfern/domain/models/user_location.dart';

/// Thin wrapper around the Supabase client.
class SupabaseService {
  SupabaseService._(this._client);

  /// Returns null when Supabase is not configured or cannot start, in which
  /// case the app runs in demo mode.
  static Future<SupabaseService?> tryInitialize() async {
    if (!Environment.hasSupabase) return null;
    try {
      final supabase = await Supabase.initialize(
        url: Environment.supabaseUrl,
        publishableKey: Environment.supabaseAnonKey,
      );
      return SupabaseService._(supabase.client);
    } on Exception catch (error) {
      debugPrint('Supabase unavailable, using demo mode: $error');
      return null;
    }
  }

  final SupabaseClient _client;

  User? get currentUser => _client.auth.currentUser;

  Future<void> signIn(String email, String password) =>
      _client.auth.signInWithPassword(email: email, password: password);

  Future<AuthResponse> signUp(
    String email,
    String password,
    Map<String, dynamic> data,
  ) => _client.auth.signUp(email: email, password: password, data: data);

  Future<void> resetPassword(String email) =>
      _client.auth.resetPasswordForEmail(email);

  /// Opens Google's sign-in page in the browser. Supabase sends the user back
  /// to the app afterwards: to this same web address on the web, or through
  /// the `io.supabase.wayfern` link on a phone (set up in the Android manifest
  /// and iOS Info.plist). The session then arrives through [userChanges].
  Future<void> signInWithGoogle() => _client.auth.signInWithOAuth(
    OAuthProvider.google,
    redirectTo: kIsWeb
        ? Uri.base.origin
        : 'io.supabase.wayfern://login-callback/',
  );

  /// The signed-in user, sent again whenever someone signs in or out. Needed
  /// because Google sign-in finishes outside the app, in a browser.
  Stream<User?> get userChanges =>
      _client.auth.onAuthStateChange.map((change) => change.session?.user);

  Future<void> signOut() => _client.auth.signOut();

  Future<List<Map<String, dynamic>>> fetchDestinations() =>
      _client.from('destinations').select(destinationSelect);

  /// Every destination as the `destination_cards` view has it: with its rating,
  /// review count, "from" price, best offer and photos already worked out.
  Future<List<Map<String, dynamic>>> fetchDestinationCards() =>
      _client.from('destination_cards').select();

  /// The cards of these destinations only.
  Future<List<Map<String, dynamic>>> fetchDestinationCardsByIds(
    List<String> ids,
  ) => _client.from('destination_cards').select().inFilter('id', ids);

  /// One destination's card, as a list that is empty when it does not exist.
  Future<List<Map<String, dynamic>>> fetchDestinationCard(String id) =>
      _client.from('destination_cards').select().eq('id', id);

  /// One page of the destinations that match, filtered and sorted by the
  /// database. [sort] is "popularity", "rating", "price", "distance" or
  /// "recommended". The last two need [from], and "recommended" also looks at
  /// the ids in [viewed] (most recent first).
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
  }) => _client.rpc<List<Map<String, dynamic>>>(
    'search_destinations',
    params: {
      'q': text,
      'category_name': category,
      'max_price': maxPrice,
      'sort': sort,
      'from_lat': from?.lat,
      'from_lng': from?.lng,
      'viewed': viewed,
      'only_reviewed': onlyReviewed,
      'page_size': limit,
      'page_offset': offset,
    },
  );

  /// The photos of every destination, cover first within each.
  Future<List<Map<String, dynamic>>> fetchDestinationImages() => _client
      .from('destination_images')
      .select()
      .eq('is_visible', true)
      .order('sort_order', ascending: true)
      .order('id', ascending: true);

  /// The offers that are switched on, each with the name of its country.
  Future<List<Map<String, dynamic>>> fetchOffers() =>
      _client.from('offers').select('*, countries(name)').eq('is_active', true);

  /// Hotels, activities, packages and rides, in the order an admin chose.
  Future<List<Map<String, dynamic>>> fetchListings() => _client
      .from('listings')
      .select()
      .eq('is_visible', true)
      .order('sort_order', ascending: true)
      .order('name', ascending: true);

  /// The category chips an admin wants shown, in their chosen order.
  Future<List<Map<String, dynamic>>> fetchCategories() => _client
      .from('categories')
      .select('name')
      .eq('is_visible', true)
      .order('sort_order', ascending: true)
      .order('name', ascending: true);

  /// The countries an admin wants shown, in their chosen order.
  Future<List<Map<String, dynamic>>> fetchCountries() => _client
      .from('countries')
      .select('name, image_url, sort_order')
      .eq('is_visible', true)
      .order('sort_order', ascending: true)
      .order('name', ascending: true);

  /// The logged-in user's bookings, newest first. Row level security in the
  /// database keeps other people's rows out.
  Future<List<Map<String, dynamic>>> fetchBookings() =>
      _client.from('bookings').select().order('created_at', ascending: false);

  Future<void> insertBooking(Map<String, dynamic> row) =>
      _client.from('bookings').insert(row);

  Future<void> cancelBooking(String id) =>
      _client.from('bookings').update({'cancelled': true}).eq('id', id);

  /// The logged-in user's trips, newest first.
  Future<List<Map<String, dynamic>>> fetchTrips() =>
      _client.from('trips').select().order('created_at', ascending: false);

  /// "Upsert" adds the row, or updates it if it is already there.
  Future<void> upsertTrip(Map<String, dynamic> row) =>
      _client.from('trips').upsert(row, onConflict: 'user_id,id');

  Future<void> deleteTrip(String id) =>
      _client.from('trips').delete().eq('id', id);

  /// The destinations the logged-in user has saved, oldest first.
  Future<List<Map<String, dynamic>>> fetchFavorites() =>
      _client.from('favorites').select().order('created_at', ascending: true);

  /// Does nothing if it is already saved.
  Future<void> addFavorite(String destinationId) => _client
      .from('favorites')
      .upsert(
        {'destination_id': destinationId},
        onConflict: 'user_id,destination_id',
        ignoreDuplicates: true,
      );

  Future<void> removeFavorite(String destinationId) =>
      _client.from('favorites').delete().eq('destination_id', destinationId);

  static const _photoBucket = 'post-photos';

  /// Up to [limit] posts, newest first, each with who liked it and how many
  /// comments it has. Supabase follows the foreign keys to fetch those in the
  /// same request.
  ///
  /// [after] is the last post of the page before. Asking for "older than that
  /// one" (cursor pagination) never repeats or skips a post when new ones
  /// arrive, as asking for "rows 20 to 40" would. The id settles the order of
  /// two posts made at the same moment.
  Future<List<Map<String, dynamic>>> fetchPosts({
    required int limit,
    PostCursor? after,
  }) {
    var query = _client
        .from('posts')
        .select(
          '*, post_likes(user_id), post_comments(count), '
          'post_images(path, sort_order)',
        );
    if (after != null) {
      final date = '"${after.createdAt}"';
      query = query.or(
        'created_at.lt.$date,and(created_at.eq.$date,id.lt.${after.id})',
      );
    }
    return query
        .order('created_at', ascending: false)
        .order('id', ascending: false)
        .limit(limit);
  }

  /// The posts this user has reported, so the feed can hide them.
  Future<Set<String>> fetchReportedPostIds() async {
    final rows = await _client
        .from('post_reports')
        .select('post_id')
        .eq('user_id', currentUser!.id);
    return {for (final row in rows) row['post_id'] as String};
  }

  Future<void> reportPost(String postId, String reason) => _client
      .from('post_reports')
      .insert({'post_id': postId, 'reason': reason});

  /// Saves the post and returns its id.
  Future<String> insertPost(Map<String, dynamic> row) async {
    final saved = await _client.from('posts').insert(row).select('id').single();
    return saved['id'] as String;
  }

  /// Rows are {post_id, path, sort_order}.
  Future<void> insertPostImages(List<Map<String, dynamic>> rows) =>
      _client.from('post_images').insert(rows);

  /// Changes an own post. [paths] are all the photos it should have, in order.
  /// The `edit_post` function in supabase/community.sql does it in one step.
  Future<void> editPost(String id, String body, List<String> paths) =>
      _client.rpc<void>(
        'edit_post',
        params: {'edited_post': id, 'new_body': body, 'photo_paths': paths},
      );

  Future<void> deletePost(String id) =>
      _client.from('posts').delete().eq('id', id);

  /// Uploads to the user's own folder and returns the file's path.
  Future<String> uploadPhoto(PickedPhoto photo) async {
    final extension = photo.contentType.split('/').last;
    final tag = photo.shape == null ? '' : '_${photo.shape!.tag}';
    final name = '${DateTime.now().microsecondsSinceEpoch}$tag.$extension';
    final path = '${currentUser!.id}/$name';
    await _client.storage
        .from(_photoBucket)
        .uploadBinary(
          path,
          photo.bytes,
          fileOptions: FileOptions(contentType: photo.contentType),
        );
    return path;
  }

  String photoUrl(String path) =>
      _client.storage.from(_photoBucket).getPublicUrl(path);

  Future<void> deletePhoto(String path) =>
      _client.storage.from(_photoBucket).remove([path]);

  /// Private message photos live in their own private bucket.
  static const _messagePhotoBucket = 'message-photos';

  /// Uploads to the user's own folder and returns the file's path.
  Future<String> uploadMessagePhoto(PickedPhoto photo) async {
    final extension = photo.contentType.split('/').last;
    final path =
        '${currentUser!.id}/${DateTime.now().microsecondsSinceEpoch}.$extension';
    await _client.storage
        .from(_messagePhotoBucket)
        .uploadBinary(
          path,
          photo.bytes,
          fileOptions: FileOptions(contentType: photo.contentType),
        );
    return path;
  }

  /// A link that works for an hour. The bucket is private, so the server only
  /// makes one for the person who sent the photo or received it.
  Future<String> messagePhotoUrl(String path) =>
      _client.storage.from(_messagePhotoBucket).createSignedUrl(path, 3600);

  Future<void> deleteMessagePhoto(String path) =>
      _client.storage.from(_messagePhotoBucket).remove([path]);

  Future<void> addLike(String postId) => _client
      .from('post_likes')
      .upsert(
        {'post_id': postId},
        onConflict: 'post_id,user_id',
        ignoreDuplicates: true,
      );

  /// Row level security limits this to the user's own like.
  Future<void> removeLike(String postId) => _client
      .from('post_likes')
      .delete()
      .eq('post_id', postId)
      .eq('user_id', currentUser!.id);

  Future<List<Map<String, dynamic>>> fetchComments(String postId) => _client
      .from('post_comments')
      .select()
      .eq('post_id', postId)
      .order('created_at', ascending: true);

  /// Saves the comment and returns its id.
  Future<String> insertComment(Map<String, dynamic> row) async {
    final saved = await _client
        .from('post_comments')
        .insert(row)
        .select('id')
        .single();
    return saved['id'] as String;
  }

  Future<void> deleteComment(String id) =>
      _client.from('post_comments').delete().eq('id', id);

  /// The room's latest [limit] messages, sent again whenever one is added or
  /// changed. The first answer is a normal query; after that Supabase pushes
  /// changes over a connection that stays open (a WebSocket).
  Stream<List<Map<String, dynamic>>> watchMessages(
    String destinationId, {
    required int limit,
  }) => _client
      .from('messages')
      .stream(primaryKey: ['id'])
      .eq('destination_id', destinationId)
      .order('created_at', ascending: false)
      .limit(limit);

  /// Up to [limit] messages older than [before], newest first. A plain query:
  /// history does not need to be live.
  Future<List<Map<String, dynamic>>> fetchOlderMessages(
    String destinationId, {
    required MessageCursor before,
    required int limit,
  }) {
    final date = '"${before.createdAt}"';
    return _client
        .from('messages')
        .select()
        .eq('destination_id', destinationId)
        .eq('deleted', false)
        .or('created_at.lt.$date,and(created_at.eq.$date,id.lt.${before.id})')
        .order('created_at', ascending: false)
        .order('id', ascending: false)
        .limit(limit);
  }

  Future<void> insertMessage(Map<String, dynamic> row) =>
      _client.from('messages').insert(row);

  /// Marks the message deleted and wipes its text.
  Future<void> deleteMessage(String id) => _client
      .from('messages')
      .update({'deleted': true, 'body': 'deleted'})
      .eq('id', id);

  /// Tells the server that every message sent to the user has arrived.
  Future<void> markMessagesDelivered() =>
      _client.rpc<void>('mark_messages_delivered');

  /// Tells the server the user has opened their conversation with [partnerId].
  Future<void> markMessagesSeen(String partnerId) =>
      _client.rpc<void>('mark_messages_seen', params: {'partner': partnerId});

  /// Joins a private Realtime channel: "presence" for who is there, and
  /// "broadcast" for typing. Neither is stored in the database.
  LiveChannel openLiveChannel(
    String topic, {
    required String userId,
    required void Function(Set<String> ids) onOnline,
    required void Function(Map<String, dynamic> event) onTyping,
  }) => _RealtimeLiveChannel(
    _client,
    topic,
    userId: userId,
    onOnline: onOnline,
    onTyping: onTyping,
  );

  /// The signed-in user's latest [limit] notifications, newest first, sent
  /// again whenever one is added, changed or removed. The server only returns
  /// the user's own.
  Stream<List<Map<String, dynamic>>> watchNotifications({required int limit}) =>
      _client
          .from('notifications')
          .stream(primaryKey: ['id'])
          .order('created_at', ascending: false)
          .limit(limit);

  Future<void> markNotificationRead(String id) =>
      _client.from('notifications').update({'is_read': true}).eq('id', id);

  Future<void> markAllNotificationsRead() => _client
      .from('notifications')
      .update({'is_read': true})
      .eq('is_read', false);

  Future<void> deleteNotification(String id) =>
      _client.from('notifications').delete().eq('id', id);

  /// The latest [limit] private messages the user sent or received, newest
  /// first, sent again whenever one arrives. The server only returns the user's
  /// own messages.
  Stream<List<Map<String, dynamic>>> watchDirectMessages({
    required int limit,
  }) => _client
      .from('direct_messages')
      .stream(primaryKey: ['id'])
      .order('created_at', ascending: false)
      .limit(limit);

  /// Up to [limit] private messages older than [before], newest first, from
  /// every conversation or only the one with [partnerId].
  Future<List<Map<String, dynamic>>> fetchOlderDirectMessages({
    required MessageCursor before,
    required int limit,
    String? partnerId,
  }) {
    final date = '"${before.createdAt}"';
    var query = _client
        .from('direct_messages')
        .select()
        .or('created_at.lt.$date,and(created_at.eq.$date,id.lt.${before.id})');
    // A second "or" narrows the first: both have to hold.
    if (partnerId != null) {
      query = query.or('sender_id.eq.$partnerId,recipient_id.eq.$partnerId');
    }
    return query
        .order('created_at', ascending: false)
        .order('id', ascending: false)
        .limit(limit);
  }

  /// Saves the message and returns its id.
  Future<String> insertDirectMessage(Map<String, dynamic> row) async {
    final saved = await _client
        .from('direct_messages')
        .insert(row)
        .select('id')
        .single();
    return saved['id'] as String;
  }

  /// What the alert function is called in this Supabase project. The dashboard
  /// picked this name when it was deployed (see docs/push-notifications.md).
  static const _pushFunction = 'hyper-action';

  /// Asks the alert function to alert the recipient's phone. A
  /// failure is only logged: the message is already saved and will be in their
  /// inbox either way.
  Future<void> sendPush(String messageId) =>
      _askForAlert({'message_id': messageId});

  /// Asks the same function to alert the author of the post that was just
  /// commented on. Like [sendPush], a failure is only logged.
  Future<void> sendCommentPush(String commentId) =>
      _askForAlert({'comment_id': commentId});

  Future<void> _askForAlert(Map<String, dynamic> body) async {
    try {
      await _client.functions.invoke(_pushFunction, body: body);
    } on Object catch (error) {
      debugPrint('Could not send the alert: $error');
    }
  }

  /// Saves this phone's address, so it gets alerts for the signed-in user.
  Future<void> registerDevice(String token) => _client.rpc(
    'register_device',
    params: {'device_token': token, 'device_platform': 'android'},
  );

  Future<void> unregisterDevice(String token) =>
      _client.from('device_tokens').delete().eq('token', token);

  /// Everyone's reviews, newest first.
  Future<List<Map<String, dynamic>>> fetchReviews() =>
      _client.from('reviews').select().order('updated_at', ascending: false);

  Future<void> upsertReview(Map<String, dynamic> row) =>
      _client.from('reviews').upsert(row, onConflict: 'user_id,destination_id');

  /// Row level security means this can only remove the user's own review.
  Future<void> deleteReview(String destinationId) =>
      _client.from('reviews').delete().eq('destination_id', destinationId);
}

class _RealtimeLiveChannel implements LiveChannel {
  _RealtimeLiveChannel(
    this._client,
    String topic, {
    required String userId,
    required void Function(Set<String> ids) onOnline,
    required void Function(Map<String, dynamic> event) onTyping,
  }) {
    _channel = _client.channel(
      topic,
      opts: RealtimeChannelConfig(private: true, key: userId),
    );
    _channel
        .onPresenceSync(
          (_) => onOnline({for (final s in _channel.presenceState()) s.key}),
        )
        .onBroadcast(
          event: 'typing',
          callback: (message) => onTyping(
            Map<String, dynamic>.from(message['payload'] as Map? ?? message),
          ),
        )
        .subscribe((status, error) {
          _joined = status == RealtimeSubscribeStatus.subscribed;
          // Runs again after a lost connection comes back.
          if (_joined && _online) unawaited(_channel.track({}));
          if (error != null) debugPrint('Live channel $topic: $error');
        });
  }

  final SupabaseClient _client;
  late final RealtimeChannel _channel;
  bool _joined = false;
  bool _online = true;

  @override
  void setOnline(bool online) {
    _online = online;
    if (!_joined) return;
    unawaited(online ? _channel.track({}) : _channel.untrack());
  }

  @override
  void sendTyping(Map<String, dynamic> event) {
    if (!_joined) return;
    unawaited(_channel.sendBroadcastMessage(event: 'typing', payload: event));
  }

  @override
  Future<void> close() => _client.removeChannel(_channel);
}
