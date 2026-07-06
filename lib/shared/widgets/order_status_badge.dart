import 'package:flutter/material.dart';
import '../../core/models/order.dart';
import '../../core/theme/app_theme.dart';

class OrderStatusBadge extends StatelessWidget {
  final OrderStatus status;

  const OrderStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (color, label) = _statusConfig(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.3,
        ),
      ),
    );
  }

  (Color, String) _statusConfig(OrderStatus status) {
    switch (status) {
      case OrderStatus.menunggu:
        return (AppColors.textSecondary, 'Menunggu');
      case OrderStatus.menungguPersetujuan:
        return (AppColors.warning, 'Persetujuan');
      case OrderStatus.diproses:
        return (AppColors.primary, 'Diproses');
      case OrderStatus.dikirim:
        return (const Color(0xFF8B5CF6), 'Dikirim');
      case OrderStatus.selesai:
        return (AppColors.success, 'Selesai');
      case OrderStatus.batal:
        return (AppColors.error, 'Batal');
    }
  }
}
