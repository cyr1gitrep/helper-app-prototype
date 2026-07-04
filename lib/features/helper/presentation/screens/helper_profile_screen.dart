import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/glass/page_background.dart';
import '../../data/repositories/helper_repository.dart';
import '../../../../core/widgets/shared/state_feedback.dart';

class HelperProfileScreen extends ConsumerWidget {
  final String helperId;

  const HelperProfileScreen({super.key, required this.helperId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final helperAsync = ref.watch(helperStreamProvider(helperId));
    final reviewsAsync = ref.watch(helperReviewsProvider(helperId));

    return helperAsync.when(
      data: (helper) {
        final username = helper.displayName.toLowerCase().replaceAll(' ', '_');
        return DefaultTabController(
          length: 2,
          child: Scaffold(
            appBar: AppBar(
              title: Text(username, style: const TextStyle(fontWeight: FontWeight.bold)),
              actions: [
                IconButton(icon: const Icon(Icons.menu), onPressed: () {}),
              ],
            ),
            body: PageBackground(
              child: NestedScrollView(
                headerSliverBuilder: (context, _) {
                  return [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(3),
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: AppColors.storyRingGradient,
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.all(2),
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.surface,
                                    ),
                                    child: CircleAvatar(
                                      radius: 36,
                                      backgroundColor: AppColors.textPrimary,
                                      backgroundImage: helper.photoURL != null && helper.photoURL!.isNotEmpty
                                          ? NetworkImage(helper.photoURL!)
                                          : null,
                                      child: helper.photoURL == null || helper.photoURL!.isEmpty
                                          ? Text(
                                              helper.displayName.length >= 2
                                                  ? helper.displayName.substring(0, 2).toUpperCase()
                                                  : helper.displayName.toUpperCase(),
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 22,
                                              ),
                                            )
                                          : null,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                    children: [
                                      _StatColumn(value: '${helper.completedJobs}', label: 'jobs'),
                                      _StatColumn(value: helper.rating.toStringAsFixed(1), label: 'rating'),
                                      reviewsAsync.when(
                                        data: (reviews) => _StatColumn(value: '${reviews.length}', label: 'reviews'),
                                        loading: () => const _StatColumn(value: '...', label: 'reviews'),
                                        error: (e, s) => const _StatColumn(value: '0', label: 'reviews'),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            
                            Text(
                              helper.displayName,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textPrimary),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${helper.bio}\nHourly Rate: ₱${helper.hourlyRate.toStringAsFixed(2)} / hr 💰',
                              style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              helper.categories.map((c) => '#${c.toLowerCase().replaceAll(' ', '')}').join(' '),
                              style: const TextStyle(fontSize: 14, color: AppColors.primary),
                            ),
                            const SizedBox(height: 16),

                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient: AppColors.brandGradient,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: ElevatedButton(
                                      onPressed: () {
                                        context.push('/customer/book/$helperId/step1');
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.transparent,
                                        shadowColor: Colors.transparent,
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                        padding: const EdgeInsets.symmetric(vertical: 8),
                                      ),
                                      child: const Text('Book Now', style: TextStyle(fontWeight: FontWeight.w600)),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () {},
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFEFEFEF),
                                      foregroundColor: AppColors.textPrimary,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                      padding: const EdgeInsets.symmetric(vertical: 8),
                                    ),
                                    child: const Text('Message', style: TextStyle(fontWeight: FontWeight.w600)),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  onPressed: () {},
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFEFEFEF),
                                    foregroundColor: AppColors.textPrimary,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                    padding: const EdgeInsets.symmetric(vertical: 8),
                                    minimumSize: const Size(40, 36),
                                  ),
                                  child: const Icon(Icons.person_add, size: 18),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),

                            SizedBox(
                              height: 85,
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                children: const [
                                  _HighlightItem(label: 'Deep Clean', icon: Icons.clean_hands),
                                  _HighlightItem(label: 'Organize', icon: Icons.inventory_2),
                                  _HighlightItem(label: 'Reviews', icon: Icons.star),
                                  _HighlightItem(label: 'New', icon: Icons.add, isNew: true),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SliverAppBar(
                      pinned: true,
                      toolbarHeight: 0,
                      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                      bottom: TabBar(
                        indicatorColor: AppColors.textPrimary,
                        labelColor: AppColors.textPrimary,
                        unselectedLabelColor: AppColors.textMuted,
                        indicatorSize: TabBarIndicatorSize.tab,
                        indicatorWeight: 1,
                        tabs: const [
                          Tab(icon: Icon(Icons.grid_on)),
                          Tab(icon: Icon(Icons.assignment_ind_outlined)),
                        ],
                      ),
                    ),
                  ];
                },
                body: TabBarView(
                  children: [
                    const _PastWorksGrid(),
                    _ReviewsList(helperId: helperId),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      loading: () => const Scaffold(
        body: Center(
          child: ShimmerPlaceholder(width: double.infinity, height: 300),
        ),
      ),
      error: (e, s) => Scaffold(
        body: StyledErrorCard(
          message: '$e',
          onRetry: () => ref.invalidate(helperStreamProvider(helperId)),
        ),
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final String value;
  final String label;

  const _StatColumn({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
        ),
      ],
    );
  }
}

class _HighlightItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isNew;

  const _HighlightItem({required this.label, required this.icon, this.isNew = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 16.0),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border, width: 1),
            ),
            child: CircleAvatar(
              radius: 28,
              backgroundColor: isNew ? Colors.transparent : const Color(0xFFFAFAFA),
              child: Icon(icon, color: AppColors.textPrimary, size: 28),
            ),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textPrimary)),
        ],
      ),
    );
  }
}

class _PastWorksGrid extends StatelessWidget {
  const _PastWorksGrid();

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.only(top: 2), // small top padding
      itemCount: 15,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
      ),
      itemBuilder: (context, index) {
        return Container(
          color: const Color(0xFFEFEFEF),
          child: Center(
            child: Icon(Icons.image_outlined, color: AppColors.textMuted.withValues(alpha: 0.5), size: 28),
          ),
        );
      },
    );
  }
}

class _ReviewsList extends ConsumerWidget {
  final String helperId;

  const _ReviewsList({required this.helperId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviewsAsync = ref.watch(helperReviewsProvider(helperId));

    return reviewsAsync.when(
      data: (reviews) {
        if (reviews.isEmpty) {
          return const Center(
            child: Text(
              'No reviews yet.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: reviews.length,
          separatorBuilder: (context, index) => const Divider(color: AppColors.border, height: 32),
          itemBuilder: (context, index) {
            final review = reviews[index];
            final rating = (review['rating'] as num?)?.toDouble() ?? 5.0;
            final reviewerName = review['reviewerName'] ?? 'Anonymous';
            final comment = review['comment'] ?? '';

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CircleAvatar(
                  radius: 16,
                  backgroundColor: AppColors.primary,
                  child: Icon(Icons.person, size: 16, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            reviewerName,
                            style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary, fontSize: 13),
                          ),
                          const SizedBox(width: 8),
                          Row(
                            children: List.generate(
                              5,
                              (index) => Icon(
                                Icons.star,
                                size: 12,
                                color: index < rating ? Colors.amber : Colors.grey[300],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        comment,
                        style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => Center(child: Text('Error loading reviews: $e')),
    );
  }
}
