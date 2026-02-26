import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/table_controller.dart';
import '../controllers/order_controller.dart';
import '../models/table_model.dart';
import 'order_screen.dart';

class TablesScreen extends StatelessWidget {
  const TablesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TableController tableCtrl = Get.find();

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: _GradientAppBar(
        title: '🗺️  Mesas',
        colors: [const Color(0xFFFF6B00), const Color(0xFFFFB347)],
      ),
      body: Obx(
        () => GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: 1.05,
          ),
          itemCount: tableCtrl.tables.length,
          itemBuilder: (context, index) {
            final table = tableCtrl.tables[index];
            return _TableCard(table: table);
          },
        ),
      ),
    );
  }
}

class _TableCard extends StatelessWidget {
  final TableModel table;
  const _TableCard({required this.table});

  List<Color> get _gradientColors {
    switch (table.status) {
      case TableStatus.occupied:
        return [const Color(0xFFFF6B00), const Color(0xFFFF9A3C)];
      case TableStatus.waiting:
        return [const Color(0xFF00D4FF), const Color(0xFF0080FF)];
      default:
        return [const Color(0xFF1A1A1A), const Color(0xFF2A2A2A)];
    }
  }

  String get _statusLabel {
    switch (table.status) {
      case TableStatus.occupied:
        return '🍽️ Ocupada';
      case TableStatus.waiting:
        return '💳 Esperando';
      default:
        return '✅ Libre';
    }
  }

  @override
  Widget build(BuildContext context) {
    final TableController tableCtrl = Get.find();
    final OrderController orderCtrl = Get.find();

    return GestureDetector(
      onTap: () {
        if (table.status == TableStatus.free) {
          tableCtrl.occupyTable(table.id);
          Get.to(
            () => OrderScreen(tableId: table.id),
            transition: Transition.downToUp,
            duration: const Duration(milliseconds: 350),
          );
        } else {
          Get.bottomSheet(
            _TableOptionsSheet(
              table: table,
              tableCtrl: tableCtrl,
              orderCtrl: orderCtrl,
            ),
          );
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: _gradientColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: table.status == TableStatus.free
              ? Border.all(color: Colors.white12)
              : null,
          boxShadow: table.status != TableStatus.free
              ? [
                  BoxShadow(
                    color: _gradientColors.first.withOpacity(0.3),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
                ]
              : [],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${table.id}',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: table.status == TableStatus.free
                        ? Colors.white38
                        : Colors.white,
                  ),
                ),
                const Text('', style: TextStyle(fontSize: 22)),
              ],
            ),
            Text(
              'Mesa ${table.id}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: table.status == TableStatus.free
                    ? Colors.white60
                    : Colors.white,
              ),
            ),
            Text(
              '👥 ${table.capacity} personas',
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _statusLabel,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TableOptionsSheet extends StatelessWidget {
  final TableModel table;
  final TableController tableCtrl;
  final OrderController orderCtrl;

  const _TableOptionsSheet({
    required this.table,
    required this.tableCtrl,
    required this.orderCtrl,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A1A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Mesa ${table.id}',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          _SheetOption(
            emoji: '📋',
            label: 'Ver / agregar pedido',
            color: const Color(0xFFFF6B00),
            onTap: () {
              Get.back();
              Get.to(
                () => OrderScreen(tableId: table.id),
                transition: Transition.downToUp,
              );
            },
          ),
          const SizedBox(height: 12),
          _SheetOption(
            emoji: '🆓',
            label: 'Liberar mesa',
            color: const Color(0xFFFF0080),
            onTap: () {
              orderCtrl.clearOrder(table.id);
              tableCtrl.freeTable(table.id);
              Get.back();
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _SheetOption extends StatelessWidget {
  final String emoji, label;
  final Color color;
  final VoidCallback onTap;

  const _SheetOption({
    required this.emoji,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GradientAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Color> colors;

  const _GradientAppBar({required this.title, required this.colors});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1),
      ),
      foregroundColor: Colors.white,
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
      backgroundColor: Colors.transparent,
    );
  }
}
