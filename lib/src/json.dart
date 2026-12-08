// Readers for JSON values. They are forgiving on purpose: a field that arrives in a shape
// nobody expected becomes null instead of an error that hides the rest of the answer.

String? asString(Object? value) => switch (value) {
      final String text => text,
      final num number => '$number',
      final bool flag => '$flag',
      _ => null,
    };

double? asDouble(Object? value) => switch (value) {
      final num number => number.toDouble(),
      final String text => double.tryParse(text),
      _ => null,
    };

int? asInt(Object? value) => switch (value) {
      final int number => number,
      final num number when number.isFinite => number.round(),
      final String text => int.tryParse(text),
      _ => null,
    };

bool? asBool(Object? value) => switch (value) {
      final bool flag => flag,
      'true' => true,
      'false' => false,
      _ => null,
    };

DateTime? asDate(Object? value) =>
    value is String ? DateTime.tryParse(value) : null;

T? asObject<T>(Object? value, T Function(Map<String, dynamic> json) read) =>
    value is Map<String, dynamic> ? read(value) : null;

List<T>? asList<T extends Object>(
  Object? value,
  T? Function(Object? item) read,
) {
  if (value is! List) return null;
  return [
    for (final item in value)
      if (read(item) case final found?) found,
  ];
}
