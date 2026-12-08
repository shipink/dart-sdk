import 'package:http/http.dart' as http;

import 'resources.dart';
import 'token_store.dart';
import 'transport.dart';

/// Which Shipink the client talks to.
enum ShipinkEnvironment {
  production('https://api.shipink.io'),

  /// For building and trying things out. Real cards do not work here.
  test('https://api.dev.shipink.io');

  const ShipinkEnvironment(this.baseUrl);

  final String baseUrl;
}

/// The Shipink API.
///
/// Create one and share it: it signs in on the first call, keeps the token and
/// renews it before it expires.
///
/// ```dart
/// final shipink = Shipink(username: username, password: password);
/// final order = await shipink.orders.get('fF3jGNEosBXM');
/// ```
class Shipink {
  /// Nothing is sent until the first call.
  ///
  /// [timeout] is the time limit of one request, [shipmentTimeout] the same
  /// for `shipments.create`; keep that one above 45 seconds. [maxRetries] is
  /// how often a read is repeated after a network or gateway error, and any
  /// call after an error the API marks as safe to repeat; 0 turns it off.
  /// [baseUrl] overrides [environment]. A [httpClient] you pass is yours to
  /// close.
  Shipink({
    required String username,
    required String password,
    ShipinkEnvironment environment = ShipinkEnvironment.production,
    String? baseUrl,
    Duration timeout = const Duration(seconds: 30),
    Duration shipmentTimeout = const Duration(seconds: 60),
    int maxRetries = 2,
    http.Client? httpClient,
    TokenStore? tokenStore,
  }) : this._(
          Transport(
            baseUrl: baseUrl ?? environment.baseUrl,
            username: username,
            password: password,
            timeout: timeout,
            shipmentTimeout: shipmentTimeout,
            maxRetries: maxRetries,
            httpClient: httpClient,
            store: tokenStore,
          ),
        );

  Shipink._(this._transport)
      : orders = Orders(_transport),
        shipments = Shipments(_transport),
        rates = Rates(_transport),
        trackings = Trackings(_transport),
        addresses = Addresses(_transport),
        warehouses = Warehouses(_transport),
        carriers = Carriers(_transport),
        carrierServices = CarrierServices(_transport),
        carrierAccounts = CarrierAccounts(_transport),
        cards = Cards(_transport);

  final Transport _transport;

  final Orders orders;
  final Shipments shipments;
  final Rates rates;
  final Trackings trackings;
  final Addresses addresses;
  final Warehouses warehouses;
  final Carriers carriers;
  final CarrierServices carrierServices;
  final CarrierAccounts carrierAccounts;
  final Cards cards;

  /// Closes the connections. Call it when you are done with the client.
  void close() => _transport.close();
}

/// For the SDK's own tests, which bring a clock and a sleep of their own.
Shipink shipinkOver(Transport transport) => Shipink._(transport);
