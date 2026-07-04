import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/glass/glass_card.dart';
import '../../../../core/widgets/glass/page_background.dart';
import '../../../../core/widgets/track/timeline_entry.dart';
import '../../../../core/widgets/shared/history_item_badge.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../customer/data/repositories/booking_repository.dart';
import '../../../customer/data/models/booking_model.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/widgets/shared/state_feedback.dart';

class JobHistoryScreen extends ConsumerWidget {
  const JobHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).value;
    if (user == null) {
      return const Scaffold(body: Center(child: Text('Please log in')));
    }

    final bookingsAsync = ref.watch(helperBookingsProvider(user.uid));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Job History'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/helper/dashboard'),
        ),
      ),
      body: PageBackground(
        child: bookingsAsync.when(
          data: (bookings) {
            final completedJobs = bookings.where((booking) =>
              booking.status == TimelineEntryStatus.completed ||
              booking.status == TimelineEntryStatus.paid ||
              booking.status == TimelineEntryStatus.reviewLeft
            ).toList();

            if (completedJobs.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(24.0),
                  child: Text(
                    'No completed jobs yet',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: completedJobs.length,
              itemBuilder: (context, index) {
                final booking = completedJobs[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: GestureDetector(
                    onTap: () {
                      context.push('/helper/job/${booking.id}');
                    },
                    child: _JobHistoryTile(booking: booking),
                  ),
                );
              },
            );
          },
          loading: () => ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: 3,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) => const ShimmerPlaceholder(width: double.infinity, height: 80),
          ),
          error: (err, stack) => StyledErrorCard(
            message: '$err',
            onRetry: () => ref.invalidate(helperBookingsProvider(user.uid)),
          ),
        ),
      ),
    );
  }
}

class _JobHistoryTile extends ConsumerWidget {
  final BookingModel booking;

  const _JobHistoryTile({required this.booking});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customerAsync = ref.watch(userProfileStreamProvider(booking.customerId));

    return customerAsync.when(
      data: (customer) {
        final customerName = customer?['displayName'] as String? ?? 'Customer';
        return GlassCard(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.handyman,
                  color: AppColors.secondary,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.serviceDescription,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Customer: $customerName',
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Date: ${DateFormatter.format(booking.scheduledAt)}',
                      style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '+PHP ${(booking.totalAmount - booking.platformFee).toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.success),
                  ),
                  const SizedBox(height: 6),
                  TimelineStatusBadge(status: booking.status),
                ],
              ),
            ],
          ),
        );
      },
      loading: () => const GlassCard(
        padding: EdgeInsets.all(16),
        child: SizedBox(height: 48, child: Center(child: CircularProgressIndicator())),
      ),
      error: (err, stack) => GlassCard(
        padding: const EdgeInsets.all(16),
        child: Text('Error loading customer details'),
      ),
    );
  }
}

