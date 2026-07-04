import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/glass/glass_card.dart';
import '../../../../core/widgets/glass/page_background.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/track/booking_timeline.dart';
import '../../../../core/widgets/track/timeline_entry.dart';
import '../../data/repositories/booking_repository.dart';
import '../../../helper/data/repositories/helper_repository.dart';

class BookingTrackerScreen extends ConsumerWidget {
  final String bookingId;

  const BookingTrackerScreen({
    super.key,
    required this.bookingId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingAsync = ref.watch(bookingStreamProvider(bookingId));
    final statusLogAsync = ref.watch(bookingStatusLogProvider(bookingId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Active Booking Tracker'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/customer/home'),
        ),
      ),
      body: PageBackground(
        child: bookingAsync.when(
          data: (booking) {
            final helperAsync = ref.watch(helperStreamProvider(booking.helperId));
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Helper Details Summary Card
                  helperAsync.when(
                    data: (helper) {
                      return GlassCard(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 28,
                              backgroundColor: AppColors.primary,
                              backgroundImage: helper.photoURL != null && helper.photoURL!.isNotEmpty
                                  ? NetworkImage(helper.photoURL!)
                                  : null,
                              child: helper.photoURL == null || helper.photoURL!.isEmpty
                                  ? Text(
                                      helper.displayName.length >= 2
                                          ? helper.displayName.substring(0, 2).toUpperCase()
                                          : helper.displayName.toUpperCase(),
                                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    helper.displayName,
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    helper.categories.isNotEmpty ? helper.categories.first : 'Helper Service',
                                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      'PHP ${helper.hourlyRate.toStringAsFixed(2)} / hr',
                                      style: const TextStyle(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.phone, color: AppColors.primary),
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Calling ${helper.displayName}...')),
                                );
                              },
                            ),
                          ],
                        ),
                      );
                    },
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (err, stack) => Text('Error loading helper: $err'),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Service Progress',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 12),
                  // Timeline
                  statusLogAsync.when(
                    data: (entries) {
                      if (entries.isEmpty) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(24.0),
                            child: Text('No tracking data available yet.', style: TextStyle(color: AppColors.textSecondary)),
                          ),
                        );
                      }
                      return BookingTimeline(entries: entries);
                    },
                    loading: () => const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator())),
                    error: (e, st) => Center(child: Text('Error: $e')),
                  ),
                  const SizedBox(height: 24),
                  if (booking.status == TimelineEntryStatus.completed)
                    ElevatedButton(
                      onPressed: () {
                        context.go('/customer/booking/${booking.id}/pay');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.success,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Proceed to Payment', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  if (booking.status == TimelineEntryStatus.paid)
                    ElevatedButton(
                      onPressed: () {
                        context.go('/customer/booking/${booking.id}/review');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Leave a Review', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                ],
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) => Center(child: Text('Error loading booking: $err')),
        ),
      ),
    );
  }
}

