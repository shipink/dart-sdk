import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shipink/shipink.dart';
import 'package:test/test.dart';

import 'fake_api.dart';

const oneOrder =
    '{"success":true,"meta":{"status":200},"data":{"id":"fF3jGNEosBXM","status":"created"}}';
const oneShipment =
    '{"success":true,"data":{"id":"17ebb574","tracking":{"id":"SP123"}}}';

ShipmentCreateRequest newShipment() => ShipmentCreateRequest(
      orderId: 'Nc220IyHvpV_',
      carrierServiceId: 'aras_standart',
      carrierAccountId: 'efd4158f',
      warehouseId: 'b4213a03',
      packages: [Package(weight: 1, weightUnit: 'kg')],
    );

Future<T> thrownBy<T extends Object>(Future<Object?> Function() call) async {
  try {
    await call();
  } on T catch (error) {
    return error;
  }
  fail('expected $T');
}

void main() {
  group('signing in', () {
    test('signs in on the first call and reuses the token', () async {
      final api = FakeApi.always(200, oneOrder);
      final shipink = api.client();
      expect(api.calls, isEmpty);

      expect((await shipink.orders.get('a')).id, 'fF3jGNEosBXM');
      await shipink.orders.get('b');

      expect(api.tokenCalls, hasLength(1));
      expect(
        api.tokenCalls[0].body,
        '{"username":"user@example.com","password":"secret"}',
      );
      expect(api.tokenCalls[0].token, isNull);
      expect(api.apiCalls.map((c) => c.token), ['access-1', 'access-1']);
    });

    test('calls that start together share one login', () async {
      final api = FakeApi.always(200, oneOrder);
      final shipink = api.client();

      await Future.wait([
        shipink.orders.get('a'),
        shipink.orders.get('b'),
        shipink.shipments.get('c'),
      ]);

      expect(api.tokenCalls, hasLength(1));
      expect(api.apiCalls, hasLength(3));
    });

    test('renews with the refresh token shortly before expiry', () async {
      final api = FakeApi.always(200, oneOrder);
      final shipink = api.client();

      await shipink.orders.get('a');
      api.now = api.now.add(const Duration(seconds: 3600 - 61));
      await shipink.orders.get('b');
      expect(api.tokenCalls, hasLength(1));

      api.now = api.now.add(const Duration(seconds: 2));
      await shipink.orders.get('c');
      expect(api.tokenCalls, hasLength(2));
      expect(api.tokenCalls[1].body, '{"refresh_token":"refresh-1"}');
      expect(api.apiCalls[2].token, 'access-2');
    });

    test('falls back to login when the refresh token is rejected', () async {
      final api = FakeApi.always(200, oneOrder);
      final shipink = api.client();
      await shipink.orders.get('a');

      api.token = (call) => call.body!.contains('refresh_token')
          ? (401, '{"error":"invalid_grant"}')
          : null;
      api.now = api.now.add(const Duration(hours: 2));
      await shipink.orders.get('b');

      expect(api.tokenCalls, hasLength(3));
      expect(api.tokenCalls[2].body, contains('password'));
      expect(api.apiCalls[1].token, 'access-2');
    });

    test('a rejected token is renewed and the request sent once more',
        () async {
      final api = FakeApi(
        (call) => call.token == 'access-1' ? (401, '') : (200, oneOrder),
      );

      expect((await api.client().orders.get('a')).id, 'fF3jGNEosBXM');
      expect(api.apiCalls.map((c) => c.token), ['access-1', 'access-2']);
      expect(api.tokenCalls[1].body, '{"refresh_token":"refresh-1"}');
      expect(api.delays, isEmpty);
    });

    test('a second 401 is an error', () async {
      final api = FakeApi.always(401, '');

      final error = await thrownBy<ShipinkApiException>(
        () => api.client().orders.get('a'),
      );

      expect(error.status, 401);
      expect(error.code, isNull);
      expect(api.apiCalls, hasLength(2));
    });

    test('wrong credentials are an auth error', () async {
      final api = FakeApi.always(200, oneOrder)
        ..token = (_) => (
              401,
              '{"error":"invalid_grant","error_description":"Invalid user credentials"}',
            );

      final error = await thrownBy<ShipinkAuthException>(
        () => api.client().orders.get('a'),
      );

      expect(error.code, 'invalid_grant');
      expect(error.message, 'Invalid user credentials');
      expect(error.status, 401);
      expect(api.apiCalls, isEmpty);
    });

    test('a login service that is down is not an auth error', () async {
      final api = FakeApi.always(200, oneOrder)
        ..token = (_) => (503, '<html>Service Unavailable</html>');

      final error = await thrownBy<ShipinkApiException>(
        () => api.client().orders.get('a'),
      );

      expect(error, isNot(isA<ShipinkAuthException>()));
      expect(error.status, 503);
    });

    test('a failing refresh is not mistaken for an expired one', () async {
      final api = FakeApi.always(200, oneOrder);
      final shipink = api.client();
      await shipink.orders.get('a');

      api.token = (_) => (502, '');
      api.now = api.now.add(const Duration(hours: 2));
      final error =
          await thrownBy<ShipinkApiException>(() => shipink.orders.get('b'));
      expect(error.status, 502);
      // login, failed refresh; no second login
      expect(api.tokenCalls, hasLength(2));

      // The refresh token is still good once the service is back.
      api.token = null;
      await shipink.orders.get('c');
      expect(api.tokenCalls[2].body, '{"refresh_token":"refresh-1"}');
    });

    test('a rejected refresh token is not offered again', () async {
      final api = FakeApi.always(200, oneOrder);
      final shipink = api.client();
      await shipink.orders.get('a');

      api.token = (_) => (401, '{"error":"invalid_grant"}');
      api.now = api.now.add(const Duration(hours: 2));
      await thrownBy<ShipinkAuthException>(() => shipink.orders.get('b'));
      await thrownBy<ShipinkAuthException>(() => shipink.orders.get('c'));

      // login; refresh + login; login only
      expect(api.tokenCalls, hasLength(4));
      expect(api.tokenCalls[3].body, contains('password'));
    });

    test('a 2xx answer that is not JSON is an error', () async {
      final api = FakeApi.always(200, '<html>Welcome to the proxy</html>');

      final error = await thrownBy<ShipinkApiException>(
        () => api.client().carriers.list(),
      );

      expect(error.status, 200);
      expect(error.message, contains('not JSON'));
    });

    test('a token without a lifetime is still renewed', () async {
      final api = FakeApi.always(200, oneOrder)
        ..token = (_) => (200, '{"data":{"access_token":"wrapped"}}');
      final shipink = api.client();

      await shipink.orders.get('a');
      expect(api.apiCalls[0].token, 'wrapped');
      // 300 s by default, renewed 60 s early
      api.now = api.now.add(const Duration(seconds: 241));
      await shipink.orders.get('b');
      expect(api.tokenCalls, hasLength(2));
    });

    test('a token store carries the token to the next start of the app',
        () async {
      final store = MemoryTokenStore();
      final api = FakeApi.always(200, oneOrder);
      await api.client(tokenStore: store).orders.get('a');

      // A new client, as after a restart: no login.
      await api.client(tokenStore: store).orders.get('b');
      expect(api.tokenCalls, hasLength(1));
      expect(api.apiCalls[1].token, 'access-1');

      // Once it expired, the kept refresh token is used.
      api.now = api.now.add(const Duration(hours: 1));
      await api.client(tokenStore: store).orders.get('c');
      expect(api.tokenCalls[1].body, '{"refresh_token":"refresh-1"}');

      expect(store.kept, hasLength(1));
      final kept = store.kept.values.single;
      expect(kept.accessToken, 'access-2');
      final copy = StoredToken.fromJson(
        jsonDecode(jsonEncode(kept.toJson())) as Map<String, dynamic>,
      )!;
      expect(copy.refreshToken, 'refresh-2');
      expect(copy.expiresAt, kept.expiresAt);
      expect(StoredToken.fromJson({'access_token': 'x'}), isNull);
    });
  });

  group('reading answers', () {
    test('reads wrapped and bare answers', () async {
      final api = FakeApi(
        (call) => call.path.startsWith('/orders')
            ? (200, '{"id":"bare","price":12.5}')
            : (200, oneShipment),
      );
      final shipink = api.client();

      final order = await shipink.orders.get('a');
      expect(order.id, 'bare');
      expect(order.price, 12.5);
      expect((await shipink.shipments.get('b')).tracking?.id, 'SP123');
    });

    test('reads a tracking and encodes the id', () async {
      final api = FakeApi.always(
        200,
        '{"success":true,"data":{"id":"SP123","status":{"code":"in-transit","date":"2026-03-01T10:15:00Z"},'
        '"history":[{"code":"pending"}]}}',
      );

      final tracking = await api.client().trackings.get('SP 1/2');

      expect(api.apiCalls[0].path, '/trackings/SP%201%2F2');
      expect(tracking.status?.code, TrackingStatusCode.inTransit);
      expect(tracking.status?.date, DateTime.utc(2026, 3, 1, 10, 15));
      expect(tracking.history, hasLength(1));
    });

    test('reads fields whatever shape they arrive in', () async {
      final api = FakeApi.always(
        200,
        '{"success":true,"data":{"id":"s1","async":true,"created_at":"not a date",'
        '"rate":{"estimated_price":"84.50","actual_weight":2},'
        '"packages":[{"weight":1},null,"x"],'
        '"customs":{"incoterm":"DDP","duty":12.5},'
        '"document":{"labels":[{"process":"ready","pdf":"https://x/l.pdf"}],"proforma":{"url":"p"}},'
        '"sender":"unexpected","items":[{"quantity":2.0,"unit_price":10}]}}',
      );

      final shipment = await api.client().shipments.get('s1');

      expect(shipment.isAsync, isTrue);
      expect(shipment.createdAt, isNull);
      expect(shipment.rate?.estimatedPrice, 84.5);
      expect(shipment.rate?.actualWeight, 2.0);
      expect(shipment.packages, hasLength(1));
      expect(shipment.customs?.incoterm, Incoterm.ddp);
      expect(shipment.customs?.other, {'duty': 12.5});
      expect(shipment.document?.labels?.single.isReady, isTrue);
      expect(shipment.document?.proforma, {'url': 'p'});
      expect(shipment.sender, isNull);
      expect(shipment.items?.single.quantity, 2);
      expect(shipment.toJson()['customs'], {'duty': 12.5, 'incoterm': 'DDP'});
    });

    test('an answer without data is an error only where an object is expected',
        () async {
      final api =
          FakeApi.always(200, '{"success":true,"meta":{"message":"ok"}}');
      final shipink = api.client();

      expect(await shipink.carriers.list(), isEmpty);
      await shipink.orders.delete('a');
      expect(api.apiCalls[1].method, 'DELETE');

      await thrownBy<ShipinkApiException>(() => shipink.orders.get('a'));
    });

    test('delete accepts an empty answer', () async {
      final api = FakeApi.always(204, '');

      await api.client().shipments.delete('s1');

      expect(api.apiCalls[0].path, '/shipments/s1');
      expect(api.apiCalls[0].body, isNull);
    });
  });

  group('lists', () {
    test('lists one page', () async {
      final api = FakeApi.always(
        200,
        '{"success":true,"meta":{"total":21},"data":[{"id":"c1","default":true},{"id":"c2"}]}',
      );
      final shipink = api.client();

      final page = await shipink.cards.list(page: 2, limit: 2);

      expect(api.apiCalls[0].path, '/cards?page=2&limit=2');
      expect(page.items.map((c) => c.id), ['c1', 'c2']);
      expect(page.items[0].isDefault, isTrue);
      expect(page.items[1].isDefault, isNull);
      expect(page.total, 21);
      expect(page.hasMore, isTrue);

      await shipink.cards.list();
      expect(api.apiCalls[1].path, '/cards?page=1&limit=10');
    });

    test('hasMore without a total depends on a full page', () async {
      final shipink = FakeApi.always(200, '[{"id":"a"},{"id":"b"}]').client();

      expect((await shipink.orders.list(limit: 2)).hasMore, isTrue);
      expect((await shipink.orders.list(limit: 3)).hasMore, isFalse);
      expect((await shipink.orders.list(limit: 3)).total, isNull);
    });

    test('all walks every page as the listener reaches it', () async {
      final api = FakeApi((call) {
        final count = call.path.contains('page=1&') ? 100 : 50;
        final items = List.filled(count, '{"id":"x"}').join(',');
        return (200, '{"success":true,"meta":{"total":150},"data":[$items]}');
      });
      final shipink = api.client();

      final orders = shipink.orders.all();
      expect(api.calls, isEmpty);
      expect(await orders.length, 150);
      expect(api.apiCalls, hasLength(2));
      expect(api.apiCalls[1].path, '/orders?page=2&limit=100');

      // Stopping early does not fetch the rest.
      expect((await shipink.orders.all().first).id, 'x');
      expect(api.apiCalls, hasLength(3));
    });

    test('rejects pages and ids out of range without calling', () async {
      final api = FakeApi.always(200, '[]');
      final shipink = api.client();

      await thrownBy<ArgumentError>(() => shipink.orders.list(page: 0));
      await thrownBy<ArgumentError>(() => shipink.orders.list(limit: 101));
      await thrownBy<ArgumentError>(() => shipink.orders.get(''));
      await thrownBy<ArgumentError>(() => shipink.shipments.delete(''));
      expect(api.calls, isEmpty);
    });

    test('filters addresses and carrier services', () async {
      final api = FakeApi.always(200, '{"success":true,"data":[]}');
      final shipink = api.client();

      final page = await shipink.addresses
          .list(limit: 20, name: 'Ali Yılmaz', email: 'a+b@example.com');
      await shipink.carrierServices.list(carrierId: 'sendeo');
      await shipink.carrierServices.list();
      expect(
          await shipink.addresses.all(phone: '905321234567').toList(), isEmpty);

      expect(page.hasMore, isFalse);
      expect(
        api.apiCalls[0].path,
        '/addresses?page=1&limit=20&name=Ali%20Y%C4%B1lmaz&email=a%2Bb%40example.com',
      );
      expect(api.apiCalls[1].path, '/carrier-services?carrier_id=sendeo');
      expect(api.apiCalls[2].path, '/carrier-services');
      expect(api.apiCalls[3].path,
          '/addresses?page=1&limit=100&phone=905321234567');
    });
  });

  group('writing', () {
    test('sends the fields that are set, with the names of the API', () async {
      final api = FakeApi.always(200, oneOrder);

      await api.client().orders.create(
            OrderCreateRequest(
              customer: Customer(
                name: 'Ali Yılmaz',
                phone: Phone(main: '905321234567'),
                address:
                    Address(street: 'Örnek Sokak No:1/2', countryCode: 'TR'),
              ),
              items: [OrderItem(name: 'T-Shirt', quantity: 2, price: 299.9)],
              currency: 'TRY',
              price: 599.8,
              placedAt: DateTime.utc(2026, 3, 1, 10, 15),
            ),
          );

      final call = api.apiCalls[0];
      expect(call.method, 'POST');
      expect(call.path, '/orders');
      expect(call.headers['content-type'], 'application/json');
      expect(jsonDecode(call.body!), {
        'customer': {
          'name': 'Ali Yılmaz',
          'phone': {'main': '905321234567'},
          'address': {'street': 'Örnek Sokak No:1/2', 'country_code': 'TR'},
        },
        'items': [
          {'name': 'T-Shirt', 'quantity': 2, 'price': 299.9},
        ],
        'currency': 'TRY',
        'price': 599.8,
        'placed_at': '2026-03-01T10:15:00.000Z',
      });
      expect(call.body, contains('Ali Yılmaz'));
    });

    test('updates with PUT', () async {
      final api = FakeApi((call) =>
          (200, '{"success":true,"data":{"id":"w1","default":true}}'));

      final warehouse = await api
          .client()
          .warehouses
          .update('w1', WarehouseRequest(name: 'Depo'));

      expect(warehouse.isDefault, isTrue);
      expect(api.apiCalls[0].method, 'PUT');
      expect(api.apiCalls[0].path, '/warehouses/w1');
      expect(api.apiCalls[0].body, '{"name":"Depo"}');
    });

    test(
        'creates a shipment with its own time limit and the label language as a header',
        () async {
      final api = FakeApi((call) async {
        await Future<void>.delayed(const Duration(milliseconds: 200));
        return (200, oneShipment);
      });
      final shipink = api.client(
        timeout: const Duration(milliseconds: 50),
        shipmentTimeout: const Duration(seconds: 10),
      );

      final shipment =
          await shipink.shipments.create(newShipment(), labelLanguage: 'en');

      expect(shipment.tracking?.id, 'SP123');
      expect(api.apiCalls[0].language, 'en');
      expect(jsonDecode(api.apiCalls[0].body!), {
        'order_id': 'Nc220IyHvpV_',
        'carrier_service_id': 'aras_standart',
        'carrier_account_id': 'efd4158f',
        'warehouse_id': 'b4213a03',
        'packages': [
          {'weight': 1.0, 'weight_unit': 'kg'},
        ],
      });

      await thrownBy<ShipinkTimeoutException>(
        () => shipink.shipments.get('17ebb574'),
      );
      expect(api.apiCalls[1].language, isNull);
    });

    test('helpers', () async {
      final api = FakeApi.always(
        200,
        '{"success":true,"data":[{"id":"r1","carrier_service":{"price":0,"provider":"user"}},'
        '{"id":"r2","carrier_service":{"price":84.5,"provider":"shipink"}},{"id":"r3"}]}',
      );

      final package =
          Package.of(weightKg: 1, lengthCm: 20, widthCm: 15, heightCm: 10);
      final rates = await api.client().rates.calculate(
            RateRequest(warehouseId: 'w', packages: [package]),
          );

      expect(rates[0].hasPrice, isFalse);
      expect(rates[0].requiresCard, isFalse);
      expect(rates[1].hasPrice, isTrue);
      expect(rates[1].requiresCard, isTrue);
      expect(rates[2].hasPrice, isFalse);
      expect(ShipmentLabel(process: 'ready').isReady, isTrue);
      expect(ShipmentLabel(process: 'pending').isReady, isFalse);
      expect(package.toJson(), {
        'weight': 1.0,
        'weight_unit': 'kg',
        'length': 20.0,
        'width': 15.0,
        'height': 10.0,
        'dimension_unit': 'cm',
      });
    });
  });

  group('errors and retries', () {
    test('an API error carries code, details and the carrier message',
        () async {
      final api = FakeApi.always(
        400,
        '{"success":false,"meta":{"status":400,"code":"INVALID_INPUT","message":"Geçersiz istek",'
        '"details":[{"field":"packages[0].weight","error":"required"},'
        '{"field":"carrier_error","error":"Alıcı adresi bulunamadı"}]}}',
      );

      final error = await thrownBy<ShipinkApiException>(
        () => api.client().shipments.create(newShipment()),
      );

      expect(error, isA<ShipinkException>());
      expect(error.status, 400);
      expect(error.code, ErrorCode.invalidInput);
      expect(error.message, 'Geçersiz istek');
      expect(error.details, hasLength(2));
      expect(error.details[0].field, 'packages[0].weight');
      expect(error.carrierError, 'Alıcı adresi bulunamadı');
      expect(error.body, contains('INVALID_INPUT'));
      expect(error.isRetryable, isFalse);
      expect(
          '$error', 'ShipinkApiException(400 INVALID_INPUT): Geçersiz istek');
      expect(api.apiCalls, hasLength(1));
    });

    test('success false is an error even with HTTP 200', () async {
      final api = FakeApi.always(
        200,
        '{"success":false,"meta":{"code":"NOT_FOUND","message":"yok"}}',
      );

      final error = await thrownBy<ShipinkApiException>(
        () => api.client().orders.get('a'),
      );

      expect(error.code, ErrorCode.notFound);
      expect(error.carrierError, isNull);
    });

    test(
        'shipment creation is repeated only when the API says nothing happened',
        () async {
      final answers = [
        (
          503,
          '{"success":false,"meta":{"code":"CARRIER_UNAVAILABLE","message":"down"}}'
        ),
        (
          504,
          '{"success":false,"meta":{"code":"SHIPMENT_CARRIER_REQUEST_TIMEOUT"}}'
        ),
        (200, oneShipment),
      ];
      final api = FakeApi((_) => answers.removeAt(0));

      final shipment = await api.client().shipments.create(newShipment());

      expect(shipment.id, '17ebb574');
      expect(api.apiCalls, hasLength(3));
      expect(api.delays, const [Duration(seconds: 1), Duration(seconds: 2)]);
    });

    test('writes are not repeated on gateway errors', () async {
      final api = FakeApi.always(502, '<html>Bad Gateway</html>');

      final error = await thrownBy<ShipinkApiException>(
        () => api.client().shipments.create(newShipment()),
      );

      expect(error.status, 502);
      expect(error.message, 'Shipink request failed with HTTP 502.');
      expect(api.apiCalls, hasLength(1));
    });

    test('reads are repeated on gateway errors up to the limit', () async {
      var n = 0;
      final api = FakeApi((_) => ++n < 3 ? (503, '') : (200, oneOrder));
      final shipink = api.client();
      expect((await shipink.orders.get('a')).id, 'fF3jGNEosBXM');
      expect(api.delays, const [Duration(seconds: 1), Duration(seconds: 2)]);

      api.handler = (_) => (504, '');
      final error =
          await thrownBy<ShipinkApiException>(() => shipink.orders.get('a'));
      expect(error.status, 504);
      expect(api.apiCalls, hasLength(6));
    });

    test('maxRetries 0 turns repeating off', () async {
      final api = FakeApi.always(503, '');

      await thrownBy<ShipinkApiException>(
        () => api.client(maxRetries: 0).orders.get('a'),
      );

      expect(api.apiCalls, hasLength(1));
    });

    test('reads are repeated on network errors and writes are not', () async {
      var n = 0;
      final api = FakeApi((_) {
        if (++n == 1) throw http.ClientException('connection reset');
        return (200, oneOrder);
      });
      final shipink = api.client();
      expect((await shipink.orders.get('a')).id, 'fF3jGNEosBXM');
      expect(api.apiCalls, hasLength(2));

      api.handler = (_) => throw http.ClientException('connection reset');
      final error = await thrownBy<ShipinkConnectionException>(
        () => shipink.shipments.create(newShipment()),
      );
      expect(error.cause, isA<http.ClientException>());
      expect(error.message, contains('POST /shipments'));
      expect(api.apiCalls, hasLength(3));
    });

    test('a timeout is not repeated', () async {
      final api = FakeApi((_) => Completer<Answer>().future);

      final error = await thrownBy<ShipinkTimeoutException>(
        () => api
            .client(timeout: const Duration(milliseconds: 50))
            .orders
            .get('a'),
      );

      expect(
        error.message,
        'No answer to GET /orders/a within 0.05 s; the request may still have been processed, '
        'check before sending it again.',
      );
      expect(api.apiCalls, hasLength(1));
      expect(api.delays, isEmpty);
    });
  });

  group('options', () {
    test('validates its options', () {
      expect(() => Shipink(username: '', password: 'x'), throwsArgumentError);
      expect(() => Shipink(username: 'u', password: ''), throwsArgumentError);
      expect(
        () => Shipink(username: 'u', password: 'p', timeout: Duration.zero),
        throwsArgumentError,
      );
      expect(
        () => Shipink(username: 'u', password: 'p', maxRetries: -1),
        throwsArgumentError,
      );
      expect(ShipinkEnvironment.production.baseUrl, 'https://api.shipink.io');
      expect(ShipinkEnvironment.test.baseUrl, 'https://api.dev.shipink.io');
      // builds without calling anything
      Shipink(username: 'u', password: 'p').close();
    });
  });
}
