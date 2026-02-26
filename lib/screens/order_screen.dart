import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/order_controller.dart';
import '../controllers/table_controller.dart';
import '../models/product_model.dart';

class OrderScreen extends StatelessWidget {
  final int tableId;
  const OrderScreen({super.key, required this.tableId});

  @override
  Widget build(BuildContext context) {
    final OrderController orderCtrl = Get.find();
    final TableController tableCtrl = Get.find();
    final categories = [
      'Todos',
      ...{...orderCtrl.menu.map((p) => p.category)},
    ];
    final selectedCategory = 'Todos'.obs;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        title: Text(
          '📋  Mesa $tableId',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        foregroundColor: Colors.white,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFFF6B00), Color(0xFFFF0080)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        backgroundColor: Colors.transparent,
        actions: [
          Obx(() {
            final total = orderCtrl.getTableTotal(tableId);
            return Center(
              child: Container(
                margin: const EdgeInsets.only(right: 12),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.black38,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '\$${total.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            );
          }),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: Obx(
              () => ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                itemCount: categories.length,
                itemBuilder: (context, i) {
                  final cat = categories[i];
                  final isSelected = selectedCategory.value == cat;
                  return GestureDetector(
                    onTap: () => selectedCategory.value = cat,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      decoration: BoxDecoration(
                        gradient: isSelected
                            ? const LinearGradient(
                                colors: [Color(0xFFFF6B00), Color(0xFFFF0080)],
                              )
                            : null,
                        color: isSelected ? null : const Color(0xFF1A1A1A),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? Colors.transparent
                              : Colors.white12,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          cat,
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.white54,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          Expanded(
            child: Obx(() {
              final filtered = selectedCategory.value == 'Todos'
                  ? orderCtrl.menu
                  : orderCtrl.menu
                        .where((p) => p.category == selectedCategory.value)
                        .toList();
              return GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.1,
                ),
                itemCount: filtered.length,
                itemBuilder: (context, i) =>
                    _MenuCard(product: filtered[i], tableId: tableId),
              );
            }),
          ),

          Obx(() {
            final items = orderCtrl.getOrderByTable(tableId);
            if (items.isEmpty) return const SizedBox();
            return Container(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              decoration: const BoxDecoration(
                color: Color(0xFF1A1A1A),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                children: [
                  ...items.map(
                    (item) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${item.product.emoji} ${item.product.name}',
                            style: const TextStyle(color: Colors.white70),
                          ),
                          Text(
                            'x${item.quantity}  \$${item.subtotal.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Divider(color: Colors.white12, height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'TOTAL',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                          color: Colors.white54,
                        ),
                      ),
                      Text(
                        '\$${orderCtrl.getTableTotal(tableId).toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFFF6B00),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF6B00), Color(0xFFFF0080)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: () {
                          tableCtrl.setWaiting(tableId);
                          Get.back();
                          Get.snackbar(
                            '✅ Pedido enviado',
                            'Mesa $tableId enviada a cocina',
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: const Color(0xFF1A1A1A),
                            colorText: Colors.white,
                            margin: const EdgeInsets.all(12),
                            borderRadius: 16,
                          );
                        },
                        child: const Text(
                          '🚀  Enviar a cocina',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final ProductModel product;
  final int tableId;
  const _MenuCard({required this.product, required this.tableId});

  @override
  Widget build(BuildContext context) {
    final OrderController orderCtrl = Get.find();

    return Obx(() {
      final items = orderCtrl.getOrderByTable(tableId);
      final orderItem = items
          .where((i) => i.product.id == product.id)
          .firstOrNull;
      final qty = orderItem?.quantity ?? 0;

      return AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(20),
          border: qty > 0
              ? Border.all(color: const Color(0xFFFF6B00), width: 2)
              : Border.all(color: Colors.white12),
          boxShadow: qty > 0
              ? [
                  BoxShadow(
                    color: const Color(0xFFFF6B00).withOpacity(0.2),
                    blurRadius: 10,
                  ),
                ]
              : [],
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(product.emoji, style: const TextStyle(fontSize: 30)),
            Text(
              product.name,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            Text(
              '\$${product.price}',
              style: const TextStyle(
                color: Color(0xFF00FF87),
                fontWeight: FontWeight.bold,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () => orderCtrl.removeItem(tableId, product),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.remove,
                      color: Colors.red,
                      size: 18,
                    ),
                  ),
                ),
                Text(
                  '$qty',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                GestureDetector(
                  onTap: () => orderCtrl.addItem(tableId, product),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF6B00).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.add,
                      color: Color(0xFFFF6B00),
                      size: 18,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
}
