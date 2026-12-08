import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shipink/shipink.dart';
import 'package:shipink/src/client.dart' show shipinkOver;
import 'package:shipink/src/transport.dart';

typedef Answer = (int status, String body);

class Call {
  Call(this.method, this.path, this.token, this.body, this.headers);

  final String method;
  final String path;
  final String? token;
  final String? body;
  final Map<String, String> headers;

  String? get language => headers['x-language'];
}

/// Plays Shipink in memory, with a clock and a sleep the tests control.
class FakeApi {
  FakeApi(this.handler);

  FakeApi.always(int status, String body) : handler = ((_) => (status, body));

  static const base = 'https://api.dev.shipink.io';

  FutureOr<Answer> Function(Call call) handler;

  /// Answers /token; null (or a null answer) means "issue the next token".
  FutureOr<Answer?> Function(Call call)? token;

  DateTime now = DateTime.utc(2026);
  final calls = <Call>[];
  final delays = <Duration>[];
  int _issued = 0;

  List<Call> get apiCalls => [
        for (final call in calls)
          if (call.path != '/token') call,
      ];

  List<Call> get tokenCalls => [
        for (final call in calls)
          if (call.path == '/token') call,
      ];

  Shipink client({
    TokenStore? tokenStore,
    int maxRetries = 2,
    Duration timeout = const Duration(seconds: 30),
    Duration shipmentTimeout = const Duration(seconds: 60),
  }) =>
      shipinkOver(
        Transport(
          baseUrl: base,
          username: 'user@example.com',
          password: 'secret',
          timeout: timeout,
          shipmentTimeout: shipmentTimeout,
          maxRetries: maxRetries,
          httpClient: MockClient(_answer),
          store: tokenStore,
          clock: () => now,
          sleep: (delay) async => delays.add(delay),
        ),
      );

  Future<http.Response> _answer(http.Request request) async {
    final authorization = request.headers['Authorization'];
    final call = Call(
      request.method,
      request.url.toString().substring(base.length),
      authorization?.replaceFirst('Bearer ', ''),
      request.bodyBytes.isEmpty ? null : utf8.decode(request.bodyBytes),
      {
        for (final header in request.headers.entries)
          header.key.toLowerCase(): header.value,
      },
    );
    calls.add(call);

    Answer? answer;
    if (call.path == '/token') {
      answer = await token?.call(call);
      if (answer == null) {
        final n = ++_issued;
        answer = (
          200,
          '{"access_token":"access-$n","refresh_token":"refresh-$n","expires_in":3600}',
        );
      }
    } else {
      answer = await handler(call);
    }
    return http.Response.bytes(utf8.encode(answer.$2), answer.$1);
  }
}

class MemoryTokenStore implements TokenStore {
  final kept = <String, StoredToken>{};

  @override
  StoredToken? load(String key) => kept[key];

  @override
  void save(String key, StoredToken token) => kept[key] = token;
}
