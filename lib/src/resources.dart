import 'models/addresses.dart';
import 'models/cards.dart';
import 'models/carriers.dart';
import 'models/orders.dart';
import 'models/rates.dart';
import 'models/shipments.dart';
import 'models/trackings.dart';
import 'models/warehouses.dart';
import 'page.dart';
import 'transport.dart';

/// Orders: what the customer bought and where it goes.
class Orders {
  Orders(this._transport);

  final Transport _transport;

  /// One page of orders. [limit] is at most 100.
  Future<ShipinkPage<Order>> list({int page = 1, int limit = 10}) =>
      _transport.page('/orders', page, limit, Order.fromJson);

  /// Every order, fetched page by page as you listen.
  Stream<Order> all() => _transport.all('/orders', Order.fromJson);

  Future<Order> get(String id) async =>
      _transport.one('GET', Transport.id('/orders', id), Order.fromJson);

  Future<Order> create(OrderCreateRequest order) =>
      _transport.one('POST', '/orders', Order.fromJson, body: order.toJson());

  /// Changes the fields that are set in [changes].
  Future<Order> update(String id, OrderUpdateRequest changes) async =>
      _transport.one(
        'PUT',
        Transport.id('/orders', id),
        Order.fromJson,
        body: changes.toJson(),
      );

  Future<void> delete(String id) async =>
      _transport.delete(Transport.id('/orders', id));
}

/// Shipments and their labels.
class Shipments {
  Shipments(this._transport);

  final Transport _transport;

  /// One page of shipments. [limit] is at most 100.
  Future<ShipinkPage<Shipment>> list({int page = 1, int limit = 10}) =>
      _transport.page('/shipments', page, limit, Shipment.fromJson);

  /// Every shipment, fetched page by page as you listen.
  Stream<Shipment> all() => _transport.all('/shipments', Shipment.fromJson);

  Future<Shipment> get(String id) async =>
      _transport.one('GET', Transport.id('/shipments', id), Shipment.fromJson);

  /// Buys the label. It waits for the carrier (up to 45 seconds) and is not
  /// idempotent: after a [ShipinkTimeoutException] or a
  /// [ShipinkConnectionException] the shipment may exist, so look for it in
  /// [list] before you send it again.
  ///
  /// [labelLanguage] is the language of the label, `tr` or `en`.
  Future<Shipment> create(
    ShipmentCreateRequest shipment, {
    String? labelLanguage,
  }) =>
      _transport.one(
        'POST',
        '/shipments',
        Shipment.fromJson,
        body: shipment.toJson(),
        timeout: _transport.shipmentTimeout,
        language: labelLanguage,
      );

  /// Cancels the shipment.
  Future<void> delete(String id) async =>
      _transport.delete(Transport.id('/shipments', id));
}

/// Prices.
class Rates {
  Rates(this._transport);

  final Transport _transport;

  /// What each carrier service would charge. A price of 0 means "no price for
  /// this route"; see [Rate.hasPrice].
  Future<List<Rate>> calculate(RateRequest request) => _transport.list(
        'POST',
        '/rates',
        Rate.fromJson,
        body: request.toJson(),
      );
}

/// Where a shipment is.
class Trackings {
  Trackings(this._transport);

  final Transport _transport;

  /// [id] is `shipment.tracking.id`, not the shipment id.
  Future<Tracking> get(String id) async =>
      _transport.one('GET', Transport.id('/trackings', id), Tracking.fromJson);
}

/// The address book.
class Addresses {
  Addresses(this._transport);

  final Transport _transport;

  /// One page of addresses, optionally only those that match a name, phone or
  /// email. [limit] is at most 100.
  Future<ShipinkPage<AddressBookEntry>> list({
    int page = 1,
    int limit = 10,
    String? name,
    String? phone,
    String? email,
  }) =>
      _transport.page(
        '/addresses',
        page,
        limit,
        AddressBookEntry.fromJson,
        filter: {'name': name, 'phone': phone, 'email': email},
      );

  /// Every address, fetched page by page as you listen.
  Stream<AddressBookEntry> all({String? name, String? phone, String? email}) =>
      _transport.all(
        '/addresses',
        AddressBookEntry.fromJson,
        filter: {'name': name, 'phone': phone, 'email': email},
      );

  Future<AddressBookEntry> get(String id) async => _transport.one(
        'GET',
        Transport.id('/addresses', id),
        AddressBookEntry.fromJson,
      );

  Future<AddressBookEntry> create(AddressBookRequest address) => _transport.one(
        'POST',
        '/addresses',
        AddressBookEntry.fromJson,
        body: address.toJson(),
      );

  /// Changes the fields that are set in [changes].
  Future<AddressBookEntry> update(
          String id, AddressBookRequest changes) async =>
      _transport.one(
        'PUT',
        Transport.id('/addresses', id),
        AddressBookEntry.fromJson,
        body: changes.toJson(),
      );

  Future<void> delete(String id) async =>
      _transport.delete(Transport.id('/addresses', id));
}

/// The addresses you ship from.
class Warehouses {
  Warehouses(this._transport);

  final Transport _transport;

  /// One page of warehouses. [limit] is at most 100.
  Future<ShipinkPage<Warehouse>> list({int page = 1, int limit = 10}) =>
      _transport.page('/warehouses', page, limit, Warehouse.fromJson);

  /// Every warehouse, fetched page by page as you listen.
  Stream<Warehouse> all() => _transport.all('/warehouses', Warehouse.fromJson);

  Future<Warehouse> get(String id) async => _transport.one(
        'GET',
        Transport.id('/warehouses', id),
        Warehouse.fromJson,
      );

  Future<Warehouse> create(WarehouseRequest warehouse) => _transport.one(
        'POST',
        '/warehouses',
        Warehouse.fromJson,
        body: warehouse.toJson(),
      );

  /// Changes the fields that are set in [changes].
  Future<Warehouse> update(String id, WarehouseRequest changes) async =>
      _transport.one(
        'PUT',
        Transport.id('/warehouses', id),
        Warehouse.fromJson,
        body: changes.toJson(),
      );

  Future<void> delete(String id) async =>
      _transport.delete(Transport.id('/warehouses', id));
}

/// The carriers Shipink works with.
class Carriers {
  Carriers(this._transport);

  final Transport _transport;

  Future<List<Carrier>> list() =>
      _transport.list('GET', '/carriers', Carrier.fromJson);
}

/// The services the carriers offer.
class CarrierServices {
  CarrierServices(this._transport);

  final Transport _transport;

  /// The services of one carrier (e.g. `sendeo`), or of all carriers when
  /// [carrierId] is null.
  Future<List<CarrierService>> list({String? carrierId}) {
    var path = '/carrier-services';
    if (carrierId != null && carrierId.isNotEmpty) {
      path += '?carrier_id=${Uri.encodeComponent(carrierId)}';
    }
    return _transport.list('GET', path, CarrierService.fromJson);
  }
}

/// Your carrier accounts: Shipink agreements and your own contracts.
class CarrierAccounts {
  CarrierAccounts(this._transport);

  final Transport _transport;

  /// One page of carrier accounts. [limit] is at most 100.
  Future<ShipinkPage<CarrierAccount>> list({int page = 1, int limit = 10}) =>
      _transport.page(
        '/carrier-accounts',
        page,
        limit,
        CarrierAccount.fromJson,
      );

  /// Every carrier account, fetched page by page as you listen.
  Stream<CarrierAccount> all() =>
      _transport.all('/carrier-accounts', CarrierAccount.fromJson);
}

/// The saved cards that pay for labels on Shipink agreements.
class Cards {
  Cards(this._transport);

  final Transport _transport;

  /// One page of cards. [limit] is at most 100.
  Future<ShipinkPage<PaymentCard>> list({int page = 1, int limit = 10}) =>
      _transport.page('/cards', page, limit, PaymentCard.fromJson);

  /// Every card, fetched page by page as you listen.
  Stream<PaymentCard> all() => _transport.all('/cards', PaymentCard.fromJson);
}
