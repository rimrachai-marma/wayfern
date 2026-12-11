// LEARNING EXAMPLE: calling a REST API
//
// The app does not use this file. It shows how to load the same destinations
// with plain HTTP requests instead of the supabase_flutter package.
//
// A REST API is a set of web addresses (endpoints). You send a request with a
// method, and get back a status code and usually some JSON:
//
//   GET     read          200 = OK
//   POST    create        201 = created
//   PATCH   change        200 or 204 = done
//   DELETE  remove        200 or 204 = done
//                         401 / 403 = not allowed, 404 = not found,
//                         500 = the server failed
//
// To try it:
//   1. Remove the "/*" and "*/" lines below.
//   2. Do the same in
//      data/repositories/destination/destination_repository_rest.dart
//   3. Follow the comment above destinationRepositoryProvider in
//      data/repositories/repository_providers.dart
//
// Supabase has a REST API built in, so this works with your own project. For
// another API, change the address, the headers and the paths.

/*
import 'dart:convert';

import 'package:http/http.dart' as http; // The "http" package, in pubspec.yaml
import 'package:wayfern/config/environment.dart';
import 'package:wayfern/domain/models/destination.dart';

/// A service only talks to the outside world. It sends requests and turns the
/// JSON into Dart objects. It keeps no state.
class DestinationApiService {
  // Passing a client in lets a test use a fake one.
  DestinationApiService({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;

  // Headers are extra information sent with every request.
  Map<String, String> get _headers => {
    'apikey': Environment.supabaseAnonKey, // Says which app is calling
    'Content-Type': 'application/json', // "The body I send is JSON"
    // An API with login usually also wants the user's token:
    // 'Authorization': 'Bearer $token',
  };

  // Builds the full address, for example
  // https://YOUR_PROJECT.supabase.co/rest/v1/destinations?select=*
  Uri _url(Map<String, String> query) => Uri.parse(
    '${Environment.supabaseUrl}/rest/v1/destinations',
  ).replace(queryParameters: query);

  // GET a list.
  Future<List<Destination>> fetchAll() async {
    final response = await _client
        .get(_url({'select': '*'}), headers: _headers)
        // Without a time limit, a bad connection can wait forever.
        .timeout(const Duration(seconds: 10));
    _check(response, expected: 200);

    // The body is text. jsonDecode turns it into Lists and Maps.
    final rows = jsonDecode(response.body) as List<dynamic>;
    return [
      for (final row in rows) Destination.fromJson(row as Map<String, dynamic>),
    ];
  }

  // GET one item. "eq.bali" is how Supabase writes "where id equals bali".
  // Many other APIs use a path instead: /destinations/bali
  Future<Destination?> fetchById(String id) async {
    final response = await _client
        .get(_url({'select': '*', 'id': 'eq.$id'}), headers: _headers)
        .timeout(const Duration(seconds: 10));
    _check(response, expected: 200);

    final rows = jsonDecode(response.body) as List<dynamic>;
    if (rows.isEmpty) return null;
    return Destination.fromJson(rows.first as Map<String, dynamic>);
  }

  // POST creates something. jsonEncode turns a Map into JSON text.
  // Your database only allows reading destinations, so this one is refused
  // (status 401 or 403). That is the security rule in supabase/schema.sql.
  Future<void> create(Map<String, dynamic> destination) async {
    final response = await _client
        .post(_url({}), headers: _headers, body: jsonEncode(destination))
        .timeout(const Duration(seconds: 10));
    _check(response, expected: 201);
  }

  // http does not throw on a 404 or 500, so check the status code yourself.
  void _check(http.Response response, {required int expected}) {
    if (response.statusCode != expected) {
      throw http.ClientException(
        'Request failed: ${response.statusCode} ${response.body}',
        response.request?.url,
      );
    }
  }
}
*/
