import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/models/order.dart';
import '../../../core/models/profile.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/order_status_badge.dart';

final orderDetailProvider =
    FutureProvider.family<Order, String>((ref, orderId) async {
  final supabase = ref.watch(supabaseProvider);
  final response =
      await supabase.from('orders').select().eq('id', orderId).single();
  return Order.fromMap(response);
});

class OrderDetailScreen extends ConsumerWidget {
  final String orderId;

  const OrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(orderDetailProvider(orderId));

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Detail Pesanan', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        backgroundColor: Colors.white,
        elevation: 1,
        shadowColor: const Color(0xFF0F172A).withOpacity(0.06),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, size: 20),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/');
            }
          },
        ),
      ),
      body: orderAsync.when(
        data: (order) => _OrderDetailBody(order: order),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _OrderDetailBody extends ConsumerWidget {
  final Order order;

  const _OrderDetailBody({required this.order});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(authNotifierProvider);
    final profile = profileAsync.value;
    final fmt = DateFormat('dd MMMM yyyy, HH:mm', 'id_ID');
    final fmtCurrency = NumberFormat.currency(
        locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    final createdDate = DateTime.tryParse(order.createdAt);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16).copyWith(bottom: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header card
          _InfoCard(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '#${order.id.substring(0, 8).toUpperCase()}',
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        createdDate != null ? fmt.format(createdDate) : '-',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                  OrderStatusBadge(status: order.status),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Customer info
          const _SectionTitle(title: 'Informasi Pelanggan'),
          _InfoCard(
            children: [
              _InfoRow(
                  icon: Icons.person_rounded,
                  label: 'Nama',
                  value: order.customerName.isEmpty ? '-' : order.customerName),
              _InfoRow(
                  icon: Icons.phone_rounded,
                  label: 'Telepon',
                  value: order.phone),
              _InfoRow(
                  icon: Icons.location_on_rounded,
                  label: 'Alamat',
                  value: order.address),
            ],
          ),
          const SizedBox(height: 20),

          // Order info
          const _SectionTitle(title: 'Detail Pesanan'),
          _InfoCard(
            children: [
              _InfoRow(
                  icon: Icons.water_drop_rounded,
                  label: 'Volume',
                  value: order.volume),
              if (order.scheduleAt != null)
                _InfoRow(
                    icon: Icons.schedule_rounded,
                    label: 'Jadwal',
                    value: order.scheduleAt!),
              if (order.notes != null && order.notes!.isNotEmpty)
                _InfoRow(
                    icon: Icons.note_rounded,
                    label: 'Catatan',
                    value: order.notes!),
            ],
          ),
          const SizedBox(height: 20),

          // Payment info
          const _SectionTitle(title: 'Pembayaran'),
          _InfoCard(
            children: [
              _InfoRow(
                  icon: Icons.account_balance_rounded,
                  label: 'Metode',
                  value: order.paymentMethod.label),
              _InfoRow(
                icon: Icons.receipt_long_rounded,
                label: 'Status',
                value: order.paymentStatus.label,
                valueColor: _paymentStatusColor(order.paymentStatus),
              ),
              if (order.paymentAmount > 0)
                _InfoRow(
                    icon: Icons.payments_rounded,
                    label: 'Total',
                    value: fmtCurrency.format(order.paymentAmount),
                    valueColor: const Color(0xFF16A34A),
                    isBold: true),
            ],
          ),
          const SizedBox(height: 20),

          // Rating section if completed
          if (order.status == OrderStatus.selesai && order.rating != null) ...[
            const _SectionTitle(title: 'Rating & Ulasan'),
            _InfoCard(
              children: [
                Row(
                  children: List.generate(
                    5,
                    (i) => Icon(
                      i < (order.rating ?? 0)
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: const Color(0xFFF59E0B),
                      size: 24,
                    ),
                  ),
                ),
                if (order.review != null && order.review!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    order.review!,
                    style: const TextStyle(color: Color(0xFF334155), height: 1.5),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 20),
          ],

          // Driver actions
          if (profile?.role == UserRole.driver &&
              order.status == OrderStatus.dikirim &&
              order.assignedDriverId != null) ...[
            const _SectionTitle(title: 'Aksi Supir'),
            _DriverActionButton(order: order),
            const SizedBox(height: 20),
          ],

          // Rating form if selesai and no rating yet (customer)
          if (profile?.role == UserRole.customer &&
              order.status == OrderStatus.selesai &&
              order.rating == null) ...[
            _RatingForm(order: order),
            const SizedBox(height: 20),
          ],
        ],
      ),
    );
  }

  Color _paymentStatusColor(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.lunas:
        return const Color(0xFF16A34A);
      case PaymentStatus.menungguVerifikasi:
        return const Color(0xFFD97706);
      default:
        return const Color(0xFFDC2626);
    }
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 15,
          color: Color(0xFF0F172A),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final List<Widget> children;
  const _InfoCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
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
        children: children
            .expand((w) => [w, const SizedBox(height: 12)])
            .take(children.length * 2 - 1)
            .toList(),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final bool isBold;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: const Color(0xFF94A3B8)),
        const SizedBox(width: 8),
        SizedBox(
          width: 70,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF64748B),
            ),
          ),
        ),
        const Text(': ', style: TextStyle(color: Color(0xFF64748B))),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 14,
              color: valueColor ?? const Color(0xFF1E293B),
              fontWeight: isBold || valueColor != null
                  ? FontWeight.w700
                  : FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _DriverActionButton extends ConsumerWidget {
  final Order order;
  const _DriverActionButton({required this.order});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton.icon(
        onPressed: () => _completeOrder(context, ref),
        icon: const Icon(Icons.check_circle_rounded),
        label: const Text('Tandai Selesai', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF16A34A),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 0,
        ),
      ),
    );
  }

  Future<void> _completeOrder(BuildContext context, WidgetRef ref) async {
    final supabase = ref.read(supabaseProvider);
    try {
      await supabase
          .from('orders')
          .update({'status': 'selesai'}).eq('id', order.id);
      ref.invalidate(orderDetailProvider(order.id));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Pesanan selesai!'),
              backgroundColor: AppColors.success),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Gagal: $e'),
              backgroundColor: AppColors.error),
        );
      }
    }
  }
}

class _RatingForm extends ConsumerStatefulWidget {
  final Order order;
  const _RatingForm({required this.order});

  @override
  ConsumerState<_RatingForm> createState() => _RatingFormState();
}

class _RatingFormState extends ConsumerState<_RatingForm> {
  int _rating = 5;
  final _reviewCtrl = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _reviewCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _isLoading = true);
    final supabase = ref.read(supabaseProvider);
    try {
      await supabase.from('orders').update({
        'rating': _rating,
        'review': _reviewCtrl.text.trim().isEmpty ? null : _reviewCtrl.text.trim(),
      }).eq('id', widget.order.id);

      ref.invalidate(orderDetailProvider(widget.order.id));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal: $e'), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle(title: 'Berikan Penilaian Anda'),
        Container(
          padding: const EdgeInsets.all(20),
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
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  5,
                  (i) => GestureDetector(
                    onTap: () => setState(() => _rating = i + 1),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Icon(
                        i < _rating
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        color: const Color(0xFFF59E0B),
                        size: 40,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _reviewCtrl,
                style: const TextStyle(color: Color(0xFF1E293B), fontSize: 14),
                decoration: InputDecoration(
                  labelText: 'Ulasan (opsional)',
                  labelStyle: const TextStyle(color: Color(0xFF64748B)),
                  hintText: 'Ceritakan pengalaman Anda...',
                  hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 1.5),
                  ),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Kirim Penilaian', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
