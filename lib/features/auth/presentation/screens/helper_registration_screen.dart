import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/glass/glass_card.dart';
import '../../../../core/widgets/glass/page_background.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HelperRegistrationScreen extends StatefulWidget {
  const HelperRegistrationScreen({super.key});

  @override
  State<HelperRegistrationScreen> createState() => _HelperRegistrationScreenState();
}

class _HelperRegistrationScreenState extends State<HelperRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _rateController = TextEditingController();
  final _bioController = TextEditingController();
  
  final List<String> _categories = ['Cleaning', 'Plumbing', 'Electrical', 'Gardening', 'Laundry', 'Moving'];
  final List<String> _selectedCategories = [];
  
  final List<String> _idTypes = ['National ID', 'Driver\'s License', 'Passport', 'UMID', 'Postal ID', 'PRC ID'];
  String? _selectedIdType;
  bool _idUploaded = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _rateController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => context.pop(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Register as a Helper',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  GlassCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Full Name',
                            prefixIcon: Icon(Icons.person_outline),
                            border: UnderlineInputBorder(),
                          ),
                          validator: (val) => val == null || val.isEmpty ? 'Enter your name' : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Email Address',
                            prefixIcon: Icon(Icons.email_outlined),
                            border: UnderlineInputBorder(),
                          ),
                          validator: (val) => val == null || !val.contains('@') ? 'Enter a valid email' : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: 'Password',
                            prefixIcon: Icon(Icons.lock_outline),
                            border: UnderlineInputBorder(),
                          ),
                          // [M-2] NIST-aligned: ≥8 chars, must contain a letter and a digit.
                          validator: (val) {
                            if (val == null || val.length < 8) return 'Password must be at least 8 characters';
                            if (!val.contains(RegExp(r'[A-Za-z]'))) return 'Password must contain at least one letter';
                            if (!val.contains(RegExp(r'[0-9]'))) return 'Password must contain at least one number';
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _rateController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Hourly Rate (PHP)',
                            prefixIcon: Icon(Icons.payments_outlined),
                            border: UnderlineInputBorder(),
                          ),
                          validator: (val) => val == null || double.tryParse(val) == null ? 'Enter hourly rate' : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _bioController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Short Bio',
                            prefixIcon: Icon(Icons.description_outlined),
                            border: UnderlineInputBorder(),
                          ),
                          validator: (val) => val == null || val.isEmpty ? 'Enter your bio' : null,
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Services You Offer',
                          style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _categories.map((cat) {
                            final isSelected = _selectedCategories.contains(cat);
                            return FilterChip(
                              label: Text(cat),
                              selected: isSelected,
                              onSelected: (selected) {
                                setState(() {
                                  if (selected) {
                                    _selectedCategories.add(cat);
                                  } else {
                                    _selectedCategories.remove(cat);
                                  }
                                });
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Verification Document',
                          style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedIdType,
                          decoration: const InputDecoration(
                            labelText: 'Select ID Type',
                            border: UnderlineInputBorder(),
                          ),
                          items: _idTypes.map((idType) {
                            return DropdownMenuItem(
                              value: idType,
                              child: Text(idType),
                            );
                          }).toList(),
                          onChanged: (val) {
                            setState(() {
                              _selectedIdType = val;
                              _idUploaded = false; // Reset upload state if type changes
                            });
                          },
                          validator: (val) => val == null ? 'Please select an ID type' : null,
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          onPressed: _selectedIdType == null ? null : () {
                            setState(() {
                              _idUploaded = true;
                            });
                          },
                          icon: Icon(_idUploaded ? Icons.check_circle : Icons.upload_file, 
                              color: _idUploaded ? AppColors.success : (_selectedIdType == null ? Colors.grey : AppColors.secondary)),
                          label: Text(_idUploaded ? '$_selectedIdType Uploaded' : 'Upload ID Document (Max 5MB)'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            side: BorderSide(color: _idUploaded ? AppColors.success : (_selectedIdType == null ? Colors.grey : AppColors.glassBorder)),
                          ),
                        ),
                        const SizedBox(height: 28),
                        ElevatedButton(
                          onPressed: _isLoading ? null : () async {
                            if (_selectedCategories.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Please select at least one service category.')),
                              );
                              return;
                            }
                            if (!_idUploaded || _selectedIdType == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Please select and upload a valid ID.')),
                              );
                              return;
                            }
                            if (_formKey.currentState?.validate() ?? false) {
                              setState(() => _isLoading = true);
                              try {
                                final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
                                  email: _emailController.text.trim(),
                                  password: _passwordController.text,
                                );
                                
                                if (credential.user != null) {
                                  final uid = credential.user!.uid;
                                  // Create user document
                                  await FirebaseFirestore.instance.collection('users').doc(uid).set({
                                    'uid': uid,
                                    'email': _emailController.text.trim(),
                                    'displayName': _nameController.text.trim(),
                                    'role': 'helper',
                                    'createdAt': FieldValue.serverTimestamp(),
                                  });
                                  
                                  // Create helper document
                                  await FirebaseFirestore.instance.collection('helpers').doc(uid).set({
                                    'displayName': _nameController.text.trim(),
                                    'photoURL': null,
                                    'bio': _bioController.text.trim(),
                                    'categories': _selectedCategories,
                                    'hourlyRate': double.tryParse(_rateController.text) ?? 0.0,
                                    'isVerified': false,
                                    'isAvailable': false,
                                    'rating': 0.0,
                                    'completedJobs': 0,
                                    'idDocumentType': _selectedIdType,
                                    'idDocumentURL': 'placeholder_url',
                                    'status': 'pending',
                                  });

                                  if (!context.mounted) return;
                                  context.go('/helper/dashboard');
                                }
                              } on FirebaseAuthException catch (e) {
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(e.message ?? 'Registration failed')),
                                );
                              } finally {
                                if (mounted) setState(() => _isLoading = false);
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.secondary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _isLoading 
                              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : const Text('Register & Wait for Approval', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
