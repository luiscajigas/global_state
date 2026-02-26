import 'package:get/get.dart';
import '../models/order_item_model.dart';
import '../models/product_model.dart';

class OrderController extends GetxController {
  var orders = <int, List<OrderItemModel>>{}.obs;

  final List<ProductModel> menu = [
    ProductModel(id: 1,  name: 'Cuy', price: 12.99, category: 'Pizza  ', emoji: ''),
    ProductModel(id: 2,  name: 'Pizza',  price: 14.99, category: 'Pizza', emoji: ''),
    ProductModel(id: 3,  name: 'Hamburguesa',      price: 9.99,  category: 'Burger',   emoji: ''),
    ProductModel(id: 4,  name: 'Churrasco',     price: 11.99, category: 'Burger',   emoji: ''),
    ProductModel(id: 5,  name: 'Pasta Pastusa',  price: 13.99, category: 'Pasta',    emoji: ''),
    ProductModel(id: 6,  name: 'Pasta Bolognesa',  price: 12.99, category: 'Pasta',    emoji: ''),
    ProductModel(id: 7,  name: 'Ensalada',   price: 8.99,  category: 'Ensalada', emoji: ''),
    ProductModel(id: 8,  name: 'Coca Cola',        price: 2.99,  category: 'Bebida',   emoji: ''),
    ProductModel(id: 9,  name: 'Agua',             price: 1.99,  category: 'Bebida',   emoji: ''),
    ProductModel(id: 10, name: 'Postre',         price: 6.99,  category: 'Postre',   emoji: ''),
  ];

  void addItem(int tableId, ProductModel product) {
    if (!orders.containsKey(tableId)) {
      orders[tableId] = [];
    }
    int i = orders[tableId]!.indexWhere((o) => o.product.id == product.id);
    if (i >= 0) {
      orders[tableId]![i].quantity++;
    } else {
      orders[tableId]!.add(OrderItemModel(product: product));
    }
    orders.refresh();
  }

  void removeItem(int tableId, ProductModel product) {
    if (!orders.containsKey(tableId)) return;
    int i = orders[tableId]!.indexWhere((o) => o.product.id == product.id);
    if (i >= 0) {
      if (orders[tableId]![i].quantity > 1) {
        orders[tableId]![i].quantity--;
      } else {
        orders[tableId]!.removeAt(i);
      }
      orders.refresh();
    }
  }

  void updateStatus(int tableId, int productId, String status) {
    if (!orders.containsKey(tableId)) return;
    int i = orders[tableId]!.indexWhere((o) => o.product.id == productId);
    if (i >= 0) {
      orders[tableId]![i].status = status;
      orders.refresh();
    }
  }

  void clearOrder(int tableId) {
    orders.remove(tableId);
    orders.refresh();
  }

  List<OrderItemModel> getOrderByTable(int tableId) {
    return orders[tableId] ?? [];
  }

  double getTableTotal(int tableId) {
    return getOrderByTable(tableId)
        .fold(0, (sum, item) => sum + item.subtotal);
  }

  List<Map<String, dynamic>> get kitchenOrders {
    List<Map<String, dynamic>> result = [];
    orders.forEach((tableId, items) {
      for (var item in items) {
        if (item.status != 'ready') {
          result.add({'tableId': tableId, 'item': item});
        }
      }
    });
    return result;
  }

  int get pendingCount =>
      kitchenOrders.where((o) => o['item'].status == 'pending').length;
}