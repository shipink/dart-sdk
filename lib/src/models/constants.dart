/// Values of ShipmentPayment.type and RateRequest.paymentType.
abstract final class PaymentType {
  /// Shipping is paid by the sender (default).
  static const sender = 'Sender';

  /// Shipping is paid by the recipient.
  static const recipient = 'Recipient';

  /// Cash on delivery, collected in cash.
  static const codCash = 'CODCash';

  /// Cash on delivery, collected by card.
  static const codCredit = 'CODCredit';
}

/// Values of a shipment's direction.
abstract final class Direction {
  /// Standard delivery.
  static const outgoing = 'outgoing';

  /// Return shipment.
  static const incoming = 'incoming';
}

/// Delivery terms for international shipments.
abstract final class Incoterm {
  /// The sender pays duties and taxes.
  static const ddp = 'DDP';

  /// The recipient pays duties and taxes.
  static const dap = 'DAP';
}

/// Values of a rate's or carrier account's provider.
abstract final class AgreementProvider {
  /// Shipink's agreement: charged to your balance or card.
  static const shipink = 'shipink';

  /// Your own contract with the carrier.
  static const user = 'user';
}

/// Tracking status codes.
abstract final class TrackingStatusCode {
  /// Created, not yet handed to the carrier.
  static const pending = 'pending';

  /// Handed to the carrier.
  static const inTransit = 'in-transit';

  /// Out for delivery.
  static const inDelivery = 'in-delivery';

  /// An attempt failed or it waits at a branch; delivery continues.
  static const delayed = 'delayed';

  static const delivered = 'delivered';

  /// Lost or cannot be delivered to either party (final).
  static const undelivered = 'undelivered';

  static const returned = 'returned';

  static const canceled = 'canceled';

  /// Carrier status not yet mapped.
  static const unknown = 'unknown';
}

/// Order payment methods.
abstract final class PaymentMethod {
  static const creditCard = 'credit-card';

  static const bankTransfer = 'bank-transfer';

  static const cashOnDelivery = 'cash-on-delivery';
}
