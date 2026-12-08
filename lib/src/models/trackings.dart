import '../json.dart';

class Tracking {
  Tracking({
    this.id,
    this.shipmentId,
    this.orderId,
    this.direction,
    this.carrier,
    this.status,
    this.history,
    this.deliveryPlannedDate,
    this.createdAt,
    this.updatedAt,
  });

  factory Tracking.fromJson(Map<String, dynamic> json) => Tracking(
        id: asString(json['id']),
        shipmentId: asString(json['shipment_id']),
        orderId: asString(json['order_id']),
        direction: asString(json['direction']),
        carrier: asObject(json['carrier'], TrackingCarrier.fromJson),
        status: asObject(json['status'], TrackingStatus.fromJson),
        history: asList(
            json['history'], (item) => asObject(item, TrackingStatus.fromJson)),
        deliveryPlannedDate: asString(json['delivery_planned_date']),
        createdAt: asDate(json['created_at']),
        updatedAt: asDate(json['updated_at']),
      );

  String? id;

  String? shipmentId;

  String? orderId;

  String? direction;

  TrackingCarrier? carrier;

  /// Current status.
  TrackingStatus? status;

  /// Every status so far.
  List<TrackingStatus>? history;

  String? deliveryPlannedDate;

  DateTime? createdAt;

  DateTime? updatedAt;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        if (shipmentId != null) 'shipment_id': shipmentId,
        if (orderId != null) 'order_id': orderId,
        if (direction != null) 'direction': direction,
        if (carrier != null) 'carrier': carrier!.toJson(),
        if (status != null) 'status': status!.toJson(),
        if (history != null)
          'history': [for (final item in history!) item.toJson()],
        if (deliveryPlannedDate != null)
          'delivery_planned_date': deliveryPlannedDate,
        if (createdAt != null)
          'created_at': createdAt!.toUtc().toIso8601String(),
        if (updatedAt != null)
          'updated_at': updatedAt!.toUtc().toIso8601String(),
      };
}

class TrackingCarrier {
  TrackingCarrier({
    this.shipmentId,
    this.trackingUrl,
  });

  factory TrackingCarrier.fromJson(Map<String, dynamic> json) =>
      TrackingCarrier(
        shipmentId: asString(json['shipment_id']),
        trackingUrl: asString(json['tracking_url']),
      );

  String? shipmentId;

  String? trackingUrl;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (shipmentId != null) 'shipment_id': shipmentId,
        if (trackingUrl != null) 'tracking_url': trackingUrl,
      };
}

class TrackingStatus {
  TrackingStatus({
    this.code,
    this.detail,
    this.message,
    this.location,
    this.date,
    this.carrier,
  });

  factory TrackingStatus.fromJson(Map<String, dynamic> json) => TrackingStatus(
        code: asString(json['code']),
        detail: asString(json['detail']),
        message: asString(json['message']),
        location: asString(json['location']),
        date: asDate(json['date']),
        carrier: asObject(json['carrier'], CarrierStatus.fromJson),
      );

  /// See [TrackingStatusCode].
  String? code;

  String? detail;

  String? message;

  String? location;

  DateTime? date;

  /// Raw status reported by the carrier.
  CarrierStatus? carrier;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (code != null) 'code': code,
        if (detail != null) 'detail': detail,
        if (message != null) 'message': message,
        if (location != null) 'location': location,
        if (date != null) 'date': date!.toUtc().toIso8601String(),
        if (carrier != null) 'carrier': carrier!.toJson(),
      };
}

class CarrierStatus {
  CarrierStatus({
    this.code,
    this.detail,
    this.message,
  });

  factory CarrierStatus.fromJson(Map<String, dynamic> json) => CarrierStatus(
        code: asString(json['code']),
        detail: asString(json['detail']),
        message: asString(json['message']),
      );

  String? code;

  String? detail;

  String? message;

  /// The fields that are set, with the API's own names.
  Map<String, dynamic> toJson() => {
        if (code != null) 'code': code,
        if (detail != null) 'detail': detail,
        if (message != null) 'message': message,
      };
}
