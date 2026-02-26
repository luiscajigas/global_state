class SaleModel {
  final int tableId;
  final double total;
  final DateTime closedAt;
  final int itemCount;

  SaleModel({
    required this.tableId,
    required this.total,
    required this.closedAt,
    required this.itemCount,
  });
}