import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/table_controller.dart';
import '../controllers/order_controller.dart';
import '../controllers/sales_controller.dart';
import 'tables_screen.dart';
import 'kitchen_screen.dart';
import 'cashier_screen.dart';
import 'history_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TableController tableCtrl = Get.find();
    final OrderController orderCtrl = Get.find();
    final SalesController salesCtrl = Get.find();

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 140,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text(
                'RestaurantLuis',
                style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFFF6B00), Color(0xFFFF0080)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Center(
                  child: Text('', style: TextStyle(fontSize: 60)),
                ),
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const _SectionTitle(title: '⚡ EN VIVO'),
                const SizedBox(height: 12),
                Obx(
                  () => GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.4,
                    children: [
                      _NeonStatCard(
                        emoji: '',
                        label: 'Mesas libres',
                        value: '${tableCtrl.freeTables}',
                        neonColor: const Color(0xFF00FF87),
                      ),
                      _NeonStatCard(
                        emoji: '',
                        label: 'Mesas ocupadas',
                        value: '${tableCtrl.occupiedTables}',
                        neonColor: const Color(0xFFFF6B00),
                      ),
                      _NeonStatCard(
                        emoji: '',
                        label: 'En cocina',
                        value: '${orderCtrl.pendingCount}',
                        neonColor: const Color(0xFFFF0080),
                      ),
                      _NeonStatCard(
                        emoji: '',
                        label: 'Ventas del día',
                        value: '\$${salesCtrl.totalToday.toStringAsFixed(0)}',
                        neonColor: const Color(0xFF00D4FF),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),
                const _SectionTitle(title: ' ACCESOS RÁPIDOS'),
                const SizedBox(height: 12),

                _GradientNavCard(
                  emoji: '🗺️',
                  label: 'Mesas',
                  subtitle: 'Gestiona las mesas del local',
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF6B00), Color(0xFFFFB347)],
                  ),
                  onTap: () => Get.to(
                    () => const TablesScreen(),
                    transition: Transition.rightToLeft,
                    duration: const Duration(milliseconds: 300),
                  ),
                ),
                const SizedBox(height: 12),
                _GradientNavCard(
                  emoji: '👨‍🍳',
                  label: 'Cocina',
                  subtitle: 'Pedidos en preparación',
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF0080), Color(0xFFFF6B6B)],
                  ),
                  onTap: () => Get.to(
                    () => const KitchenScreen(),
                    transition: Transition.rightToLeft,
                    duration: const Duration(milliseconds: 300),
                  ),
                ),
                const SizedBox(height: 12),
                _GradientNavCard(
                  emoji: '💳',
                  label: 'Caja',
                  subtitle: 'Cobros y cuentas pendientes',
                  gradient: const LinearGradient(
                    colors: [Color(0xFF00D4FF), Color(0xFF0080FF)],
                  ),
                  onTap: () => Get.to(
                    () => const CashierScreen(),
                    transition: Transition.rightToLeft,
                    duration: const Duration(milliseconds: 300),
                  ),
                ),
                const SizedBox(height: 12),
                _GradientNavCard(
                  emoji: '📊',
                  label: 'Historial',
                  subtitle: 'Ventas y estadísticas del día',
                  gradient: const LinearGradient(
                    colors: [Color(0xFF9B59B6), Color(0xFFE040FB)],
                  ),
                  onTap: () => Get.to(
                    () => const HistoryScreen(),
                    transition: Transition.rightToLeft,
                    duration: const Duration(milliseconds: 300),
                  ),
                ),
                const SizedBox(height: 24),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.bold,
        color: Colors.white38,
        letterSpacing: 2,
      ),
    );
  }
}

class _NeonStatCard extends StatelessWidget {
  final String emoji, label, value;
  final Color neonColor;

  const _NeonStatCard({
    required this.emoji,
    required this.label,
    required this.value,
    required this.neonColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: neonColor.withOpacity(0.4), width: 1),
        boxShadow: [
          BoxShadow(
            color: neonColor.withOpacity(0.15),
            blurRadius: 12,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 24)),
          Text(
            value,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: neonColor,
            ),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: Colors.white38),
          ),
        ],
      ),
    );
  }
}

class _GradientNavCard extends StatelessWidget {
  final String emoji, label, subtitle;
  final LinearGradient gradient;
  final VoidCallback onTap;

  const _GradientNavCard({
    required this.emoji,
    required this.label,
    required this.subtitle,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: gradient.colors.first.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 36)),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
            const Spacer(),
            const Icon(
              Icons.arrow_forward_ios,
              color: Colors.white54,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}
