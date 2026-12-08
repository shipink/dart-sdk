@TestOn('vm')
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:shipink/shipink.dart';
import 'package:test/test.dart';

/// Real HTTP, against a server on localhost that answers with what it received.
void main() {
  late HttpServer server;
  late String base;
  final seen = <Map<String, Object?>>[];

  setUp(() async {
    seen.clear();
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    base = 'http://127.0.0.1:${server.port}/';
    server.listen((request) async {
      final body = await utf8.decodeStream(request);
      seen.add({
        'method': request.method,
        'path': request.uri.toString(),
        'authorization': request.headers.value('authorization'),
        'content_type': request.headers.value('content-type'),
        'user_agent': request.headers.value('user-agent'),
        'language': request.headers.value('x-language'),
        'body': body,
      });
      final answer = request.response..headers.contentType = ContentType.json;
      if (request.uri.path == '/token') {
        answer.write('{"access_token":"t","expires_in":3600}');
      } else if (request.uri.path.startsWith('/orders/slow')) {
        await Future<void>.delayed(const Duration(seconds: 2));
        answer.write('{"id":"late"}');
      } else {
        answer.write('{"success":true,"data":{"id":"o1","note":"çay"}}');
      }
      await answer.close().catchError((Object _) {});
    });
  });

  tearDown(() => server.close(force: true));

  test('sends method, headers and body', () async {
    final shipink = Shipink(username: 'u', password: 'p', baseUrl: base);
    addTearDown(shipink.close);

    final order =
        await shipink.orders.update('a b', OrderUpdateRequest(note: 'çay'));
    final shipment = await shipink.shipments.create(
      ShipmentCreateRequest(orderId: 'o1'),
      labelLanguage: 'tr',
    );

    expect(order.note, 'çay');
    expect(shipment.id, 'o1');
    expect(seen[0], containsPair('path', '/token'));
    expect(seen[0], containsPair('authorization', null));
    expect(seen[1], {
      'method': 'PUT',
      'path': '/orders/a%20b',
      'authorization': 'Bearer t',
      'content_type': 'application/json',
      'user_agent': 'shipink-dart/0.1.0',
      'language': null,
      'body': '{"note":"çay"}',
    });
    expect(seen[2], containsPair('language', 'tr'));
    expect(seen, hasLength(3));
  });

  test('a slow answer is a timeout', () async {
    final shipink = Shipink(
      username: 'u',
      password: 'p',
      baseUrl: base,
      timeout: const Duration(milliseconds: 300),
    );
    addTearDown(shipink.close);
    await shipink.orders.get('warm-up');

    final started = DateTime.now();
    await expectLater(
      shipink.orders.get('slow'),
      throwsA(isA<ShipinkTimeoutException>()),
    );
    expect(DateTime.now().difference(started),
        lessThan(const Duration(seconds: 1)));
    expect(seen.where((call) => call['path'] == '/orders/slow'), hasLength(1));
  });

  test('an unreachable server is a connection error', () async {
    final closed = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final port = closed.port;
    await closed.close(); // nothing listens here any more
    final shipink = Shipink(
      username: 'u',
      password: 'p',
      baseUrl: 'http://127.0.0.1:$port',
      maxRetries: 0,
    );
    addTearDown(shipink.close);

    await expectLater(
      shipink.orders.get('a'),
      throwsA(isA<ShipinkConnectionException>()),
    );
  });
}
