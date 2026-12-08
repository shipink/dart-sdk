import '../json.dart';
import 'common.dart';
import 'constants.dart';

class RateRecipient {
  RateRecipient({
    this.city,
    this.countryCode,
    this.state,
    this.stateCode,
    this.zip,
  });

  factory RateRecipient.fromJson(Map<String, dynamic> json) => RateRecipient(
        city: asString(json['city']),
        countryCode: asString(json['country_code']),
        state: asString(json['state']),
        stateCode: asString(json['state_code']),
        zip: asString(json['zip']),
      );

  String? city;

  String? countryCode;

  String? state;

  String? stateCode;

  String? zip;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (city != null) 'city': city,
        if (countryCode != null) 'country_code': countryCode,
        if (state != null) 'state': state,
        if (stateCode != null) 'state_code': stateCode,
        if (zip != null) 'zip': zip,
      };
}

/// The body of POST /rates. Warehouse id, recipient and packages are required.
class RateRequest {
  RateRequest({
    this.paymentType,
    this.packages,
    this.recipient,
    this.warehouseId,
    this.isReturn,
    this.incoterm,
    this.salesChannelAccountId,
  });

  factory RateRequest.fromJson(Map<String, dynamic> json) => RateRequest(
        paymentType: asList(json['payment_type'], asString),
        packages: asList(
            json['packages'], (item) => asObject(item, Package.fromJson)),
        recipient: asList(json['recipient'],
            (item) => asObject(item, RateRecipient.fromJson)),
        warehouseId: asString(json['warehouse_id']),
        isReturn: asBool(json['is_return']),
        incoterm: asString(json['incoterm']),
        salesChannelAccountId: asString(json['sales_channel_account_id']),
      );

  /// List only the services that support these payment types; see [PaymentType].
  List<String>? paymentType;

  List<Package>? packages;

  /// A list in the API; put one recipient in it.
  List<RateRecipient>? recipient;

  String? warehouseId;

  bool? isReturn;

  /// International shipments only; see [Incoterm].
  String? incoterm;

  /// For marketplace orders (e.g. Trendyol).
  String? salesChannelAccountId;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (paymentType != null) 'payment_type': paymentType,
        if (packages != null)
          'packages': [for (final item in packages!) item.toJson()],
        if (recipient != null)
          'recipient': [for (final item in recipient!) item.toJson()],
        if (warehouseId != null) 'warehouse_id': warehouseId,
        if (isReturn != null) 'is_return': isReturn,
        if (incoterm != null) 'incoterm': incoterm,
        if (salesChannelAccountId != null)
          'sales_channel_account_id': salesChannelAccountId,
      };
}

class Rate {
  Rate({
    this.id,
    this.carrierId,
    this.carrierAccountId,
    this.carrierService,
    this.cheapest,
    this.fastest,
    this.customerPreference,
    this.carrierDegraded,
  });

  factory Rate.fromJson(Map<String, dynamic> json) => Rate(
        id: asString(json['id']),
        carrierId: asString(json['carrier_id']),
        carrierAccountId: asString(json['carrier_account_id']),
        carrierService:
            asObject(json['carrier_service'], RateCarrierService.fromJson),
        cheapest: asBool(json['cheapest']),
        fastest: asBool(json['fastest']),
        customerPreference: asBool(json['customer_preference']),
        carrierDegraded: asBool(json['carrier_degraded']),
      );

  /// False when the price is 0, which means "no price for this route", not free.
  bool get hasPrice => (carrierService?.price ?? 0) > 0;

  /// True for a Shipink agreement, which needs a card id on the shipment.
  bool get requiresCard =>
      carrierService?.provider == AgreementProvider.shipink;

  String? id;

  String? carrierId;

  /// Pass to ShipmentCreateRequest.
  String? carrierAccountId;

  RateCarrierService? carrierService;

  bool? cheapest;

  bool? fastest;

  /// The option the buyer chose at checkout.
  bool? customerPreference;

  /// Label creation at this carrier is failing.
  bool? carrierDegraded;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        if (carrierId != null) 'carrier_id': carrierId,
        if (carrierAccountId != null) 'carrier_account_id': carrierAccountId,
        if (carrierService != null) 'carrier_service': carrierService!.toJson(),
        if (cheapest != null) 'cheapest': cheapest,
        if (fastest != null) 'fastest': fastest,
        if (customerPreference != null)
          'customer_preference': customerPreference,
        if (carrierDegraded != null) 'carrier_degraded': carrierDegraded,
      };
}

class RateCarrierService {
  RateCarrierService({
    this.id,
    this.name,
    this.price,
    this.currency,
    this.deliveryTime,
    this.provider,
    this.isMarketplace,
    this.priceTry,
    this.charge,
    this.chargeTry,
  });

  factory RateCarrierService.fromJson(Map<String, dynamic> json) =>
      RateCarrierService(
        id: asString(json['id']),
        name: asString(json['name']),
        price: asDouble(json['price']),
        currency: asString(json['currency']),
        deliveryTime: asInt(json['delivery_time']),
        provider: asString(json['provider']),
        isMarketplace: asBool(json['is_marketplace']),
        priceTry: asDouble(json['price_try']),
        charge: asDouble(json['charge']),
        chargeTry: asDouble(json['charge_try']),
      );

  /// Pass to ShipmentCreateRequest.carrierServiceId.
  String? id;

  String? name;

  /// Excluding VAT; 0 means no price for this route.
  double? price;

  String? currency;

  /// Hours.
  int? deliveryTime;

  /// See [AgreementProvider].
  String? provider;

  bool? isMarketplace;

  /// Price in TRY, for USD/EUR-priced Shipink agreements.
  double? priceTry;

  /// Debited from your Shipink balance; Shipink agreements only.
  double? charge;

  /// Charge in TRY, for USD/EUR-priced Shipink agreements.
  double? chargeTry;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        if (name != null) 'name': name,
        if (price != null) 'price': price,
        if (currency != null) 'currency': currency,
        if (deliveryTime != null) 'delivery_time': deliveryTime,
        if (provider != null) 'provider': provider,
        if (isMarketplace != null) 'is_marketplace': isMarketplace,
        if (priceTry != null) 'price_try': priceTry,
        if (charge != null) 'charge': charge,
        if (chargeTry != null) 'charge_try': chargeTry,
      };
}
