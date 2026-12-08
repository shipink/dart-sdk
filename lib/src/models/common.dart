import '../json.dart';

/// A postal address. Street, city, state, zip and country code are required wherever an address is sent.
class Address {
  Address({
    this.street,
    this.city,
    this.cityCode,
    this.state,
    this.stateCode,
    this.zip,
    this.country,
    this.countryCode,
    this.taxId,
    this.externalId,
    this.status,
  });

  factory Address.fromJson(Map<String, dynamic> json) => Address(
        street: asString(json['street']),
        city: asString(json['city']),
        cityCode: asString(json['city_code']),
        state: asString(json['state']),
        stateCode: asString(json['state_code']),
        zip: asString(json['zip']),
        country: asString(json['country']),
        countryCode: asString(json['country_code']),
        taxId: asString(json['tax_id']),
        externalId: asString(json['external_id']),
        status: asString(json['status']),
      );

  String? street;

  /// District, e.g. Maltepe.
  String? city;

  String? cityCode;

  /// Province, e.g. İstanbul.
  String? state;

  String? stateCode;

  String? zip;

  String? country;

  /// ISO 3166-1 alpha-2, e.g. TR.
  String? countryCode;

  String? taxId;

  String? externalId;

  /// Address validation status.
  String? status;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (street != null) 'street': street,
        if (city != null) 'city': city,
        if (cityCode != null) 'city_code': cityCode,
        if (state != null) 'state': state,
        if (stateCode != null) 'state_code': stateCode,
        if (zip != null) 'zip': zip,
        if (country != null) 'country': country,
        if (countryCode != null) 'country_code': countryCode,
        if (taxId != null) 'tax_id': taxId,
        if (externalId != null) 'external_id': externalId,
        if (status != null) 'status': status,
      };
}

class Email {
  Email({
    this.main,
    this.work,
  });

  factory Email.fromJson(Map<String, dynamic> json) => Email(
        main: asString(json['main']),
        work: asString(json['work']),
      );

  String? main;

  String? work;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (main != null) 'main': main,
        if (work != null) 'work': work,
      };
}

class Phone {
  Phone({
    this.main,
    this.work,
    this.cell,
    this.code,
  });

  factory Phone.fromJson(Map<String, dynamic> json) => Phone(
        main: asString(json['main']),
        work: asString(json['work']),
        cell: asString(json['cell']),
        code: asString(json['code']),
      );

  /// With country code, e.g. 905321234567.
  String? main;

  String? work;

  String? cell;

  String? code;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (main != null) 'main': main,
        if (work != null) 'work': work,
        if (cell != null) 'cell': cell,
        if (code != null) 'code': code,
      };
}

class Dimensions {
  Dimensions({
    this.length,
    this.width,
    this.height,
  });

  factory Dimensions.fromJson(Map<String, dynamic> json) => Dimensions(
        length: asDouble(json['length']),
        width: asDouble(json['width']),
        height: asDouble(json['height']),
      );

  double? length;

  double? width;

  double? height;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (length != null) 'length': length,
        if (width != null) 'width': width,
        if (height != null) 'height': height,
      };
}

/// One parcel. Weight and weight unit are required; send the dimensions too, because volumetric weight usually decides the price.
class Package {
  Package({
    this.weight,
    this.weightUnit,
    this.length,
    this.width,
    this.height,
    this.dimensionUnit,
  });

  factory Package.fromJson(Map<String, dynamic> json) => Package(
        weight: asDouble(json['weight']),
        weightUnit: asString(json['weight_unit']),
        length: asDouble(json['length']),
        width: asDouble(json['width']),
        height: asDouble(json['height']),
        dimensionUnit: asString(json['dimension_unit']),
      );

  /// A package in kilograms and centimetres.
  Package.of(
      {required double weightKg,
      required double lengthCm,
      required double widthCm,
      required double heightCm})
      : weight = weightKg,
        weightUnit = 'kg',
        length = lengthCm,
        width = widthCm,
        height = heightCm,
        dimensionUnit = 'cm';

  double? weight;

  /// Kg or lb.
  String? weightUnit;

  double? length;

  double? width;

  double? height;

  /// Cm or in.
  String? dimensionUnit;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (weight != null) 'weight': weight,
        if (weightUnit != null) 'weight_unit': weightUnit,
        if (length != null) 'length': length,
        if (width != null) 'width': width,
        if (height != null) 'height': height,
        if (dimensionUnit != null) 'dimension_unit': dimensionUnit,
      };
}

/// Which payment types a carrier service supports.
class PaymentTypeSupport {
  PaymentTypeSupport({
    this.sender,
    this.recipient,
    this.codCash,
    this.codCredit,
  });

  factory PaymentTypeSupport.fromJson(Map<String, dynamic> json) =>
      PaymentTypeSupport(
        sender: asBool(json['sender']),
        recipient: asBool(json['recipient']),
        codCash: asBool(json['cod_cash']),
        codCredit: asBool(json['cod_credit']),
      );

  bool? sender;

  bool? recipient;

  bool? codCash;

  bool? codCredit;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (sender != null) 'sender': sender,
        if (recipient != null) 'recipient': recipient,
        if (codCash != null) 'cod_cash': codCash,
        if (codCredit != null) 'cod_credit': codCredit,
      };
}
