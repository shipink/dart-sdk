import '../json.dart';

class PaymentCard {
  PaymentCard({
    this.id,
    this.type,
    this.name,
    this.cardNumber,
    this.expireYear,
    this.expireMonth,
    this.holderName,
    this.isDefault,
  });

  factory PaymentCard.fromJson(Map<String, dynamic> json) => PaymentCard(
        id: asString(json['id']),
        type: asString(json['type']),
        name: asString(json['name']),
        cardNumber: asString(json['card_number']),
        expireYear: asString(json['expire_year']),
        expireMonth: asString(json['expire_month']),
        holderName: asString(json['holder_name']),
        isDefault: asBool(json['default']),
      );

  /// Pass as ShipmentCreateRequest.cardId on Shipink agreements.
  String? id;

  String? type;

  String? name;

  /// Masked.
  String? cardNumber;

  String? expireYear;

  String? expireMonth;

  String? holderName;

  bool? isDefault;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        if (type != null) 'type': type,
        if (name != null) 'name': name,
        if (cardNumber != null) 'card_number': cardNumber,
        if (expireYear != null) 'expire_year': expireYear,
        if (expireMonth != null) 'expire_month': expireMonth,
        if (holderName != null) 'holder_name': holderName,
        if (isDefault != null) 'default': isDefault,
      };
}
