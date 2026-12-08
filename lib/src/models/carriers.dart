import '../json.dart';
import 'common.dart';

class Carrier {
  Carrier({
    this.id,
    this.name,
    this.logoUrl,
    this.phone,
    this.availableServices,
  });

  factory Carrier.fromJson(Map<String, dynamic> json) => Carrier(
        id: asString(json['id']),
        name: asString(json['name']),
        logoUrl: asString(json['logo_url']),
        phone: asString(json['phone']),
        availableServices: asList(json['available_services'], asString),
      );

  String? id;

  String? name;

  String? logoUrl;

  String? phone;

  List<String>? availableServices;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        if (name != null) 'name': name,
        if (logoUrl != null) 'logo_url': logoUrl,
        if (phone != null) 'phone': phone,
        if (availableServices != null) 'available_services': availableServices,
      };
}

class CarrierService {
  CarrierService({
    this.id,
    this.carrierId,
    this.name,
    this.deliveryTime,
    this.description,
    this.rateEndpointAvailable,
    this.conditions,
  });

  factory CarrierService.fromJson(Map<String, dynamic> json) => CarrierService(
        id: asString(json['id']),
        carrierId: asString(json['carrier_id']),
        name: asString(json['name']),
        deliveryTime: asInt(json['delivery_time']),
        description: asString(json['description']),
        rateEndpointAvailable: asBool(json['rate_endpoint_available']),
        conditions:
            asObject(json['conditions'], CarrierServiceConditions.fromJson),
      );

  String? id;

  String? carrierId;

  String? name;

  /// Hours.
  int? deliveryTime;

  String? description;

  bool? rateEndpointAvailable;

  CarrierServiceConditions? conditions;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        if (carrierId != null) 'carrier_id': carrierId,
        if (name != null) 'name': name,
        if (deliveryTime != null) 'delivery_time': deliveryTime,
        if (description != null) 'description': description,
        if (rateEndpointAvailable != null)
          'rate_endpoint_available': rateEndpointAvailable,
        if (conditions != null) 'conditions': conditions!.toJson(),
      };
}

class CarrierServiceConditions {
  CarrierServiceConditions({
    this.desi,
    this.location,
  });

  factory CarrierServiceConditions.fromJson(Map<String, dynamic> json) =>
      CarrierServiceConditions(
        desi: asObject(json['desi'], DesiRange.fromJson),
        location: asList(json['location'], (item) => item),
      );

  DesiRange? desi;

  /// Supported locations, as raw JSON.
  List<Object>? location;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (desi != null) 'desi': desi!.toJson(),
        if (location != null) 'location': location,
      };
}

class DesiRange {
  DesiRange({
    this.min,
    this.max,
  });

  factory DesiRange.fromJson(Map<String, dynamic> json) => DesiRange(
        min: asDouble(json['min']),
        max: asDouble(json['max']),
      );

  double? min;

  double? max;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (min != null) 'min': min,
        if (max != null) 'max': max,
      };
}

class CarrierAccountService {
  CarrierAccountService({
    this.id,
    this.currency,
    this.labelSupport,
    this.returnSupport,
    this.paymentType,
    this.heavyLoadFees,
  });

  factory CarrierAccountService.fromJson(Map<String, dynamic> json) =>
      CarrierAccountService(
        id: asString(json['id']),
        currency: asString(json['currency']),
        labelSupport: asBool(json['label_support']),
        returnSupport: asBool(json['return_support']),
        paymentType:
            asObject(json['payment_type'], PaymentTypeSupport.fromJson),
        heavyLoadFees: asList(json['heavy_load_fees'],
            (item) => asObject(item, HeavyLoadFee.fromJson)),
      );

  String? id;

  String? currency;

  bool? labelSupport;

  bool? returnSupport;

  PaymentTypeSupport? paymentType;

  /// Surcharge brackets, excluding VAT.
  List<HeavyLoadFee>? heavyLoadFees;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        if (currency != null) 'currency': currency,
        if (labelSupport != null) 'label_support': labelSupport,
        if (returnSupport != null) 'return_support': returnSupport,
        if (paymentType != null) 'payment_type': paymentType!.toJson(),
        if (heavyLoadFees != null)
          'heavy_load_fees': [for (final item in heavyLoadFees!) item.toJson()],
      };
}

class HeavyLoadFee {
  HeavyLoadFee({
    this.minKg,
    this.maxKg,
    this.minDesi,
    this.maxDesi,
    this.price,
  });

  factory HeavyLoadFee.fromJson(Map<String, dynamic> json) => HeavyLoadFee(
        minKg: asDouble(json['min_kg']),
        maxKg: asDouble(json['max_kg']),
        minDesi: asDouble(json['min_desi']),
        maxDesi: asDouble(json['max_desi']),
        price: asDouble(json['price']),
      );

  double? minKg;

  double? maxKg;

  double? minDesi;

  double? maxDesi;

  double? price;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (minKg != null) 'min_kg': minKg,
        if (maxKg != null) 'max_kg': maxKg,
        if (minDesi != null) 'min_desi': minDesi,
        if (maxDesi != null) 'max_desi': maxDesi,
        if (price != null) 'price': price,
      };
}

class CarrierAccount {
  CarrierAccount({
    this.id,
    this.userId,
    this.provider,
    this.carrierId,
    this.description,
    this.warehouseId,
    this.status,
    this.settings,
    this.carrierServices,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  factory CarrierAccount.fromJson(Map<String, dynamic> json) => CarrierAccount(
        id: asString(json['id']),
        userId: asString(json['user_id']),
        provider: asString(json['provider']),
        carrierId: asString(json['carrier_id']),
        description: asString(json['description']),
        warehouseId: asString(json['warehouse_id']),
        status: asString(json['status']),
        settings: asObject(json['settings'], CarrierAccountSettings.fromJson),
        carrierServices: asList(json['carrier_services'],
            (item) => asObject(item, CarrierAccountService.fromJson)),
        createdAt: asDate(json['created_at']),
        updatedAt: asDate(json['updated_at']),
        deletedAt: asDate(json['deleted_at']),
      );

  String? id;

  String? userId;

  /// See [AgreementProvider].
  String? provider;

  String? carrierId;

  String? description;

  String? warehouseId;

  /// Active or passive.
  String? status;

  CarrierAccountSettings? settings;

  List<CarrierAccountService>? carrierServices;

  DateTime? createdAt;

  DateTime? updatedAt;

  DateTime? deletedAt;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        if (userId != null) 'user_id': userId,
        if (provider != null) 'provider': provider,
        if (carrierId != null) 'carrier_id': carrierId,
        if (description != null) 'description': description,
        if (warehouseId != null) 'warehouse_id': warehouseId,
        if (status != null) 'status': status,
        if (settings != null) 'settings': settings!.toJson(),
        if (carrierServices != null)
          'carrier_services': [
            for (final item in carrierServices!) item.toJson()
          ],
        if (createdAt != null)
          'created_at': createdAt!.toUtc().toIso8601String(),
        if (updatedAt != null)
          'updated_at': updatedAt!.toUtc().toIso8601String(),
        if (deletedAt != null)
          'deleted_at': deletedAt!.toUtc().toIso8601String(),
      };
}

class CarrierAccountSettings {
  CarrierAccountSettings({
    this.isMarketplace,
    this.denominator,
    this.label,
  });

  factory CarrierAccountSettings.fromJson(Map<String, dynamic> json) =>
      CarrierAccountSettings(
        isMarketplace: asBool(json['is_marketplace']),
        denominator: asDouble(json['denominator']),
        label: asObject(json['label'], LabelSettings.fromJson),
      );

  bool? isMarketplace;

  double? denominator;

  LabelSettings? label;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (isMarketplace != null) 'is_marketplace': isMarketplace,
        if (denominator != null) 'denominator': denominator,
        if (label != null) 'label': label!.toJson(),
      };
}

class LabelSettings {
  LabelSettings({
    this.size,
    this.note,
  });

  factory LabelSettings.fromJson(Map<String, dynamic> json) => LabelSettings(
        size: asString(json['size']),
        note: asString(json['note']),
      );

  String? size;

  /// Free text printed on the label.
  String? note;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (size != null) 'size': size,
        if (note != null) 'note': note,
      };
}
