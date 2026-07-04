import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/glass/glass_card.dart';
import '../../../../core/widgets/glass/page_background.dart';
import '../../../../core/widgets/glass/glass_nav.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../customer/data/repositories/booking_repository.dart';
import '../../../customer/data/models/booking_model.dart';
import '../../../../core/widgets/track/timeline_entry.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../data/repositories/helper_repository.dart';

class HelperDashboardScreen extends ConsumerStatefulWidget {
  const HelperDashboardScreen({super.key});

  @override
  ConsumerState<HelperDashboardScreen> createState() => _HelperDashboardScreenState();
}

class _HelperDashboardScreenState extends ConsumerState<HelperDashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final helperUid = ref.watch(authStateProvider).value?.uid ?? '';
    final bookingsAsync = ref.watch(helperBookingsProvider(helperUid));
    final helperAsync = ref.watch(helperStreamProvider(helperUid));

    final double earnings = bookingsAsync.when(
      data: (bookings) => bookings
          .where((b) =>
              b.status == TimelineEntryStatus.completed ||
              b.status == TimelineEntryStatus.paid ||
              b.status == TimelineEntryStatus.reviewLeft)
          .fold(0.0, (sum, b) => sum + (b.totalAmount - b.platformFee)),
      loading: () => 0.0,
      error: (_, __) => 0.0,
    );

    final int completedCount = bookingsAsync.when(
      data: (bookings) => bookings
          .where((b) =>
              b.status == TimelineEntryStatus.completed ||
              b.status == TimelineEntryStatus.paid ||
              b.status == TimelineEntryStatus.reviewLeft)
          .length,
      loading: () => 0,
      error: (_, __) => 0,
    );

    final double rating = helperAsync.when(
      data: (h) => h.rating,
      loading: () => 0.0,
      error: (_, __) => 0.0,
    );

    return Scaffold(
      body: PageBackground(
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Helper Dashboard',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Manage your gigs & earnings',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                        ),
                      ],
                    ),
                    const CircleAvatar(
                      radius: 24,
                      backgroundColor: AppColors.secondary,
                      child: Icon(Icons.handyman, color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                Row(
                  children: [
                    Expanded(
                      child: GlassCard(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Column(
                          children: [
                            Text(
                              'PHP ${earnings.toStringAsFixed(2)}',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.success,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Earnings',
                              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GlassCard(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Column(
                          children: [
                            Text(
                              '$completedCount',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Jobs Done',
                              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GlassCard(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Column(
                          children: [
                            Text(
                              rating > 0 ? rating.toStringAsFixed(1) : '0.0',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.warning,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Rating',
                              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const Text(
                  'Active Gigs',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 12),
                _buildActiveGigs(),
                const SizedBox(height: 28),
                const Text(
                  'Available Jobs (Nearby)',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 12),
                GlassCard(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.secondary.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.flash_on, color: AppColors.secondary),
                      ),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Electrical Repair',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textPrimary),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Est: 2 hours • PHP 400.00 / hr',
                              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Job accepted! Added to My Jobs.')),
                          );
                        },
                        child: const Text('Accept'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: GlassNav(
        selectedIndex: 0,
        items: const [
          GlassNavItem(icon: Icons.dashboard_outlined, activeIcon: Icons.dashboard, label: 'Dashboard'),
          GlassNavItem(icon: Icons.work_outline, activeIcon: Icons.work, label: 'Jobs'),
          GlassNavItem(icon: Icons.history_outlined, activeIcon: Icons.history, label: 'History'),
          GlassNavItem(icon: Icons.person_outline, activeIcon: Icons.person, label: 'Profile'),
        ],
        onTap: (index) {
          if (index == 2) {
            context.push('/helper/history');
          } else if (index == 3) {
            context.go('/login');
          }
        },
      ),
    );
  }

  Widget _buildActiveGigs() {
    final helperUid = ref.watch(authStateProvider).value?.uid ?? '';
    final activeBookingsAsync = ref.watch(helperActiveBookingsProvider(helperUid));

    return activeBookingsAsync.when(
      data: (bookings) {
        if (bookings.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Text(
              'No active gigs right now.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          );
        }

        return Column(
          children: bookings.map((booking) => _buildGigCard(booking)).toList(),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, st) => Text('Error loading gigs: $e'),
    );
  }

  Widget _buildGigCard(BookingModel booking) {
    String actionLabel = '';
    TimelineEntryStatus nextStatus = TimelineEntryStatus.pending;

    if (booking.status == TimelineEntryStatus.pending) {
      actionLabel = 'Accept Gig';
      nextStatus = TimelineEntryStatus.accepted;
    } else if (booking.status == TimelineEntryStatus.accepted) {
      actionLabel = 'Start Job';
      nextStatus = TimelineEntryStatus.inProgress;
    } else if (booking.status == TimelineEntryStatus.inProgress) {
      actionLabel = 'Complete Job';
      nextStatus = TimelineEntryStatus.completed;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  booking.serviceDescription,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    booking.status.label.toUpperCase(),
                    style: const TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Customer ID: ${booking.customerId}',
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
            const SizedBox(height: 4),
            Text(
              'Address: ${booking.address}',
              style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: actionLabel.isEmpty
                        ? null
                        : () async {
                            final helperUid = ref.read(authStateProvider).value?.uid ?? 'helper';
                            await ref.read(bookingRepositoryProvider).updateBookingStatus(
                                  booking.id,
                                  nextStatus,
                                  helperUid,
                                  'Helper advanced status to $nextStatus',
                                );
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Status updated successfully!')),
                            );
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: Text(actionLabel.isEmpty ? 'View Timeline' : actionLabel),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: () {
                    context.push('/helper/job/${booking.id}');
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Icon(Icons.arrow_forward),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
