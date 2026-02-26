import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/order_controller.dart';

class KitchenScreen extends StatelessWidget {
  const KitchenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final OrderController orderCtrl = Get.find();

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        title: const Text('👨‍🍳  Cocina',
            style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
        foregroundColor: Colors.white,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFFF0080), Color(0xFFFF6B6B)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        backgroundColor: Colors.transparent,
        actions: [
          Obx(() => Center(
                child: Container(
                  margin: const EdgeInsets.only(right: 12),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black38,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('${orderCtrl.pendingCount} pendientes',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              )),
        ],
      ),
      body: Obx(() {
        final orders = orderCtrl.kitchenOrders;
        if (orders.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('🎉', style: TextStyle(fontSize: 70)),
                const SizedBox(height: 16),
                const Text('¡Todo al día!',
                    style: TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Sin pedidos pendientes',
                    style: TextStyle(color: Colors.white38)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: orders.length,
          itemBuilder: (context, i) {
            final tableId = orders[i]['tableId'] as int;
            final item = orders[i]['item'];
            return _KitchenCard(
                tableId: tableId, item: item, orderCtrl: orderCtrl);
          },
        );
      }),
    );
  }
}

class _KitchenCard extends StatelessWidget {
  final int tableId;
  final dynamic item;
  final OrderController orderCtrl;

  const _KitchenCard(
      {required this.tableId, required this.item, required this.orderCtrl});

  Color get _neon {
    switch (item.status) {
      case 'preparing':
        return const Color(0xFFFF6B00);
      case 'ready':
        return const Color(0xFF00FF87);
      default:
        return const Color(0xFFFF0080);
    }
  }

  String get _label {
    switch (item.status) {
      case 'preparing':
        return '👨‍🍳 Preparando';
      case 'ready':
        return '✅ Listo';
      default:
        return '⏳ Pendiente';
    }
  }

  String get _nextStatus => item.status == 'pending' ? 'preparing' : 'ready';
  String get _btnLabel => item.status == 'pending' ? 'Preparar' : 'Listo ✓';

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _neon.withOpacity(0.4), width: 1.5),
        boxShadow: [
          BoxShadow(
              color: _neon.withOpacity(0.1), blurRadius: 10, spreadRadius: 1)
        ],
      ),
      child: Row(
        children: [
          Text(item.product.emoji, style: const TextStyle(fontSize: 40)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.product.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text('Mesa $tableId  •  x${item.quantity}',
                    style: const TextStyle(color: Colors.white38, fontSize: 13)),
                const SizedBox(height: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: _neon.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: _neon.withOpacity(0.4)),
                  ),
                  child: Text(_label,
                      style: TextStyle(
                          color: _neon,
                          fontSize: 12,
                          fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          if (item.status != 'ready')
            GestureDetector(
              onTap: () => orderCtrl.updateStatus(
                  tableId, item.product.id, _nextStatus),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [_neon, _neon.withOpacity(0.6)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(_btnLabel,
                    style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 13)),
              ),
            )
          else
            Icon(Icons.check_circle_rounded, color: _neon, size: 36),
        ],
      ),
    );
  }
}