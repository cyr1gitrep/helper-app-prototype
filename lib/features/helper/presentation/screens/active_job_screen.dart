import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/glass/glass_card.dart';
import '../../../../core/widgets/glass/page_background.dart';
import '../../../../core/widgets/track/timeline_entry.dart';
import '../../../../core/widgets/track/booking_timeline.dart';
import '../../../customer/data/repositories/booking_repository.dart';
import '../../../customer/data/models/booking_model.dart';
import '../../../../core/providers/auth_provider.dart';

class ActiveJobScreen extends ConsumerStatefulWidget {
  final String jobId;

  const ActiveJobScreen({
    super.key,
    required this.jobId,
  });

  @override
  ConsumerState<ActiveJobScreen> createState() => _ActiveJobScreenState();
}

class _ActiveJobScreenState extends ConsumerState<ActiveJobScreen> {
  Future<void> _progressJob(BookingModel booking) async {
    TimelineEntryStatus nextStatus;
    String note;
    if (booking.status == TimelineEntryStatus.accepted) {
      nextStatus = TimelineEntryStatus.inProgress;
      note = 'Helper started the job. Work is underway.';
    } else if (booking.status == TimelineEntryStatus.inProgress) {
      nextStatus = TimelineEntryStatus.completed;
      note = 'Helper completed the job. Awaiting payment.';
    } else {
      return;
    }

    try {
      await ref.read(bookingRepositoryProvider).updateBookingStatus(
        booking.id,
        nextStatus,
        'helper',
        note,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Job status updated successfully!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update job: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookingAsync = ref.watch(bookingStreamProvider(widget.jobId));
    final statusLogAsync = ref.watch(bookingStatusLogProvider(widget.jobId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Active Job Details'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/helper/dashboard'),
        ),
      ),
      body: PageBackground(
        child: bookingAsync.when(
          data: (booking) {
            final customerAsync = ref.watch(userProfileStreamProvider(booking.customerId));
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Customer Details Summary Card
                  customerAsync.when(
                    data: (customer) {
                      final customerName = customer?['displayName'] as String? ?? 'Customer';
                      final phone = customer?['phone'] as String? ?? 'N/A';
                      return GlassCard(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 28,
                              backgroundColor: AppColors.secondary,
                              child: Text(
                                customerName.length >= 2 
                                    ? customerName.substring(0, 2).toUpperCase()
                                    : customerName.toUpperCase(),
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    customerName,
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    booking.serviceDescription,
                                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Address: ${booking.address}',
                                    style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.phone, color: AppColors.secondary),
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Calling $customerName ($phone)...')),
                                );
                              },
                            ),
                          ],
                        ),
                      );
                    },
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (err, stack) => Text('Error loading customer details: $err'),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Job Status Logs',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 12),
                  
                  // Timeline
                  statusLogAsync.when(
                    data: (entries) {
                      if (entries.isEmpty) {
                        return const Center(child: Text('No status logs found.'));
                      }
                      return BookingTimeline(entries: entries);
                    },
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (err, stack) => Text('Error loading logs: $err'),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Actions based on state
                  if (booking.status != TimelineEntryStatus.completed &&
                      booking.status != TimelineEntryStatus.paid &&
                      booking.status != TimelineEntryStatus.reviewLeft &&
                      booking.status != TimelineEntryStatus.cancelled)
                    ElevatedButton(
                      onPressed: () => _progressJob(booking),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: booking.status == TimelineEntryStatus.accepted 
                            ? AppColors.primary 
                            : AppColors.success,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        booking.status == TimelineEntryStatus.accepted 
                            ? 'Start Job' 
                            : 'Complete Job',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                ],
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) => Center(child: Text('Error loading job: $err')),
        ),
      ),
    );
  }
}

