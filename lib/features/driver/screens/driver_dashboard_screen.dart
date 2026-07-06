import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/models/order.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/order_status_badge.dart';
import '../../../shared/widgets/app_layout.dart';

// ── Orders provider for driver ────────────────────────────────────────────────
final driverOrdersProvider = FutureProvider<List<Order>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return [];

  final supabase = ref.watch(supabaseProvider);
  final response = await supabase
      .from('orders')
      .select()
      .eq('assigned_driver_id', user.id)
      .order('created_at', ascending: false);

  return (response as List).map((e) => Order.fromMap(e)).toList();
});

final availableOrdersProvider = FutureProvider<List<Order>>((ref) async {
  final supabase = ref.watch(supabaseProvider);
  final response = await supabase
      .from('orders')
      .select()
      .eq('status', 'diproses')
      .isFilter('assigned_driver_id', null)
      .order('created_at', ascending: false);

  return (response as List).map((e) => Order.fromMap(e)).toList();
});

class DriverDashboardScreen extends ConsumerStatefulWidget {
  const DriverDashboardScreen({super.key});

  @override
  ConsumerState<DriverDashboardScreen> createState() =>
      _DriverDashboardScreenState();
}

class _DriverDashboardScreenState
    extends ConsumerState<DriverDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppLayout(
      currentIndex: 0,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          toolbarHeight: 0,
          backgroundColor: Colors.white,
          elevation: 1,
          shadowColor: const Color(0xFF0F172A).withOpacity(0.06),
          bottom: TabBar(
            controller: _tabCtrl,
            labelColor: const Color(0xFF0F172A),
            unselectedLabelColor: const Color(0xFF64748B),
            indicatorColor: const Color(0xFF0F172A),
            indicatorWeight: 3,
            labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            tabs: const [
              Tab(text: 'Tugas Saya'),
              Tab(text: 'Pesanan Tersedia'),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabCtrl,
          children: const [
            _DriverOrdersList(showAvailable: false),
            _DriverOrdersList(showAvailable: true),
          ],
        ),
      ),
    );
  }
}

class _DriverOrdersList extends ConsumerWidget {
  final bool showAvailable;

  const _DriverOrdersList({required this.showAvailable});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = showAvailable
        ? ref.watch(availableOrdersProvider)
        : ref.watch(driverOrdersProvider);
    final showClaim = showAvailable;

    return RefreshIndicator(
      onRefresh: () async {
        if (showAvailable) {
          ref.invalidate(availableOrdersProvider);
        } else {
          ref.invalidate(driverOrdersProvider);
        }
      },
      color: AppColors.primary,
      backgroundColor: Colors.white,
      child: ordersAsync.when(
        data: (orders) {
          if (orders.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: const Icon(Icons.inbox_outlined,
                        size: 48, color: Color(0xFF94A3B8)),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    showClaim
                        ? 'Tidak ada pesanan tersedia'
                        : 'Belum ada tugas',
                    style: const TextStyle(
                        color: Color(0xFF475569),
                        fontSize: 16,
                        fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16).copyWith(bottom: 40),
            itemCount: orders.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (ctx, i) => _DriverOrderCard(
              order: orders[i],
              showClaim: showClaim,
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _DriverOrderCard extends ConsumerWidget {
  final Order order;
  final bool showClaim;

  const _DriverOrderCard({required this.order, this.showClaim = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fmt = DateFormat('dd MMM yyyy, HH:mm', 'id_ID');
    final date = DateTime.tryParse(order.createdAt);

    return GestureDetector(
      onTap: () => context.push('/order/${order.id}'),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0F172A).withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    order.customerName.isEmpty ? 'Pelanggan' : order.customerName,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E293B),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                OrderStatusBadge(status: order.status),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.phone_outlined, size: 16, color: Color(0xFF94A3B8)),
                const SizedBox(width: 6),
                Text(order.phone,
                    style: const TextStyle(
                        fontSize: 13, color: Color(0xFF475569))),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.location_on_rounded, size: 16, color: Color(0xFF94A3B8)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    order.address,
                    style: const TextStyle(
                        fontSize: 13, color: Color(0xFF475569)),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.water_drop_rounded, size: 16, color: Color(0xFF38BDF8)),
                const SizedBox(width: 6),
                Text(order.volume,
                    style: const TextStyle(
                        fontSize: 13, color: Color(0xFF334155), fontWeight: FontWeight.w500)),
                const Spacer(),
                const Icon(Icons.access_time_rounded, size: 14, color: Color(0xFF94A3B8)),
                const SizedBox(width: 4),
                Text(
                  date != null ? fmt.format(date) : '-',
                  style: const TextStyle(
                      fontSize: 12, color: Color(0xFF64748B)),
                ),
              ],
            ),
            if (showClaim) ...[
              const Divider(height: 24, color: Color(0xFFF1F5F9)),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _claimOrder(context, ref),
                  icon: const Icon(Icons.local_shipping_rounded, size: 16),
                  label: const Text('Ambil Pesanan', style: TextStyle(fontWeight: FontWeight.w700)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _claimOrder(BuildContext context, WidgetRef ref) async {
    final user = ref.read(currentUserProvider)!;
    final supabase = ref.read(supabaseProvider);

    try {
      await supabase
          .from('orders')
          .update({'assigned_driver_id': user.id, 'status': 'dikirim'})
          .eq('id', order.id);

      ref.invalidate(driverOrdersProvider);
      ref.invalidate(availableOrdersProvider);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pesanan berhasil diambil!'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }
}
