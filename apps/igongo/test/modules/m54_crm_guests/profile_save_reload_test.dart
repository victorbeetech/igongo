// Profile edit and photo upload, end to end through the real API client:
// a saved name and phone come back on reload, and a saved photo reads back
// as the same bytes. The server is a small in-memory fake, so nothing leaves the test.

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:igongo/modules/m54_crm_guests/data/crm_api.dart';
import 'package:igongo/shared/api/api_client.dart';
import 'package:igongo/shared/files/profile_photo_api.dart';

/// A tiny server holding one guest's profile, account and photo.
class _FakeServer {
  /// The guest's saved details, as the server keeps them.
  final Map<String, dynamic> profile = <String, dynamic>{
    'name': 'Grace Guest',
    'phone': null,
    'email': null,
    'consent': <String, dynamic>{},
  };

  /// The account's photo as a data URL, or null for none.
  String? image;

  /// Answers one request, the way the real API does for these routes.
  Future<http.Response> handle(http.Request request) async {
    // Step 1: the profile read and save (`/api/crm/me`).
    if (request.url.path == '/api/crm/me' && request.method == 'GET') return _json(profile);
    if (request.url.path == '/api/crm/me' && request.method == 'PATCH') {
      // Step 1a: copy the sent details onto the profile.
      profile.addAll(Map<String, dynamic>.from(jsonDecode(request.body) as Map));
      return _json({});
    }
    // Step 2: the account read, which carries the photo (`/api/users/me`).
    if (request.url.path == '/api/users/me') {
      return _json({
        'account': {'name': profile['name'], 'image': image},
      });
    }
    // Step 3: the photo save (`/api/users/me/photo`).
    if (request.url.path == '/api/users/me/photo' && request.method == 'PUT') {
      image = (jsonDecode(request.body) as Map)['image'] as String;
      return _json({});
    }
    return http.Response('not found', 404);
  }

  /// A JSON reply with status 200.
  http.Response _json(Object body) =>
      http.Response(jsonEncode(body), 200, headers: {'content-type': 'application/json'});

  /// A client that sends every request to this server.
  ApiClient get client => ApiClient(baseUrl: 'https://api.test', token: () => 'test-token', client: MockClient(handle));
}

void main() {
  test('a saved name and phone come back on reload', () async {
    // Step 1: the guest saves a new name and phone through the edit form's calls.
    final server = _FakeServer();
    final api = CrmApi(server.client);
    await api.save(name: 'Grace Nakato', phone: '+256700000000');
    // Step 2: reload the profile, as the edit screen does after a save.
    final reloaded = await api.me();
    expect(reloaded.name, 'Grace Nakato');
    expect(reloaded.phone, '+256700000000');
  });

  test('a saved photo reads back as the same bytes', () async {
    // Step 1: a small PNG payload stands in for the cropped photo.
    final png = Uint8List.fromList([137, 80, 78, 71, 13, 10, 26, 10, 1, 2, 3]);
    final server = _FakeServer();
    final photos = ProfilePhotoApi(server.client);
    // Step 2: upload, then read the photo back from the account.
    await photos.save(png);
    expect(await photos.current(), png);
  });

  test('no photo saved reads back as none', () async {
    // The avatar falls back to initials when there is no photo.
    final photos = ProfilePhotoApi(_FakeServer().client);
    expect(await photos.current(), isNull);
  });
}
