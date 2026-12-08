// The README quick start as a runnable script. Needs a test account:
//
//     SHIPINK_USERNAME=... SHIPINK_PASSWORD=... dart run example/quickstart.dart

import 'dart:io';

import 'package:shipink/shipink.dart';

Future<void> main() async {
  final shipink = Shipink(
    username: Platform.environment['SHIPINK_USERNAME'] ?? '',
    password: Platform.environment['SHIPINK_PASSWORD'] ?? '',
    environment: ShipinkEnvironment.test,
  );

  try {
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
    final package =
        Package.of(weightKg: 1, lengthCm: 20, widthCm: 15, heightCm: 10);
    final rates = await shipink.rates.calculate(
      RateRequest(
        warehouseId: warehouse.id,
        recipient: [
          RateRecipient(
            city: 'Maltepe',
            state: 'İstanbul',
            zip: '34857',
            countryCode: 'TR',
          ),
        ],
        packages: [package],
      ),
    );
    final priced = rates.where((rate) => rate.hasPrice).toList()
      ..sort(
        (a, b) => a.carrierService!.price!.compareTo(b.carrierService!.price!),
      );
    if (priced.isEmpty) {
      print('No carrier has a price for this route');
      return;
    }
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
    final shipment =
        await shipink.shipments.create(request, labelLanguage: 'tr');
    final labels = shipment.document?.labels ?? [];
    print('label: ${labels.isEmpty ? 'not ready' : labels.first.pdf}');

    // 5. Tracking
    final tracking = await shipink.trackings.get(shipment.tracking!.id!);
    print(tracking.status?.code); // pending, in-transit, delivered ...
  } finally {
    shipink.close();
  }
}
