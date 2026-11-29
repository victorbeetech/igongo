// Tests that the API client never lets a non-JSON reply reach a screen as a
// FormatException. An empty reply is an empty map, a plain-text or HTML reply is an
// ApiException the screens already handle (the Home falls back to its built-in logo
// and empty banners).

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:igongo/shared/api/api_client.dart';
import 'package:igongo/shared/api/api_exception.dart';

/// A client whose every call gets [body] with [status].
ApiClient clientReplying(String body, {int status = 200}) => ApiClient(
      baseUrl: 'https://api.test',
      token: () => null,
      client: MockClient((_) async => http.Response(body, status, headers: {'content-type': 'text/plain'})),
    );

void main() {
  test('an empty reply is an empty map', () async {
    final json = await clientReplying('').get('/api/public/settings');
    expect(json.keys, containsAll(<String>['_headers']));
    expect(json.length, 1);
  });

  test('a plain-text reply (such as an error code) is an ApiException, not a FormatException', () async {
    await expectLater(
      clientReplying('error code: 1042').get('/api/content'),
      throwsA(isA<ApiException>().having((e) => e.code, 'code', 'bad_response')),
    );
  });

  test('an HTML error page is an ApiException with the status', () async {
    await expectLater(
      clientReplying('<html>Bad gateway</html>', status: 502).get('/api/public/settings'),
      throwsA(isA<ApiException>().having((e) => e.status, 'status', 502)),
    );
  });

  test('a JSON list reply is wrapped as items', () async {
    final json = await clientReplying('[1,2]').get('/api/x');
    expect(json['items'], [1, 2]);
  });
}
