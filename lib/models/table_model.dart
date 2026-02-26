class TableStatus {
  static const String free     = 'free';
  static const String occupied = 'occupied';
  static const String waiting  = 'waiting';
}

class TableModel {
  final int id;
  final int capacity;
  String status;
  DateTime? occupiedAt;

  TableModel({
    required this.id,
    required this.capacity,
    this.status = TableStatus.free,
    this.occupiedAt,
  });
}