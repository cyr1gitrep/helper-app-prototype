import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/glass/page_background.dart';
import '../../../../core/widgets/glass/glass_nav.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../helper/data/repositories/helper_repository.dart';
import '../../../helper/data/models/helper_model.dart';
import '../../../../core/utils/mock_data_seeder.dart';
import 'package:flutter/foundation.dart';

class CustomerHomeScreen extends ConsumerStatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  ConsumerState<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends ConsumerState<CustomerHomeScreen> {
  @override
  Widget build(BuildContext context) {
    final helpersAsyncValue = ref.watch(helpersProvider);
    return Scaffold(
      body: PageBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Helper.',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                            letterSpacing: -1.0,
                          ),
                    ),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.add, color: AppColors.textPrimary),
                          onPressed: () => context.push('/customer/history'),
                        ),
                        IconButton(
                          icon: const Icon(Icons.notifications_none, color: AppColors.textPrimary),
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Notifications'),
                                content: const Text('You have no new notifications.'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('Close'),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Stories / Featured Helpers
                      _buildStoriesRow(helpersAsyncValue),

                      // Search Bar
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.03),
                                blurRadius: 10,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const TextField(
                            decoration: InputDecoration(
                              hintText: 'Select or search for services...',
                              hintStyle: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                              border: InputBorder.none,
                              prefixIcon: Icon(Icons.search, color: AppColors.textSecondary),
                              contentPadding: EdgeInsets.symmetric(vertical: 14),
                            ),
                          ),
                        ),
                      ),

                      // Services Category Grid
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        child: Text(
                          'Services',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary),
                        ),
                      ),
                      GridView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.85,
                        ),
                        itemCount: 4,
                        itemBuilder: (context, index) {
                          final categories = [
                            {'name': 'Cleaning', 'icon': Icons.cleaning_services},
                            {'name': 'Plumbing', 'icon': Icons.plumbing},
                            {'name': 'Electrical', 'icon': Icons.flash_on},
                            {'name': 'Gardening', 'icon': Icons.local_florist},
                          ];
                          final cat = categories[index];
                          final name = cat['name'] as String;
                          final icon = cat['icon'] as IconData;
                          return InkWell(
                            onTap: () {
                              context.push('/customer/category/$name');
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.border.withValues(alpha: 0.1)),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  CircleAvatar(
                                    radius: 20,
                                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                                    child: Icon(icon, color: AppColors.primary, size: 20),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    name,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 16),

                      // Recent Chats / Helper List
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        child: Text(
                          'Recent Chats',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ),
                      
                      ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: helpersAsyncValue.when(
                          data: (helpers) => helpers.length,
                          loading: () => 3, // show skeletons
                          error: (e, st) => 1,
                        ),
                        separatorBuilder: (context, index) => const Divider(color: AppColors.border, height: 24),
                        itemBuilder: (context, index) {
                          return helpersAsyncValue.when(
                            data: (helpers) {
                              if (helpers.isEmpty) {
                                return const Padding(
                                  padding: EdgeInsets.all(24.0),
                                  child: Center(child: Text('No helpers available.')),
                                );
                              }
                              final helper = helpers[index];
                              return InkWell(
                                onTap: () {
                                  context.push('/helper/profile/${helper.uid}');
                                },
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
                                              ? Image.network(helper.photoURL!, fit: BoxFit.cover, errorBuilder: (c,e,s) => _buildPlaceholderAvatar())
                                              : _buildPlaceholderAvatar(),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    // Text details
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            helper.displayName,
                                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            helper.categories.isNotEmpty ? helper.categories.first : 'General Services',
                                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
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
                                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                            loading: () => const Center(child: CircularProgressIndicator()),
                            error: (e, st) => Text('Error: $e'),
                          );
                        },
                      ),
                      
                      const SizedBox(height: 100), // padding for bottom nav
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: GlassNav(
        selectedIndex: 0,
        items: const [
          GlassNavItem(icon: Icons.search_outlined, activeIcon: Icons.search, label: 'Discover'),
          GlassNavItem(icon: Icons.chat_bubble_outline, activeIcon: Icons.chat_bubble, label: 'Chats'),
          GlassNavItem(icon: Icons.person_outline, activeIcon: Icons.person, label: 'Profile'),
        ],
        onTap: (index) {
          if (index == 2) {
            context.go('/customer/profile');
          } else if (index == 1) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Chats are not available in this demo.')),
            );
          }
        },
      ),
      floatingActionButton: kDebugMode ? FloatingActionButton(
        onPressed: () async {
          await seedMockData();
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Mock data seeded!')),
          );
        },
        child: const Icon(Icons.data_object),
      ) : null,
    );
  }

  Widget _buildStoriesRow(AsyncValue<List<HelperModel>> helpersAsyncValue) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.primary, // Solid blue card
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Featured Helpers',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 90,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: helpersAsyncValue.when(
                data: (helpers) => helpers.length + 1,
                loading: () => 1,
                error: (e, st) => 1,
              ), // +1 for "Add" button
              itemBuilder: (context, index) {
                if (index == 0) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: Colors.white,
                          child: Icon(Icons.add, color: AppColors.primary, size: 30),
                        ),
                        SizedBox(height: 8),
                        Text('Request', style: TextStyle(color: Colors.white, fontSize: 12)),
                      ],
                    ),
                  );
                }
                return helpersAsyncValue.when(
                  data: (helpers) {
                    final helper = helpers[index - 1];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                            ),
                            child: ClipOval(
                              child: helper.photoURL != null && helper.photoURL!.isNotEmpty
                                  ? Image.network(helper.photoURL!, width: 56, height: 56, fit: BoxFit.cover, errorBuilder: (c,e,s) => const Icon(Icons.person))
                                  : Container(width: 56, height: 56, color: Colors.grey.shade200, child: const Icon(Icons.person, color: Colors.grey)),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            helper.displayName.split(' ')[0],
                            style: const TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        ],
                      ),
                    );
                  },
                  loading: () => const SizedBox(),
                  error: (e, st) => const SizedBox(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildPlaceholderAvatar() {
    return Container(
      color: AppColors.primary.withValues(alpha: 0.1),
      child: const Icon(Icons.person, color: AppColors.primary),
    );
  }
}
