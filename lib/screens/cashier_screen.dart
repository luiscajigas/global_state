import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/table_controller.dart';
import '../controllers/order_controller.dart';
import '../controllers/sales_controller.dart';
import '../models/table_model.dart';

class CashierScreen extends StatelessWidget {
  const CashierScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TableController tableCtrl = Get.find();
    final OrderController orderCtrl = Get.find();
    final SalesController salesCtrl = Get.find();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        title: const Text('💳 Caja',
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          Obx(() => Center(
                child: Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Text(
                    'Hoy: \$${salesCtrl.totalToday.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              )),
        ],
      ),
      body: Obx(() {
       
        final activeTables = tableCtrl.tables
            .where((t) => t.status != TableStatus.free)
            .toList();

        if (activeTables.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('💤', style: TextStyle(fontSize: 60)),
                SizedBox(height: 12),
                Text('Sin mesas activas',
                    style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                Text('No hay cuentas pendientes',
                    style: TextStyle(color: Colors.grey)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: activeTables.length,
          itemBuilder: (context, i) {
            final table = activeTables[i];
            final items = orderCtrl.getOrderByTable(table.id);
            final total = orderCtrl.getTableTotal(table.id);

            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(color: Colors.black12, blurRadius: 6)
                ],
              ),
              child: Column(
                children: [
                
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: table.status == TableStatus.waiting
                          ? Colors.blue
                          : Colors.orange,
                      borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(16)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Mesa ${table.id}',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold)),
                        Text(
                          table.status == TableStatus.waiting
                              ? '💳 Esperando cuenta'
                              : '🍽️ Ocupada',
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),

                  if (items.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('Sin pedidos aún',
                          style: TextStyle(color: Colors.grey)),
                    )
                  else
                    ...items.map((item) => ListTile(
                          dense: true,
                          leading: Text(item.product.emoji),
                          title: Text(item.product.name),
                          trailing: Text(
                            'x${item.quantity}  \$${item.subtotal.toStringAsFixed(2)}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        )),

                  const Divider(height: 1),

                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Total a cobrar',
                                style: TextStyle(color: Colors.grey)),
                            Text(
                              '\$${total.toStringAsFixed(2)}',
                              style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue),
                            ),
                          ],
                        ),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 12),
                          ),
                          icon: const Icon(Icons.payment),
                          label: const Text('Cobrar'),
                          onPressed: items.isEmpty
                              ? null
                              : () {
                                  salesCtrl.addSale(
                                    table.id,
                                    total,
                                    items.length,
                                  );
                                  orderCtrl.clearOrder(table.id);
                                  tableCtrl.freeTable(table.id);
                                  Get.snackbar(
                                    '💰 Cobrado',
                                    'Mesa ${table.id}: \$${total.toStringAsFixed(2)}',
                                    snackPosition: SnackPosition.BOTTOM,
                                    backgroundColor: Colors.green,
                                    colorText: Colors.white,
                                  );
                                },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      }),
    );
  }
}