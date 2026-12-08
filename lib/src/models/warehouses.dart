import '../json.dart';
import 'common.dart';

class Company {
  Company({
    this.name,
    this.taxId,
    this.taxOffice,
  });

  factory Company.fromJson(Map<String, dynamic> json) => Company(
        name: asString(json['name']),
        taxId: asString(json['tax_id']),
        taxOffice: asString(json['tax_office']),
      );

  String? name;

  String? taxId;

  String? taxOffice;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (name != null) 'name': name,
        if (taxId != null) 'tax_id': taxId,
        if (taxOffice != null) 'tax_office': taxOffice,
      };
}

/// The body of POST /warehouses (name, person name, phone and address required) and PUT /warehouses/{id} (null fields are not sent).
class WarehouseRequest {
  WarehouseRequest({
    this.name,
    this.personName,
    this.company,
    this.phone,
    this.email,
    this.address,
  });

  factory WarehouseRequest.fromJson(Map<String, dynamic> json) =>
      WarehouseRequest(
        name: asString(json['name']),
        personName: asString(json['person_name']),
        company: asObject(json['company'], Company.fromJson),
        phone: asObject(json['phone'], Phone.fromJson),
        email: asObject(json['email'], Email.fromJson),
        address: asObject(json['address'], Address.fromJson),
      );

  String? name;

  String? personName;

  Company? company;

  Phone? phone;

  Email? email;

  Address? address;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (name != null) 'name': name,
        if (personName != null) 'person_name': personName,
        if (company != null) 'company': company!.toJson(),
        if (phone != null) 'phone': phone!.toJson(),
        if (email != null) 'email': email!.toJson(),
        if (address != null) 'address': address!.toJson(),
      };
}

/// A sender address.
class Warehouse {
  Warehouse({
    this.id,
    this.userId,
    this.name,
    this.personName,
    this.company,
    this.phone,
    this.email,
    this.address,
    this.isDefault,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  factory Warehouse.fromJson(Map<String, dynamic> json) => Warehouse(
        id: asString(json['id']),
        userId: asString(json['user_id']),
        name: asString(json['name']),
        personName: asString(json['person_name']),
        company: asObject(json['company'], Company.fromJson),
        phone: asObject(json['phone'], Phone.fromJson),
        email: asObject(json['email'], Email.fromJson),
        address: asObject(json['address'], Address.fromJson),
        isDefault: asBool(json['default']),
        createdAt: asDate(json['created_at']),
        updatedAt: asDate(json['updated_at']),
        deletedAt: asDate(json['deleted_at']),
      );

  String? id;

  String? userId;

  String? name;

  String? personName;

  Company? company;

  Phone? phone;

  Email? email;

  Address? address;

  bool? isDefault;

  DateTime? createdAt;

  DateTime? updatedAt;

  DateTime? deletedAt;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        if (userId != null) 'user_id': userId,
        if (name != null) 'name': name,
        if (personName != null) 'person_name': personName,
        if (company != null) 'company': company!.toJson(),
        if (phone != null) 'phone': phone!.toJson(),
        if (email != null) 'email': email!.toJson(),
        if (address != null) 'address': address!.toJson(),
        if (isDefault != null) 'default': isDefault,
        if (createdAt != null)
          'created_at': createdAt!.toUtc().toIso8601String(),
        if (updatedAt != null)
          'updated_at': updatedAt!.toUtc().toIso8601String(),
        if (deletedAt != null)
          'deleted_at': deletedAt!.toUtc().toIso8601String(),
      };
}
