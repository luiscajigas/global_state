import 'package:get/get.dart';
import '../models/table_model.dart';

class TableController extends GetxController {
  var tables = <TableModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadTables();
  }

  void _loadTables() {
    tables.value = List.generate(
      10,
      (i) => TableModel(
        id: i + 1,
        capacity: (i % 3 == 0) ? 6 : (i % 2 == 0) ? 4 : 2,
      ),
    );
  }

  void occupyTable(int tableId) {
    int i = tables.indexWhere((t) => t.id == tableId);
    if (i >= 0) {
      tables[i].status = TableStatus.occupied;
      tables[i].occupiedAt = DateTime.now();
      tables.refresh();
    }
  }

  void setWaiting(int tableId) {
    int i = tables.indexWhere((t) => t.id == tableId);
    if (i >= 0) {
      tables[i].status = TableStatus.waiting;
      tables.refresh();
    }
  }

  void freeTable(int tableId) {
    int i = tables.indexWhere((t) => t.id == tableId);
    if (i >= 0) {
      tables[i].status = TableStatus.free;
      tables[i].occupiedAt = null;
      tables.refresh();
    }
  }

  int get freeTables =>
      tables.where((t) => t.status == TableStatus.free).length;

  int get occupiedTables =>
      tables.where((t) => t.status == TableStatus.occupied).length;
}