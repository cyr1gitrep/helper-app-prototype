import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/glass/glass_card.dart';
import '../../../../core/widgets/glass/page_background.dart';
import '../../../../core/widgets/glass/glass_nav.dart';
import '../../../../core/providers/auth_provider.dart';

class CustomerProfileScreen extends ConsumerStatefulWidget {
  const CustomerProfileScreen({super.key});

  @override
  ConsumerState<CustomerProfileScreen> createState() => _CustomerProfileScreenState();
}

class _CustomerProfileScreenState extends ConsumerState<CustomerProfileScreen> {
  final _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _updateDisplayName(String uid) async {
    final newName = _nameController.text.trim();
    if (newName.isEmpty) return;

    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'displayName': newName,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update profile: $e')),
        );
      }
    }
  }

  void _showEditDialog(String uid, String currentName) {
    _nameController.text = currentName;
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Display Name'),
          content: TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              hintText: 'Enter new display name',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                await _updateDisplayName(uid);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).value;
    if (user == null) {
      return const Scaffold(body: Center(child: Text('Not authenticated')));
    }

    final profileAsync = ref.watch(userProfileStreamProvider(user.uid));

    return Scaffold(
      body: PageBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
                      onPressed: () => context.go('/customer/home'),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'My Profile',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: profileAsync.when(
                  data: (profile) {
                    final displayName = profile?['displayName'] as String? ?? 'User';
                    final email = profile?['email'] as String? ?? user.email ?? 'No email';
                    final initials = displayName.length >= 2
                        ? displayName.substring(0, 2).toUpperCase()
                        : displayName.toUpperCase();

                    return SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Column(
                        children: [
                          const SizedBox(height: 24),
                          // Avatar
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: AppColors.storyRingGradient,
                            ),
                            child: CircleAvatar(
                              radius: 54,
                              backgroundColor: AppColors.textPrimary,
                              child: Text(
                                initials,
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            displayName,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            email,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 32),
                          GlassCard(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              children: [
                                ListTile(
                                  leading: const Icon(Icons.person_outline, color: AppColors.primary),
                                  title: const Text('Edit Display Name'),
                                  trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                                  onTap: () => _showEditDialog(user.uid, displayName),
                                ),
                                const Divider(color: Colors.black12, height: 24),
                                ListTile(
                                  leading: const Icon(Icons.history, color: AppColors.primary),
                                  title: const Text('Booking History'),
                                  trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                                  onTap: () => context.push('/customer/history'),
                                ),
                                const Divider(color: Colors.black12, height: 24),
                                ListTile(
                                  leading: const Icon(Icons.logout, color: AppColors.danger),
                                  title: const Text(
                                    'Log Out',
                                    style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.bold),
                                  ),
                                  onTap: () async {
                                    await FirebaseAuth.instance.signOut();
                                    if (!context.mounted) return;
                                    context.go('/login');
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, st) => Center(child: Text('Error loading profile: $e')),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: GlassNav(
        selectedIndex: 2, // Profile tab
        items: const [
          GlassNavItem(icon: Icons.search_outlined, activeIcon: Icons.search, label: 'Discover'),
          GlassNavItem(icon: Icons.chat_bubble_outline, activeIcon: Icons.chat_bubble, label: 'Chats'),
          GlassNavItem(icon: Icons.person_outline, activeIcon: Icons.person, label: 'Profile'),
        ],
        onTap: (index) {
          if (index == 0) {
            context.go('/customer/home');
          } else if (index == 1) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Chats are not available in this demo.')),
            );
          }
        },
      ),
    );
  }
}
