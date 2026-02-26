import 'package:get/get.dart';
import '../models/sale_model.dart';

class SalesController extends GetxController {
  var sales = <SaleModel>[].obs;

  void addSale(int tableId, double total, int itemCount) {
    sales.add(SaleModel(
      tableId: tableId,
      total: total,
      closedAt: DateTime.now(),
      itemCount: itemCount,
    ));
  }

  double get totalToday => sales.fold(0, (sum, s) => sum + s.total);

  int get totalOrders => sales.length;

  double get averageTicket =>
      sales.isEmpty ? 0 : totalToday / sales.length;
}