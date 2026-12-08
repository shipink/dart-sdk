# Shipink Dart SDK

Dart and Flutter client for the [Shipink API](https://docs.shipink.io/api): orders, rates, shipments and labels, tracking, warehouses and carriers.

- Signs in for you, keeps the token and renews it before it expires.
- Typed requests and answers.
- One dependency: [`http`](https://pub.dev/packages/http). No code generation.
- Needs Dart 3.4 or newer. Runs in Flutter (mobile, desktop) and in plain Dart; for Flutter web see [Good to know](#good-to-know).

## Install

```
dart pub add shipink
```

## Before you put it in an app

Shipink signs in with the username and password of a Shipink account. Anything shipped inside a mobile app can be read out of it, so:

- Use the SDK in an app where **the user signs in with their own Shipink account**, or in your backend.
- Do **not** build one fixed account's password into an app you hand to others. Put your own backend between the app and Shipink instead.

## Quick start

Build against the **test** environment first ([sign up](https://app.dev.shipink.io/signup)). Real cards do not work there; use the test cards from the docs.

```dart
import 'package:shipink/shipink.dart';

final shipink = Shipink(
  username: username,
  password: password,
  environment: ShipinkEnvironment.test,
);

// 1. The warehouse you ship from
final warehouse = (await shipink.warehouses.list()).items.first;

// 2. The order
final order = await shipink.orders.create(
  OrderCreateRequest(
    customer: Customer(
      name: 'Ali Yılmaz',
      phone: Phone(main: '905321234567'),
      email: Email(main: 'ali@example.com'),
      address: Address(
        street: 'Örnek Sokak No:1',
        city: 'Maltepe',
        state: 'İstanbul',
        zip: '34857',
        countryCode: 'TR',
      ),
    ),
    items: [OrderItem(name: 'T-Shirt', quantity: 2, price: 299.90)],
    currency: 'TRY',
    price: 599.80,
  ),
);

// 3. Prices
final package = Package.of(weightKg: 1, lengthCm: 20, widthCm: 15, heightCm: 10);
final rates = await shipink.rates.calculate(
  RateRequest(
    warehouseId: warehouse.id,
    recipient: [
      RateRecipient(city: 'Maltepe', state: 'İstanbul', zip: '34857', countryCode: 'TR'),
    ],
    packages: [package],
  ),
);
final priced = rates.where((rate) => rate.hasPrice).toList()
  ..sort((a, b) => a.carrierService!.price!.compareTo(b.carrierService!.price!));
if (priced.isEmpty) throw StateError('No carrier has a price for this route');
final rate = priced.first;

// 4. The shipment and its label
final request = ShipmentCreateRequest(
  orderId: order.id,
  carrierServiceId: rate.carrierService!.id,
  carrierAccountId: rate.carrierAccountId,
  warehouseId: warehouse.id,
  packages: [package],
);
if (rate.requiresCard) {
  // Shipink agreement: paid from your balance / card
  await for (final card in shipink.cards.all()) {
    if (card.isDefault ?? false) request.cardId = card.id;
  }
}
final shipment = await shipink.shipments.create(request, labelLanguage: 'tr');
final labels = shipment.document?.labels ?? [];
print('label: ${labels.isEmpty ? 'not ready' : labels.first.pdf}');

// 5. Tracking
final tracking = await shipink.trackings.get(shipment.tracking!.id!);
print(tracking.status?.code); // pending, in-transit, delivered ...
```

Create one `Shipink` and share it (a provider, `get_it`, a top-level variable): that reuses the token and the connections. Call `shipink.close()` when you are done with it.

## Models

Every field is nullable: set the ones you send, and expect any of them to be missing from an answer. Fields have Dart names (`countryCode`); `toJson()` and `fromJson` use the API's own (`country_code`), so the [API docs](https://docs.shipink.io/api) apply as written. Dates are `DateTime`.

Two classes are named to stay out of the way of Flutter and `package:provider`: a saved card is a `PaymentCard`, and a page of a list is a `ShipinkPage`.

## Keep the token while the app is closed

The token lives in memory, so by default the first call after each start of the app signs in again. Give the client a token store and it does not:

```dart
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shipink/shipink.dart';

class SecureTokenStore implements TokenStore {
  final _storage = const FlutterSecureStorage();

  @override
  Future<StoredToken?> load(String key) async {
    final kept = await _storage.read(key: key);
    if (kept == null) return null;
    final json = jsonDecode(kept);
    return json is Map<String, dynamic> ? StoredToken.fromJson(json) : null;
  }

  @override
  Future<void> save(String key, StoredToken token) =>
      _storage.write(key: key, value: jsonEncode(token.toJson()));
}

final shipink = Shipink(
  username: username,
  password: password,
  tokenStore: SecureTokenStore(),
);
```

Keep tokens in secure storage (Keychain / Keystore), not in shared preferences.

## What is covered

| Property | Methods |
|---|---|
| `orders` | `list`, `all`, `get`, `create`, `update`, `delete` |
| `shipments` | `list`, `all`, `get`, `create`, `delete` (cancel) |
| `rates` | `calculate` |
| `trackings` | `get` |
| `addresses` | `list`, `all`, `get`, `create`, `update`, `delete` |
| `warehouses` | `list`, `all`, `get`, `create`, `update`, `delete` |
| `carriers`, `carrierServices` | `list` |
| `carrierAccounts`, `cards` | `list`, `all` |

## Lists

`list(page: 1, limit: 10)` returns one `ShipinkPage` (`.items`, `.total`, `.hasMore`); `limit` is at most 100. `all()` is a `Stream` that fetches the pages as you listen:

```dart
await for (final order in shipink.orders.all()) {
  // ...
}
```

The address book can be filtered: `shipink.addresses.list(name: 'Ali', phone: '905321234567')`.

## Errors

Everything the SDK throws is a `ShipinkException` (a wrong argument, such as an empty id, is an `ArgumentError`):

| Exception | When |
|---|---|
| `ShipinkApiException` | The API answered with an error |
| `ShipinkAuthException` | Wrong username or password (a `ShipinkApiException`) |
| `ShipinkTimeoutException` | The time limit ran out |
| `ShipinkConnectionException` | The API could not be reached, or the connection broke |

```dart
try {
  await shipink.shipments.create(request);
} on ShipinkApiException catch (e) {
  if (e.code == ErrorCode.invalidInput) {
    for (final detail in e.details) {
      print('${detail.field}: ${detail.error}');
    }
    print(e.carrierError); // the carrier's own message, when there is one
  } else {
    rethrow;
  }
}
```

Branch on `e.code` (`ErrorCode`), not on the message: the message is localized. `e.status` is the HTTP status and `e.body` the start of the raw answer.

## Creating shipments safely

`shipments.create` waits for the carrier (up to 45 seconds) and is **not idempotent**.

- The SDK repeats it only when the API answers `CARRIER_UNAVAILABLE` or `SHIPMENT_CARRIER_REQUEST_TIMEOUT`. In those cases no shipment was created and any charge was reverted.
- If it ends in a `ShipinkTimeoutException` or a `ShipinkConnectionException`, the shipment **may exist**. Look for your order in `shipments.list()` before you send it again, or you may buy a second label. On a phone this happens: the app goes to the background or the network changes mid-request.
- Cash on delivery: set `payment: ShipmentPayment(type: PaymentType.codCash, amount: 599.80, currency: 'TRY')`. Pass `paymentType: [PaymentType.codCash]` to `rates.calculate` to list only the services that support it.
- Returns: `direction: Direction.incoming`.

## Good to know

- Prices exclude VAT. On Shipink agreements `carrierService.charge` (or `chargeTry`) is what is debited from your balance.
- A rate price of `0` means "no price for this route", not free. Check `rate.hasPrice`.
- `deliveryTime` is in hours.
- A label link returns 404 until `label.isReady`.
- Tracking status codes are in `TrackingStatusCode`.
- Flutter web: the SDK itself has nothing that stops it from running in a browser, but the browser only lets a page call the API if the API allows that page's origin. This has not been tried.

## Options

| Argument | Default | |
|---|---|---|
| `environment` | `ShipinkEnvironment.production` | `ShipinkEnvironment.test` is `https://api.dev.shipink.io` |
| `baseUrl` | – | Overrides `environment` |
| `timeout` | 30 s | The time limit of one request |
| `shipmentTimeout` | 60 s | The same for `shipments.create`; keep it above 45 s |
| `maxRetries` | 2 | Reads on network / gateway errors, and anything the API marks retryable. `0` turns it off |
| `tokenStore` | – | Keeps the token while the app is closed |
| `httpClient` | `http.Client()` | Your own `package:http` client, for a proxy, logging or `cronet_http` / `cupertino_http`. You close it |

## Development

```
dart pub get
dart analyze
dart test
```

The tests run in memory, plus a few against a server on localhost. They make no calls to Shipink.

## License

[MIT](LICENSE)
