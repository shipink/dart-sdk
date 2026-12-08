import '../json.dart';
import 'common.dart';

class SalesInvoice {
  SalesInvoice({
    this.id,
    this.no,
    this.date,
    this.url,
  });

  factory SalesInvoice.fromJson(Map<String, dynamic> json) => SalesInvoice(
        id: asString(json['id']),
        no: asString(json['no']),
        date: asDate(json['date']),
        url: asString(json['url']),
      );

  String? id;

  String? no;

  DateTime? date;

  String? url;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        if (no != null) 'no': no,
        if (date != null) 'date': date!.toUtc().toIso8601String(),
        if (url != null) 'url': url,
      };
}

/// The carrier-side identifiers and settings of a shipment.
class ShipmentCarrier {
  ShipmentCarrier({
    this.shipmentId,
    this.trackingUrl,
    this.invoiceId,
    this.waybillId,
    this.carrierId,
    this.carrierServiceId,
    this.carrierAccountId,
    this.shipmentType,
    this.language,
    this.settings,
  });

  factory ShipmentCarrier.fromJson(Map<String, dynamic> json) =>
      ShipmentCarrier(
        shipmentId: asString(json['shipment_id']),
        trackingUrl: asString(json['tracking_url']),
        invoiceId: asString(json['invoice_id']),
        waybillId: asString(json['waybill_id']),
        carrierId: asString(json['carrier_id']),
        carrierServiceId: asString(json['carrier_service_id']),
        carrierAccountId: asString(json['carrier_account_id']),
        shipmentType: asString(json['shipment_type']),
        language: asString(json['language']),
        settings: asObject(json['settings'], ShipmentCarrierSettings.fromJson),
      );

  /// The carrier's own number.
  String? shipmentId;

  String? trackingUrl;

  String? invoiceId;

  String? waybillId;

  String? carrierId;

  String? carrierServiceId;

  String? carrierAccountId;

  String? shipmentType;

  String? language;

  ShipmentCarrierSettings? settings;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (shipmentId != null) 'shipment_id': shipmentId,
        if (trackingUrl != null) 'tracking_url': trackingUrl,
        if (invoiceId != null) 'invoice_id': invoiceId,
        if (waybillId != null) 'waybill_id': waybillId,
        if (carrierId != null) 'carrier_id': carrierId,
        if (carrierServiceId != null) 'carrier_service_id': carrierServiceId,
        if (carrierAccountId != null) 'carrier_account_id': carrierAccountId,
        if (shipmentType != null) 'shipment_type': shipmentType,
        if (language != null) 'language': language,
        if (settings != null) 'settings': settings!.toJson(),
      };
}

class ShipmentCarrierSettings {
  ShipmentCarrierSettings({
    this.systemAccount,
    this.denominator,
    this.isMarketplace,
    this.labelIdRange,
    this.labelSupport,
    this.returnSupport,
    this.paymentType,
  });

  factory ShipmentCarrierSettings.fromJson(Map<String, dynamic> json) =>
      ShipmentCarrierSettings(
        systemAccount: asBool(json['system_account']),
        denominator: asDouble(json['denominator']),
        isMarketplace: asBool(json['is_marketplace']),
        labelIdRange: asString(json['label_id_range']),
        labelSupport: asBool(json['label_support']),
        returnSupport: asBool(json['return_support']),
        paymentType:
            asObject(json['payment_type'], PaymentTypeSupport.fromJson),
      );

  bool? systemAccount;

  double? denominator;

  bool? isMarketplace;

  String? labelIdRange;

  bool? labelSupport;

  bool? returnSupport;

  PaymentTypeSupport? paymentType;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (systemAccount != null) 'system_account': systemAccount,
        if (denominator != null) 'denominator': denominator,
        if (isMarketplace != null) 'is_marketplace': isMarketplace,
        if (labelIdRange != null) 'label_id_range': labelIdRange,
        if (labelSupport != null) 'label_support': labelSupport,
        if (returnSupport != null) 'return_support': returnSupport,
        if (paymentType != null) 'payment_type': paymentType!.toJson(),
      };
}

/// The sender or the recipient of a shipment.
class ShipmentParty {
  ShipmentParty({
    this.id,
    this.name,
    this.taxId,
    this.taxOffice,
    this.company,
    this.email,
    this.phone,
    this.address,
    this.returnAddress,
  });

  factory ShipmentParty.fromJson(Map<String, dynamic> json) => ShipmentParty(
        id: asString(json['id']),
        name: asString(json['name']),
        taxId: asString(json['tax_id']),
        taxOffice: asString(json['tax_office']),
        company: asString(json['company']),
        email: asObject(json['email'], Email.fromJson),
        phone: asObject(json['phone'], Phone.fromJson),
        address: asObject(json['address'], Address.fromJson),
        returnAddress: asObject(json['return_address'], Address.fromJson),
      );

  String? id;

  String? name;

  String? taxId;

  String? taxOffice;

  String? company;

  Email? email;

  Phone? phone;

  Address? address;

  Address? returnAddress;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        if (name != null) 'name': name,
        if (taxId != null) 'tax_id': taxId,
        if (taxOffice != null) 'tax_office': taxOffice,
        if (company != null) 'company': company,
        if (email != null) 'email': email!.toJson(),
        if (phone != null) 'phone': phone!.toJson(),
        if (address != null) 'address': address!.toJson(),
        if (returnAddress != null) 'return_address': returnAddress!.toJson(),
      };
}

class ShipmentItem {
  ShipmentItem({
    this.id,
    this.name,
    this.category,
    this.quantity,
    this.unitPrice,
    this.origin,
    this.hsCode,
    this.sku,
    this.weight,
    this.dimensions,
  });

  factory ShipmentItem.fromJson(Map<String, dynamic> json) => ShipmentItem(
        id: asString(json['id']),
        name: asString(json['name']),
        category: asString(json['category']),
        quantity: asInt(json['quantity']),
        unitPrice: asDouble(json['unit_price']),
        origin: asString(json['origin']),
        hsCode: asString(json['hs_code']),
        sku: asString(json['sku']),
        weight: asDouble(json['weight']),
        dimensions: asObject(json['dimensions'], Dimensions.fromJson),
      );

  String? id;

  String? name;

  String? category;

  int? quantity;

  double? unitPrice;

  String? origin;

  String? hsCode;

  String? sku;

  double? weight;

  Dimensions? dimensions;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        if (name != null) 'name': name,
        if (category != null) 'category': category,
        if (quantity != null) 'quantity': quantity,
        if (unitPrice != null) 'unit_price': unitPrice,
        if (origin != null) 'origin': origin,
        if (hsCode != null) 'hs_code': hsCode,
        if (sku != null) 'sku': sku,
        if (weight != null) 'weight': weight,
        if (dimensions != null) 'dimensions': dimensions!.toJson(),
      };
}

class ShipmentTracking {
  ShipmentTracking({
    this.id,
    this.url,
    this.estimatedDeliveryAt,
    this.updatedAt,
    this.status,
  });

  factory ShipmentTracking.fromJson(Map<String, dynamic> json) =>
      ShipmentTracking(
        id: asString(json['id']),
        url: asString(json['url']),
        estimatedDeliveryAt: asDate(json['estimated_delivery_at']),
        updatedAt: asDate(json['updated_at']),
        status: asString(json['status']),
      );

  /// Pass to trackings.get.
  String? id;

  String? url;

  DateTime? estimatedDeliveryAt;

  DateTime? updatedAt;

  /// See [TrackingStatusCode].
  String? status;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        if (url != null) 'url': url,
        if (estimatedDeliveryAt != null)
          'estimated_delivery_at':
              estimatedDeliveryAt!.toUtc().toIso8601String(),
        if (updatedAt != null)
          'updated_at': updatedAt!.toUtc().toIso8601String(),
        if (status != null) 'status': status,
      };
}

class ShipmentRate {
  ShipmentRate({
    this.estimatedPrice,
    this.estimatedWeight,
    this.estimatedAt,
    this.actualPrice,
    this.actualWeight,
    this.heavyLoadFee,
  });

  factory ShipmentRate.fromJson(Map<String, dynamic> json) => ShipmentRate(
        estimatedPrice: asDouble(json['estimated_price']),
        estimatedWeight: asDouble(json['estimated_weight']),
        estimatedAt: asDate(json['estimated_at']),
        actualPrice: asDouble(json['actual_price']),
        actualWeight: asDouble(json['actual_weight']),
        heavyLoadFee: asDouble(json['heavy_load_fee']),
      );

  /// Excluding VAT.
  double? estimatedPrice;

  double? estimatedWeight;

  DateTime? estimatedAt;

  /// What the carrier reported, excluding VAT.
  double? actualPrice;

  double? actualWeight;

  /// Surcharge, excluding VAT; Shipink agreements only.
  double? heavyLoadFee;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (estimatedPrice != null) 'estimated_price': estimatedPrice,
        if (estimatedWeight != null) 'estimated_weight': estimatedWeight,
        if (estimatedAt != null)
          'estimated_at': estimatedAt!.toUtc().toIso8601String(),
        if (actualPrice != null) 'actual_price': actualPrice,
        if (actualWeight != null) 'actual_weight': actualWeight,
        if (heavyLoadFee != null) 'heavy_load_fee': heavyLoadFee,
      };
}

class ShipmentExtras {
  ShipmentExtras({
    this.signatureConfirmation,
    this.justDocument,
    this.addressValidation,
    this.nightDelivery,
    this.saturdayDelivery,
    this.hasAlcohol,
    this.carbonNeutral,
  });

  factory ShipmentExtras.fromJson(Map<String, dynamic> json) => ShipmentExtras(
        signatureConfirmation: asString(json['signature_confirmation']),
        justDocument: asBool(json['just_document']),
        addressValidation: asBool(json['address_validation']),
        nightDelivery: asBool(json['night_delivery']),
        saturdayDelivery: asBool(json['saturday_delivery']),
        hasAlcohol: asBool(json['has_alcohol']),
        carbonNeutral: asBool(json['carbon_neutral']),
      );

  String? signatureConfirmation;

  bool? justDocument;

  bool? addressValidation;

  bool? nightDelivery;

  bool? saturdayDelivery;

  bool? hasAlcohol;

  bool? carbonNeutral;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (signatureConfirmation != null)
          'signature_confirmation': signatureConfirmation,
        if (justDocument != null) 'just_document': justDocument,
        if (addressValidation != null) 'address_validation': addressValidation,
        if (nightDelivery != null) 'night_delivery': nightDelivery,
        if (saturdayDelivery != null) 'saturday_delivery': saturdayDelivery,
        if (hasAlcohol != null) 'has_alcohol': hasAlcohol,
        if (carbonNeutral != null) 'carbon_neutral': carbonNeutral,
      };
}

class ShipmentLabel {
  ShipmentLabel({
    this.id,
    this.process,
    this.readyAt,
    this.pdf,
    this.png,
    this.zpl,
  });

  factory ShipmentLabel.fromJson(Map<String, dynamic> json) => ShipmentLabel(
        id: asString(json['id']),
        process: asString(json['process']),
        readyAt: asDate(json['ready_at']),
        pdf: asString(json['pdf']),
        png: asString(json['png']),
        zpl: asString(json['zpl']),
      );

  /// Whether the label can be downloaded.
  bool get isReady => process == 'ready';

  String? id;

  /// "ready" once it can be downloaded.
  String? process;

  DateTime? readyAt;

  /// Returns 404 until the label is ready.
  String? pdf;

  String? png;

  String? zpl;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        if (process != null) 'process': process,
        if (readyAt != null) 'ready_at': readyAt!.toUtc().toIso8601String(),
        if (pdf != null) 'pdf': pdf,
        if (png != null) 'png': png,
        if (zpl != null) 'zpl': zpl,
      };
}

class DocumentLink {
  DocumentLink({
    this.url,
  });

  factory DocumentLink.fromJson(Map<String, dynamic> json) => DocumentLink(
        url: asString(json['url']),
      );

  String? url;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (url != null) 'url': url,
      };
}

class ShipmentDocument {
  ShipmentDocument({
    this.labels,
    this.customsDeclaration,
    this.salesInvoice,
    this.proforma,
    this.etgbForm,
  });

  factory ShipmentDocument.fromJson(Map<String, dynamic> json) =>
      ShipmentDocument(
        labels: asList(
            json['labels'], (item) => asObject(item, ShipmentLabel.fromJson)),
        customsDeclaration:
            asObject(json['customs_declaration'], DocumentLink.fromJson),
        salesInvoice: asObject(json['sales_invoice'], SalesInvoice.fromJson),
        proforma: json['proforma'],
        etgbForm: asObject(json['etgb_form'], DocumentLink.fromJson),
      );

  List<ShipmentLabel>? labels;

  DocumentLink? customsDeclaration;

  SalesInvoice? salesInvoice;

  Object? proforma;

  /// Exports from Turkey only.
  DocumentLink? etgbForm;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (labels != null)
          'labels': [for (final item in labels!) item.toJson()],
        if (customsDeclaration != null)
          'customs_declaration': customsDeclaration!.toJson(),
        if (salesInvoice != null) 'sales_invoice': salesInvoice!.toJson(),
        if (proforma != null) 'proforma': proforma,
        if (etgbForm != null) 'etgb_form': etgbForm!.toJson(),
      };
}

/// Who pays, or what is collected on delivery. Set it on a shipment to make it cash on delivery.
class ShipmentPayment {
  ShipmentPayment({
    this.currency,
    this.amount,
    this.type,
  });

  factory ShipmentPayment.fromJson(Map<String, dynamic> json) =>
      ShipmentPayment(
        currency: asString(json['currency']),
        amount: asDouble(json['amount']),
        type: asString(json['type']),
      );

  /// Defaults to the order currency.
  String? currency;

  /// Amount to collect from the recipient.
  double? amount;

  /// See [PaymentType].
  String? type;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (currency != null) 'currency': currency,
        if (amount != null) 'amount': amount,
        if (type != null) 'type': type,
      };
}

/// The customs data of a shipment.
class ShipmentCustoms {
  ShipmentCustoms({this.incoterm, Map<String, Object?>? other})
      : other = other ?? {};

  factory ShipmentCustoms.fromJson(Map<String, dynamic> json) {
    final other = Map<String, Object?>.of(json)..remove('incoterm');
    return ShipmentCustoms(incoterm: asString(json['incoterm']), other: other);
  }

  /// See [Incoterm].
  String? incoterm;

  /// The fields the docs do not describe, as raw JSON.
  Map<String, Object?> other;

  Map<String, dynamic> toJson() => {
        ...other,
        if (incoterm != null) 'incoterm': incoterm,
      };
}

/// The body of POST /shipments. Order id, carrier service id, carrier account id, warehouse id and packages are required.
class ShipmentCreateRequest {
  ShipmentCreateRequest({
    this.orderId,
    this.carrierServiceId,
    this.carrierAccountId,
    this.warehouseId,
    this.direction,
    this.cardId,
    this.packages,
    this.payment,
    this.incoterm,
    this.salesInvoice,
    this.createInvoice,
    this.extras,
  });

  factory ShipmentCreateRequest.fromJson(Map<String, dynamic> json) =>
      ShipmentCreateRequest(
        orderId: asString(json['order_id']),
        carrierServiceId: asString(json['carrier_service_id']),
        carrierAccountId: asString(json['carrier_account_id']),
        warehouseId: asString(json['warehouse_id']),
        direction: asString(json['direction']),
        cardId: asString(json['card_id']),
        packages: asList(
            json['packages'], (item) => asObject(item, Package.fromJson)),
        payment: asObject(json['payment'], ShipmentPayment.fromJson),
        incoterm: asString(json['incoterm']),
        salesInvoice: asObject(json['sales_invoice'], SalesInvoice.fromJson),
        createInvoice: asBool(json['create_invoice']),
        extras: asObject(json['extras'], ShipmentExtras.fromJson),
      );

  String? orderId;

  /// Carrier service id of the chosen rate.
  String? carrierServiceId;

  /// Carrier account id of the chosen rate.
  String? carrierAccountId;

  String? warehouseId;

  /// Outgoing when null; see [Direction].
  String? direction;

  /// Required on Shipink agreements.
  String? cardId;

  List<Package>? packages;

  /// Set for cash on delivery.
  ShipmentPayment? payment;

  /// International shipments only; see [Incoterm].
  String? incoterm;

  SalesInvoice? salesInvoice;

  bool? createInvoice;

  ShipmentExtras? extras;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (orderId != null) 'order_id': orderId,
        if (carrierServiceId != null) 'carrier_service_id': carrierServiceId,
        if (carrierAccountId != null) 'carrier_account_id': carrierAccountId,
        if (warehouseId != null) 'warehouse_id': warehouseId,
        if (direction != null) 'direction': direction,
        if (cardId != null) 'card_id': cardId,
        if (packages != null)
          'packages': [for (final item in packages!) item.toJson()],
        if (payment != null) 'payment': payment!.toJson(),
        if (incoterm != null) 'incoterm': incoterm,
        if (salesInvoice != null) 'sales_invoice': salesInvoice!.toJson(),
        if (createInvoice != null) 'create_invoice': createInvoice,
        if (extras != null) 'extras': extras!.toJson(),
      };
}

class Shipment {
  Shipment({
    this.id,
    this.userId,
    this.orderId,
    this.carrier,
    this.content,
    this.language,
    this.note,
    this.packages,
    this.sender,
    this.recipient,
    this.items,
    this.payment,
    this.customs,
    this.extras,
    this.document,
    this.tracking,
    this.rate,
    this.direction,
    this.source,
    this.isAsync,
    this.createInvoice,
    this.shippedAt,
    this.deliveredAt,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  factory Shipment.fromJson(Map<String, dynamic> json) => Shipment(
        id: asString(json['id']),
        userId: asString(json['user_id']),
        orderId: asString(json['order_id']),
        carrier: asObject(json['carrier'], ShipmentCarrier.fromJson),
        content: asString(json['content']),
        language: asString(json['language']),
        note: asString(json['note']),
        packages: asList(
            json['packages'], (item) => asObject(item, Package.fromJson)),
        sender: asObject(json['sender'], ShipmentParty.fromJson),
        recipient: asObject(json['recipient'], ShipmentParty.fromJson),
        items: asList(
            json['items'], (item) => asObject(item, ShipmentItem.fromJson)),
        payment: asObject(json['payment'], ShipmentPayment.fromJson),
        customs: asObject(json['customs'], ShipmentCustoms.fromJson),
        extras: asObject(json['extras'], ShipmentExtras.fromJson),
        document: asObject(json['document'], ShipmentDocument.fromJson),
        tracking: asObject(json['tracking'], ShipmentTracking.fromJson),
        rate: asObject(json['rate'], ShipmentRate.fromJson),
        direction: asString(json['direction']),
        source: asString(json['source']),
        isAsync: asBool(json['async']),
        createInvoice: asBool(json['create_invoice']),
        shippedAt: asDate(json['shipped_at']),
        deliveredAt: asDate(json['delivered_at']),
        createdAt: asDate(json['created_at']),
        updatedAt: asDate(json['updated_at']),
        deletedAt: asDate(json['deleted_at']),
      );

  String? id;

  String? userId;

  String? orderId;

  ShipmentCarrier? carrier;

  String? content;

  String? language;

  String? note;

  List<Package>? packages;

  ShipmentParty? sender;

  ShipmentParty? recipient;

  List<ShipmentItem>? items;

  ShipmentPayment? payment;

  ShipmentCustoms? customs;

  ShipmentExtras? extras;

  ShipmentDocument? document;

  ShipmentTracking? tracking;

  ShipmentRate? rate;

  String? direction;

  String? source;

  bool? isAsync;

  bool? createInvoice;

  DateTime? shippedAt;

  DateTime? deliveredAt;

  DateTime? createdAt;

  DateTime? updatedAt;

  DateTime? deletedAt;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        if (userId != null) 'user_id': userId,
        if (orderId != null) 'order_id': orderId,
        if (carrier != null) 'carrier': carrier!.toJson(),
        if (content != null) 'content': content,
        if (language != null) 'language': language,
        if (note != null) 'note': note,
        if (packages != null)
          'packages': [for (final item in packages!) item.toJson()],
        if (sender != null) 'sender': sender!.toJson(),
        if (recipient != null) 'recipient': recipient!.toJson(),
        if (items != null) 'items': [for (final item in items!) item.toJson()],
        if (payment != null) 'payment': payment!.toJson(),
        if (customs != null) 'customs': customs!.toJson(),
        if (extras != null) 'extras': extras!.toJson(),
        if (document != null) 'document': document!.toJson(),
        if (tracking != null) 'tracking': tracking!.toJson(),
        if (rate != null) 'rate': rate!.toJson(),
        if (direction != null) 'direction': direction,
        if (source != null) 'source': source,
        if (isAsync != null) 'async': isAsync,
        if (createInvoice != null) 'create_invoice': createInvoice,
        if (shippedAt != null)
          'shipped_at': shippedAt!.toUtc().toIso8601String(),
        if (deliveredAt != null)
          'delivered_at': deliveredAt!.toUtc().toIso8601String(),
        if (createdAt != null)
          'created_at': createdAt!.toUtc().toIso8601String(),
        if (updatedAt != null)
          'updated_at': updatedAt!.toUtc().toIso8601String(),
        if (deletedAt != null)
          'deleted_at': deletedAt!.toUtc().toIso8601String(),
      };
}
