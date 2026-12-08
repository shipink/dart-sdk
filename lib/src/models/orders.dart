import '../json.dart';
import 'common.dart';

class SalesChannel {
  SalesChannel({
    this.id,
    this.accountId,
    this.orderId,
    this.orderNumber,
    this.deliveryOption,
    this.name,
    this.url,
    this.logo,
    this.markAsPaid,
    this.brandColor,
    this.updatedAt,
    this.useCarrierTrackingPage,
    this.useCarrierShipmentId,
    this.useCarrierShipmentIdLocked,
    this.isMarketplace,
  });

  factory SalesChannel.fromJson(Map<String, dynamic> json) => SalesChannel(
        id: asString(json['id']),
        accountId: asString(json['account_id']),
        orderId: asString(json['order_id']),
        orderNumber: asString(json['order_number']),
        deliveryOption: asString(json['delivery_option']),
        name: asString(json['name']),
        url: asString(json['url']),
        logo: asString(json['logo']),
        markAsPaid: asBool(json['mark_as_paid']),
        brandColor: asString(json['brand_color']),
        updatedAt: asDate(json['updated_at']),
        useCarrierTrackingPage: asBool(json['use_carrier_tracking_page']),
        useCarrierShipmentId: asBool(json['use_carrier_shipment_id']),
        useCarrierShipmentIdLocked:
            asBool(json['use_carrier_shipment_id_locked']),
        isMarketplace: asBool(json['is_marketplace']),
      );

  /// E.g. shopify.
  String? id;

  /// Your sales channel account.
  String? accountId;

  String? orderId;

  String? orderNumber;

  String? deliveryOption;

  String? name;

  String? url;

  String? logo;

  bool? markAsPaid;

  String? brandColor;

  DateTime? updatedAt;

  bool? useCarrierTrackingPage;

  bool? useCarrierShipmentId;

  bool? useCarrierShipmentIdLocked;

  bool? isMarketplace;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        if (accountId != null) 'account_id': accountId,
        if (orderId != null) 'order_id': orderId,
        if (orderNumber != null) 'order_number': orderNumber,
        if (deliveryOption != null) 'delivery_option': deliveryOption,
        if (name != null) 'name': name,
        if (url != null) 'url': url,
        if (logo != null) 'logo': logo,
        if (markAsPaid != null) 'mark_as_paid': markAsPaid,
        if (brandColor != null) 'brand_color': brandColor,
        if (updatedAt != null)
          'updated_at': updatedAt!.toUtc().toIso8601String(),
        if (useCarrierTrackingPage != null)
          'use_carrier_tracking_page': useCarrierTrackingPage,
        if (useCarrierShipmentId != null)
          'use_carrier_shipment_id': useCarrierShipmentId,
        if (useCarrierShipmentIdLocked != null)
          'use_carrier_shipment_id_locked': useCarrierShipmentIdLocked,
        if (isMarketplace != null) 'is_marketplace': isMarketplace,
      };
}

class Customer {
  Customer({
    this.id,
    this.name,
    this.company,
    this.taxId,
    this.taxOffice,
    this.email,
    this.phone,
    this.address,
  });

  factory Customer.fromJson(Map<String, dynamic> json) => Customer(
        id: asString(json['id']),
        name: asString(json['name']),
        company: asString(json['company']),
        taxId: asString(json['tax_id']),
        taxOffice: asString(json['tax_office']),
        email: asObject(json['email'], Email.fromJson),
        phone: asObject(json['phone'], Phone.fromJson),
        address: asObject(json['address'], Address.fromJson),
      );

  String? id;

  String? name;

  String? company;

  String? taxId;

  String? taxOffice;

  Email? email;

  Phone? phone;

  Address? address;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        if (name != null) 'name': name,
        if (company != null) 'company': company,
        if (taxId != null) 'tax_id': taxId,
        if (taxOffice != null) 'tax_office': taxOffice,
        if (email != null) 'email': email!.toJson(),
        if (phone != null) 'phone': phone!.toJson(),
        if (address != null) 'address': address!.toJson(),
      };
}

class OrderItem {
  OrderItem({
    this.id,
    this.salesChannelItemId,
    this.salesChannelProductId,
    this.salesChannelProductVariantId,
    this.externalId,
    this.name,
    this.quantity,
    this.category,
    this.price,
    this.total,
    this.hsCode,
    this.origin,
    this.sku,
    this.image,
    this.weight,
    this.dimensions,
    this.status,
    this.discount,
    this.tax,
    this.taxRate,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
        id: asString(json['id']),
        salesChannelItemId: asString(json['sales_channel_item_id']),
        salesChannelProductId: asString(json['sales_channel_product_id']),
        salesChannelProductVariantId:
            asString(json['sales_channel_product_variant_id']),
        externalId: asString(json['external_id']),
        name: asString(json['name']),
        quantity: asInt(json['quantity']),
        category: asString(json['category']),
        price: asDouble(json['price']),
        total: asDouble(json['total']),
        hsCode: asString(json['hs_code']),
        origin: asString(json['origin']),
        sku: asString(json['sku']),
        image: asString(json['image']),
        weight: asDouble(json['weight']),
        dimensions: asObject(json['dimensions'], Dimensions.fromJson),
        status: asString(json['status']),
        discount: asDouble(json['discount']),
        tax: asDouble(json['tax']),
        taxRate: asDouble(json['tax_rate']),
      );

  String? id;

  String? salesChannelItemId;

  String? salesChannelProductId;

  String? salesChannelProductVariantId;

  String? externalId;

  String? name;

  int? quantity;

  String? category;

  /// Unit price.
  double? price;

  double? total;

  /// Customs tariff number.
  String? hsCode;

  /// Country of origin code.
  String? origin;

  String? sku;

  String? image;

  double? weight;

  Dimensions? dimensions;

  String? status;

  double? discount;

  double? tax;

  double? taxRate;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        if (salesChannelItemId != null)
          'sales_channel_item_id': salesChannelItemId,
        if (salesChannelProductId != null)
          'sales_channel_product_id': salesChannelProductId,
        if (salesChannelProductVariantId != null)
          'sales_channel_product_variant_id': salesChannelProductVariantId,
        if (externalId != null) 'external_id': externalId,
        if (name != null) 'name': name,
        if (quantity != null) 'quantity': quantity,
        if (category != null) 'category': category,
        if (price != null) 'price': price,
        if (total != null) 'total': total,
        if (hsCode != null) 'hs_code': hsCode,
        if (origin != null) 'origin': origin,
        if (sku != null) 'sku': sku,
        if (image != null) 'image': image,
        if (weight != null) 'weight': weight,
        if (dimensions != null) 'dimensions': dimensions!.toJson(),
        if (status != null) 'status': status,
        if (discount != null) 'discount': discount,
        if (tax != null) 'tax': tax,
        if (taxRate != null) 'tax_rate': taxRate,
      };
}

class OrderPayment {
  OrderPayment({
    this.method,
    this.status,
    this.type,
  });

  factory OrderPayment.fromJson(Map<String, dynamic> json) => OrderPayment(
        method: asString(json['method']),
        status: asString(json['status']),
        type: asString(json['type']),
      );

  /// See [PaymentMethod].
  String? method;

  /// Pending, completed, unknown.
  String? status;

  /// Cash on delivery only: cash or credit-card.
  String? type;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (method != null) 'method': method,
        if (status != null) 'status': status,
        if (type != null) 'type': type,
      };
}

class OrderBilling {
  OrderBilling({
    this.id,
    this.name,
    this.surname,
    this.company,
    this.email,
    this.phone,
    this.taxId,
    this.subTotal,
    this.shipping,
    this.shippingTaxRate,
    this.tax,
    this.discount,
    this.total,
    this.currency,
    this.externalId,
    this.address,
    this.invoiceStatus,
  });

  factory OrderBilling.fromJson(Map<String, dynamic> json) => OrderBilling(
        id: asString(json['id']),
        name: asString(json['name']),
        surname: asString(json['surname']),
        company: asString(json['company']),
        email: asString(json['email']),
        phone: asString(json['phone']),
        taxId: asString(json['tax_id']),
        subTotal: asDouble(json['sub_total']),
        shipping: asDouble(json['shipping']),
        shippingTaxRate: asInt(json['shipping_tax_rate']),
        tax: asDouble(json['tax']),
        discount: asDouble(json['discount']),
        total: asDouble(json['total']),
        currency: asString(json['currency']),
        externalId: asString(json['external_id']),
        address: asObject(json['address'], Address.fromJson),
        invoiceStatus: asString(json['invoice_status']),
      );

  String? id;

  String? name;

  String? surname;

  String? company;

  String? email;

  String? phone;

  String? taxId;

  double? subTotal;

  /// Shipping fee, excluding VAT.
  double? shipping;

  /// VAT % for shipping; 20 when omitted.
  int? shippingTaxRate;

  double? tax;

  double? discount;

  double? total;

  String? currency;

  String? externalId;

  Address? address;

  String? invoiceStatus;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        if (name != null) 'name': name,
        if (surname != null) 'surname': surname,
        if (company != null) 'company': company,
        if (email != null) 'email': email,
        if (phone != null) 'phone': phone,
        if (taxId != null) 'tax_id': taxId,
        if (subTotal != null) 'sub_total': subTotal,
        if (shipping != null) 'shipping': shipping,
        if (shippingTaxRate != null) 'shipping_tax_rate': shippingTaxRate,
        if (tax != null) 'tax': tax,
        if (discount != null) 'discount': discount,
        if (total != null) 'total': total,
        if (currency != null) 'currency': currency,
        if (externalId != null) 'external_id': externalId,
        if (address != null) 'address': address!.toJson(),
        if (invoiceStatus != null) 'invoice_status': invoiceStatus,
      };
}

/// The body of POST /orders. Customer, items, currency and price are required.
class OrderCreateRequest {
  OrderCreateRequest({
    this.salesChannel,
    this.customer,
    this.items,
    this.note,
    this.language,
    this.currency,
    this.price,
    this.payment,
    this.billing,
    this.placedAt,
  });

  factory OrderCreateRequest.fromJson(Map<String, dynamic> json) =>
      OrderCreateRequest(
        salesChannel: asObject(json['sales_channel'], SalesChannel.fromJson),
        customer: asObject(json['customer'], Customer.fromJson),
        items:
            asList(json['items'], (item) => asObject(item, OrderItem.fromJson)),
        note: asString(json['note']),
        language: asString(json['language']),
        currency: asString(json['currency']),
        price: asDouble(json['price']),
        payment: asObject(json['payment'], OrderPayment.fromJson),
        billing: asObject(json['billing'], OrderBilling.fromJson),
        placedAt: asDate(json['placed_at']),
      );

  SalesChannel? salesChannel;

  Customer? customer;

  List<OrderItem>? items;

  String? note;

  String? language;

  /// E.g. TRY.
  String? currency;

  double? price;

  OrderPayment? payment;

  OrderBilling? billing;

  DateTime? placedAt;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (salesChannel != null) 'sales_channel': salesChannel!.toJson(),
        if (customer != null) 'customer': customer!.toJson(),
        if (items != null) 'items': [for (final item in items!) item.toJson()],
        if (note != null) 'note': note,
        if (language != null) 'language': language,
        if (currency != null) 'currency': currency,
        if (price != null) 'price': price,
        if (payment != null) 'payment': payment!.toJson(),
        if (billing != null) 'billing': billing!.toJson(),
        if (placedAt != null) 'placed_at': placedAt!.toUtc().toIso8601String(),
      };
}

/// The body of PUT /orders/{id}. Fields left null are not sent.
class OrderUpdateRequest {
  OrderUpdateRequest({
    this.customer,
    this.items,
    this.note,
    this.currency,
    this.price,
  });

  factory OrderUpdateRequest.fromJson(Map<String, dynamic> json) =>
      OrderUpdateRequest(
        customer: asObject(json['customer'], Customer.fromJson),
        items:
            asList(json['items'], (item) => asObject(item, OrderItem.fromJson)),
        note: asString(json['note']),
        currency: asString(json['currency']),
        price: asDouble(json['price']),
      );

  Customer? customer;

  List<OrderItem>? items;

  String? note;

  String? currency;

  double? price;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (customer != null) 'customer': customer!.toJson(),
        if (items != null) 'items': [for (final item in items!) item.toJson()],
        if (note != null) 'note': note,
        if (currency != null) 'currency': currency,
        if (price != null) 'price': price,
      };
}

class Order {
  Order({
    this.id,
    this.userId,
    this.status,
    this.salesChannel,
    this.customer,
    this.items,
    this.note,
    this.language,
    this.currency,
    this.price,
    this.payment,
    this.billing,
    this.placedAt,
    this.shipments,
    this.activities,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        id: asString(json['id']),
        userId: asString(json['user_id']),
        status: asString(json['status']),
        salesChannel: asObject(json['sales_channel'], SalesChannel.fromJson),
        customer: asObject(json['customer'], Customer.fromJson),
        items:
            asList(json['items'], (item) => asObject(item, OrderItem.fromJson)),
        note: asString(json['note']),
        language: asString(json['language']),
        currency: asString(json['currency']),
        price: asDouble(json['price']),
        payment: asObject(json['payment'], OrderPayment.fromJson),
        billing: asObject(json['billing'], OrderBilling.fromJson),
        placedAt: asDate(json['placed_at']),
        shipments: asList(json['shipments'], (item) => item),
        activities: asList(json['activities'], (item) => item),
        createdAt: asDate(json['created_at']),
        updatedAt: asDate(json['updated_at']),
        deletedAt: asDate(json['deleted_at']),
      );

  String? id;

  String? userId;

  String? status;

  SalesChannel? salesChannel;

  Customer? customer;

  List<OrderItem>? items;

  String? note;

  String? language;

  String? currency;

  double? price;

  OrderPayment? payment;

  OrderBilling? billing;

  DateTime? placedAt;

  /// Raw JSON: the docs leave the shape open.
  List<Object>? shipments;

  /// Raw JSON: the docs leave the shape open.
  List<Object>? activities;

  DateTime? createdAt;

  DateTime? updatedAt;

  DateTime? deletedAt;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        if (userId != null) 'user_id': userId,
        if (status != null) 'status': status,
        if (salesChannel != null) 'sales_channel': salesChannel!.toJson(),
        if (customer != null) 'customer': customer!.toJson(),
        if (items != null) 'items': [for (final item in items!) item.toJson()],
        if (note != null) 'note': note,
        if (language != null) 'language': language,
        if (currency != null) 'currency': currency,
        if (price != null) 'price': price,
        if (payment != null) 'payment': payment!.toJson(),
        if (billing != null) 'billing': billing!.toJson(),
        if (placedAt != null) 'placed_at': placedAt!.toUtc().toIso8601String(),
        if (shipments != null) 'shipments': shipments,
        if (activities != null) 'activities': activities,
        if (createdAt != null)
          'created_at': createdAt!.toUtc().toIso8601String(),
        if (updatedAt != null)
          'updated_at': updatedAt!.toUtc().toIso8601String(),
        if (deletedAt != null)
          'deleted_at': deletedAt!.toUtc().toIso8601String(),
      };
}
