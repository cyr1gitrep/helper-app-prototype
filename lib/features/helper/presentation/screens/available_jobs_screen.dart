import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/glass/glass_card.dart';
import '../../../../core/widgets/glass/page_background.dart';
import '../../../../core/widgets/glass/glass_nav.dart';

class AvailableJobModel {
  final String id;
  final String category;
  final String location;
  final String rate;
  final IconData icon;
  final String time;

  AvailableJobModel({
    required this.id,
    required this.category,
    required this.location,
    required this.rate,
    required this.icon,
    required this.time,
  });
}

class AvailableJobsNotifier extends Notifier<List<AvailableJobModel>> {
  @override
  List<AvailableJobModel> build() {
    return [
      AvailableJobModel(
        id: 'req-1',
        category: 'Electrical Repair',
        location: 'Makati City',
        rate: 'PHP 400/hr',
        icon: Icons.flash_on,
        time: 'Today\n10:00 AM',
      ),
      AvailableJobModel(
        id: 'req-2',
        category: 'House Cleaning',
        location: 'Pasig City',
        rate: 'PHP 300/hr',
        icon: Icons.cleaning_services,
        time: 'Today\n11:00 AM',
      ),
      AvailableJobModel(
        id: 'req-3',
        category: 'Plumbing',
        location: 'Taguig City',
        rate: 'PHP 500/hr',
        icon: Icons.plumbing,
        time: 'Today\n12:00 PM',
      ),
    ];
  }

  void acceptJob(String id) {
    state = state.where((job) => job.id != id).toList();
  }
}

final availableJobsListProvider = NotifierProvider<AvailableJobsNotifier, List<AvailableJobModel>>(() {
  return AvailableJobsNotifier();
});

class AvailableJobsScreen extends ConsumerWidget {
  const AvailableJobsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jobs = ref.watch(availableJobsListProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Available Jobs'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: PageBackground(
        child: SafeArea(
          bottom: false,
          child: jobs.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: GlassCard(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.work_off_outlined, size: 48, color: AppColors.textSecondary),
                          const SizedBox(height: 16),
                          const Text(
                            'No available jobs nearby',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Check back later for new gig requests.',
                            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: jobs.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    return _buildJobCard(context, ref, jobs[index]);
                  },
                ),
        ),
      ),
      bottomNavigationBar: GlassNav(
        selectedIndex: 1, // "Jobs" tab
        items: const [
          GlassNavItem(icon: Icons.dashboard_outlined, activeIcon: Icons.dashboard, label: 'Dashboard'),
          GlassNavItem(icon: Icons.work_outline, activeIcon: Icons.work, label: 'Jobs'),
          GlassNavItem(icon: Icons.history_outlined, activeIcon: Icons.history, label: 'History'),
          GlassNavItem(icon: Icons.person_outline, activeIcon: Icons.person, label: 'Profile'),
        ],
        onTap: (index) {
          if (index == 0) {
            context.go('/helper/dashboard');
          } else if (index == 2) {
            context.push('/helper/history');
          } else if (index == 3) {
            context.go('/login');
          }
        },
      ),
    );
  }

  Widget _buildJobCard(BuildContext context, WidgetRef ref, AvailableJobModel job) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(job.icon, color: AppColors.secondary),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.category,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Location: ${job.location}',
                      style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              Text(
                job.time,
                textAlign: TextAlign.right,
                style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Colors.black12, height: 1),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                job.rate,
                style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
              ElevatedButton(
                onPressed: () {
                  ref.read(availableJobsListProvider.notifier).acceptJob(job.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${job.category} job accepted! Added to My Jobs.')),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  elevation: 0,
                ),
                child: const Text('Accept Job', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
