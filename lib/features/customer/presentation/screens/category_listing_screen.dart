import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/glass/glass_card.dart';
import '../../../../core/widgets/glass/page_background.dart';
import '../../../helper/data/repositories/helper_repository.dart';

class CategoryListingScreen extends ConsumerWidget {
  final String categoryName;

  const CategoryListingScreen({super.key, required this.categoryName});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final helpersAsync = ref.watch(helpersProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('$categoryName Helpers'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/customer/home'),
        ),
      ),
      body: PageBackground(
        child: SafeArea(
          child: helpersAsync.when(
            data: (helpers) {
              // Client-side filter by category name (case-insensitive check or direct match)
              final filteredHelpers = helpers.where((helper) {
                return helper.categories.any((cat) =>
                    cat.toLowerCase().trim() == categoryName.toLowerCase().trim());
              }).toList();

              if (filteredHelpers.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: GlassCard(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.search_off, size: 48, color: AppColors.textSecondary),
                          const SizedBox(height: 16),
                          Text(
                            'No helpers found for "$categoryName".',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 16,
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Try looking for other services or check back later.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: filteredHelpers.length,
                separatorBuilder: (context, index) => const Divider(color: AppColors.border, height: 24),
                itemBuilder: (context, index) {
                  final helper = filteredHelpers[index];
                  final initials = helper.displayName.length >= 2
                      ? helper.displayName.substring(0, 2).toUpperCase()
                      : helper.displayName.toUpperCase();

                  return InkWell(
                    onTap: () {
                      context.push('/helper/profile/${helper.uid}');
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Row(
                        children: [
                          // Avatar
                          Container(
                            width: 56,
                            height: 56,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: AppColors.storyRingGradient,
                            ),
                            padding: const EdgeInsets.all(2),
                            child: Container(
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.surface,
                              ),
                              padding: const EdgeInsets.all(2),
                              child: ClipOval(
                                child: helper.photoURL != null && helper.photoURL!.isNotEmpty
                                    ? Image.network(
                                        helper.photoURL!,
                                        fit: BoxFit.cover,
                                        errorBuilder: (c, e, s) => Container(
                                          color: AppColors.primary,
                                          child: Center(
                                            child: Text(
                                              initials,
                                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                        ),
                                      )
                                    : Container(
                                        color: AppColors.primary,
                                        child: Center(
                                          child: Text(
                                            initials,
                                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                      ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          // Details
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  helper.displayName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  helper.categories.join(', '),
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 13,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '₱${helper.hourlyRate.toStringAsFixed(2)} / hr',
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Action Button
                          Container(
                            decoration: BoxDecoration(
                              gradient: AppColors.brandGradient,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            child: const Text(
                              'Book',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, s) => Center(child: Text('Error loading helpers: $e')),
          ),
        ),
      ),
    );
  }
}
