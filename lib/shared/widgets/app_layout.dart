import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/models/profile.dart';
import '../../core/theme/app_theme.dart';

class AppLayout extends ConsumerWidget {
  final Widget child;
  final int currentIndex;

  const AppLayout({
    super.key,
    required this.child,
    this.currentIndex = 0,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(authNotifierProvider);
    final user = ref.watch(currentUserProvider);
    
    // Default fallback
    String displayName = user?.email ?? 'Guest';
    UserRole role = UserRole.customer;

    profileAsync.whenData((profile) {
      if (profile != null) {
        displayName = profile.name ?? displayName;
        role = profile.role;
      }
    });

    final initial = displayName.isNotEmpty ? displayName[0].toUpperCase() : 'G';

    return Scaffold(
      // ─── Top Bar (matches web mobile topbar) ──────────────
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            border: const Border(
                bottom: BorderSide(color: AppColors.borderLight, width: 1)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withOpacity(0.06),
                blurRadius: 3,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Brand (matches web .topbar-brand)
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset(
                          'assets/images/logobwj.jpeg',
                          width: 34,
                          height: 34,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Center(
                              child: Text('B',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Tracking Air',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 17,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  // Avatar (matches web .topbar-avatar)
                  GestureDetector(
                    onTap: () => _showProfileDropdown(context, ref, displayName, role),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Color(0xFF0F172A),
                            Color(0xFF334155),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          initial,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: child,
      // ─── Bottom Navigation (matches web .bottom-nav) ──────
      bottomNavigationBar: _buildBottomNav(context, role, currentIndex),
    );
  }

  void _showProfileDropdown(
      BuildContext context, WidgetRef ref, String displayName, UserRole role) {
    final roleLabel = switch (role) {
      UserRole.admin => 'admin',
      UserRole.driver => 'driver',
      _ => 'customer',
    };

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            const SizedBox(height: 12),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.borderLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(top: 12),
              decoration: const BoxDecoration(
                color: Color(0xFFF8FAFC),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: AppColors.textPrimary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          roleLabel,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            // Profile
            ListTile(
              leading: const Icon(Icons.person_outline_rounded,
                  color: AppColors.textSecondary),
              title: const Text('Profil Saya',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary)),
              onTap: () {
                Navigator.pop(ctx);
                context.push('/profile');
              },
            ),
            // Logout
            ListTile(
              leading: const Icon(Icons.logout_rounded, color: AppColors.error),
              title: const Text('Logout',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.error)),
              onTap: () async {
                Navigator.pop(ctx);
                await ref.read(authNotifierProvider.notifier).signOut();
                if (context.mounted) context.go('/login');
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav(BuildContext context, UserRole role, int current) {
    final items = _getNavItems(role);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(
            top: BorderSide(color: AppColors.borderLight, width: 1)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: items.asMap().entries.map((entry) {
              final i = entry.key;
              final item = entry.value;
              final isActive = i == current;

              return Expanded(
                child: GestureDetector(
                  onTap: () => _handleNavTap(context, role, i),
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Icon container (matches web .bottom-nav-icon)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.elasticOut,
                        width: 44,
                        height: 34,
                        transform: Matrix4.translationValues(
                            0, isActive ? -2 : 0, 0),
                        decoration: BoxDecoration(
                          color: isActive
                              ? const Color(0xFF0F172A)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: isActive
                              ? [
                                  BoxShadow(
                                    color: const Color(0xFF0F172A)
                                        .withOpacity(0.25),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ]
                              : null,
                        ),
                        child: Icon(
                          item.icon,
                          size: 22,
                          color: isActive
                              ? Colors.white
                              : const Color(0xFF94A3B8),
                        ),
                      ),
                      const SizedBox(height: 4),
                      // Label
                      Text(
                        item.label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isActive
                              ? const Color(0xFF0F172A)
                              : const Color(0xFF94A3B8),
                          letterSpacing: 0.02,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  List<_NavItem> _getNavItems(UserRole role) {
    if (role == UserRole.admin) {
      return [
        _NavItem(Icons.receipt_long_rounded, 'Pesanan'),
        _NavItem(Icons.verified_user_outlined, 'Persetujuan'),
        _NavItem(Icons.gps_fixed_rounded, 'Lacak'),
        _NavItem(Icons.grid_view_rounded, 'Dasbor'),
        _NavItem(Icons.card_giftcard_rounded, 'Hadiah'),
        _NavItem(Icons.people_alt_outlined, 'Users'),
      ];
    } else if (role == UserRole.driver) {
      return [
        _NavItem(Icons.local_shipping_rounded, 'Supir'),
      ];
    } else {
      // Customer (matches web sidebar nav for customer)
      return [
        _NavItem(Icons.receipt_long_rounded, 'Pesanan'),
        _NavItem(Icons.add_circle_outline_rounded, 'Buat'),
        _NavItem(Icons.card_giftcard_rounded, 'Hadiah'),
      ];
    }
  }

  void _handleNavTap(BuildContext context, UserRole role, int index) {
    if (role == UserRole.admin) {
      switch (index) {
        case 0:
          context.go('/admin');
        case 1:
        case 2:
        case 3:
          context.go('/admin');
        case 4:
        case 5:
          context.go('/admin');
      }
    } else if (role == UserRole.driver) {
      if (index == 0) context.go('/driver');
    } else {
      // Customer
      if (index == 0) context.go('/customer');
    }
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  _NavItem(this.icon, this.label);
}
