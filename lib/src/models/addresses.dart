import '../json.dart';
import 'common.dart';

class AddressBilling {
  AddressBilling({
    this.name,
    this.surname,
    this.phone,
    this.email,
    this.taxId,
    this.company,
    this.externalId,
    this.address,
  });

  factory AddressBilling.fromJson(Map<String, dynamic> json) => AddressBilling(
        name: asString(json['name']),
        surname: asString(json['surname']),
        phone: asString(json['phone']),
        email: asString(json['email']),
        taxId: asString(json['tax_id']),
        company: asString(json['company']),
        externalId: asString(json['external_id']),
        address: asObject(json['address'], Address.fromJson),
      );

  String? name;

  String? surname;

  String? phone;

  String? email;

  String? taxId;

  String? company;

  String? externalId;

  Address? address;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (name != null) 'name': name,
        if (surname != null) 'surname': surname,
        if (phone != null) 'phone': phone,
        if (email != null) 'email': email,
        if (taxId != null) 'tax_id': taxId,
        if (company != null) 'company': company,
        if (externalId != null) 'external_id': externalId,
        if (address != null) 'address': address!.toJson(),
      };
}

class AddressBookEntry {
  AddressBookEntry({
    this.id,
    this.userId,
    this.name,
    this.company,
    this.taxId,
    this.salesChannelCustomerId,
    this.phone,
    this.email,
    this.address,
    this.billing,
  });

  factory AddressBookEntry.fromJson(Map<String, dynamic> json) =>
      AddressBookEntry(
        id: asString(json['id']),
        userId: asString(json['user_id']),
        name: asString(json['name']),
        company: asString(json['company']),
        taxId: asString(json['tax_id']),
        salesChannelCustomerId: asString(json['sales_channel_customer_id']),
        phone: asObject(json['phone'], Phone.fromJson),
        email: asObject(json['email'], Email.fromJson),
        address: asObject(json['address'], Address.fromJson),
        billing: asObject(json['billing'], AddressBilling.fromJson),
      );

  String? id;

  String? userId;

  String? name;

  String? company;

  String? taxId;

  String? salesChannelCustomerId;

  Phone? phone;

  Email? email;

  Address? address;

  AddressBilling? billing;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        if (userId != null) 'user_id': userId,
        if (name != null) 'name': name,
        if (company != null) 'company': company,
        if (taxId != null) 'tax_id': taxId,
        if (salesChannelCustomerId != null)
          'sales_channel_customer_id': salesChannelCustomerId,
        if (phone != null) 'phone': phone!.toJson(),
        if (email != null) 'email': email!.toJson(),
        if (address != null) 'address': address!.toJson(),
        if (billing != null) 'billing': billing!.toJson(),
      };
}

/// The body of POST /addresses and PUT /addresses/{id}. Creating needs a name and an address with street, city, state and country code. On update, fields left null are not changed.
class AddressBookRequest {
  AddressBookRequest({
    this.name,
    this.company,
    this.taxId,
    this.salesChannelCustomerId,
    this.phone,
    this.email,
    this.address,
    this.billing,
  });

  factory AddressBookRequest.fromJson(Map<String, dynamic> json) =>
      AddressBookRequest(
        name: asString(json['name']),
        company: asString(json['company']),
        taxId: asString(json['tax_id']),
        salesChannelCustomerId: asString(json['sales_channel_customer_id']),
        phone: asObject(json['phone'], Phone.fromJson),
        email: asObject(json['email'], Email.fromJson),
        address: asObject(json['address'], Address.fromJson),
        billing: asObject(json['billing'], AddressBilling.fromJson),
      );

  String? name;

  String? company;

  String? taxId;

  String? salesChannelCustomerId;

  Phone? phone;

  Email? email;

  Address? address;

  AddressBilling? billing;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (name != null) 'name': name,
        if (company != null) 'company': company,
        if (taxId != null) 'tax_id': taxId,
        if (salesChannelCustomerId != null)
          'sales_channel_customer_id': salesChannelCustomerId,
        if (phone != null) 'phone': phone!.toJson(),
        if (email != null) 'email': email!.toJson(),
        if (address != null) 'address': address!.toJson(),
        if (billing != null) 'billing': billing!.toJson(),
      };
}
