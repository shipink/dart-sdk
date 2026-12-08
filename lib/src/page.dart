/// One page of a list.
class ShipinkPage<T> {
  const ShipinkPage(this.items, this.total, this.page, this.limit);

  final List<T> items;

  /// How many there are in all, when the API says so.
  final int? total;

  /// The number of this page, from 1.
  final int page;

  final int limit;

  /// Whether there is a next page.
  bool get hasMore {
    final total = this.total;
    return total != null ? page * limit < total : items.length >= limit;
  }
}
