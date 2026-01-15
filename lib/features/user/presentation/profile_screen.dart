import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Local tracking for BVN edits
import 'package:measure_me/core/theme/app_theme.dart';
import 'package:measure_me/features/auth/data/auth_repository.dart'; // storageProvider
import 'package:measure_me/features/auth/presentation/widgets/auth_widgets.dart';
import 'package:measure_me/features/user/data/user_repository.dart';

final currentUserProvider = FutureProvider((ref) => ref.read(userRepositoryProvider).getCurrentUser());

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final ImagePicker _picker = ImagePicker();
  
  // Controllers
  final _phoneCtrl = TextEditingController();
  final _bvnCtrl = TextEditingController();
  final _countryCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  
  bool _isEditing = false;
  bool _canEditBvn = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _checkBvnEditCount();
  }

  Future<void> _checkBvnEditCount() async {
    final prefs = await SharedPreferences.getInstance();
    int count = prefs.getInt('bvn_edit_count') ?? 0;
    setState(() => _canEditBvn = count < 2);
  }

  Future<void> _uploadImage() async {
    // Pick the image
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    
    if (image != null) {
      setState(() => _isLoading = true);
      try {
        // PASS THE XFILE DIRECTLY - DO NOT USE File(image.path)
        await ref.read(userRepositoryProvider).updateProfileImage(image);
        
        ref.refresh(currentUserProvider); // Refresh UI to show new image
        if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Image Uploaded Successfully')));
      } catch (e) {
         if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Upload Failed: $e')));
      } finally {
        if(mounted) setState(() => _isLoading = false);
      }
    }
  }

  void _saveProfile() async {
    setState(() => _isLoading = true);
    try {
      // Increment BVN count if changed
      if (_bvnCtrl.text.isNotEmpty && _canEditBvn) {
         final prefs = await SharedPreferences.getInstance();
         int count = prefs.getInt('bvn_edit_count') ?? 0;
         // Simple check: if text changed, increment. Ideally check against old value.
         await prefs.setInt('bvn_edit_count', count + 1);
         _checkBvnEditCount();
      }

      await ref.read(userRepositoryProvider).updateProfile(
        phoneNumber: _phoneCtrl.text,
        bvn: _bvnCtrl.text,
        country: _countryCtrl.text,
        city: _cityCtrl.text,
      );
      
      setState(() => _isEditing = false);
      ref.refresh(currentUserProvider);
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile Updated')));
    } catch (e) {
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if(mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.edit, color: AppTheme.secondaryGreen),
              onPressed: () => setState(() => _isEditing = true),
            )
          else
            IconButton(
              icon: const Icon(Icons.check, color: AppTheme.secondaryGreen),
              onPressed: _saveProfile,
            )
        ],
      ),
      body: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e')),
        data: (user) {
          // Initialize controllers once
          if (!_isEditing && _phoneCtrl.text.isEmpty) {
            _phoneCtrl.text = user.phoneNumber ?? '';
            _bvnCtrl.text = user.bvn ?? '';
            _countryCtrl.text = user.country ?? '';
            _cityCtrl.text = user.city ?? '';
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // Image Upload
                Center(
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 60,
                        backgroundColor: AppTheme.secondaryGreen,
                        backgroundImage: user.profileImageUrl != null
                            ? NetworkImage(user.profileImageUrl!)
                            : null,
                        child: user.profileImageUrl == null
                            ? Text(user.firstName[0], style: const TextStyle(fontSize: 40, color: Colors.black))
                            : null,
                      ),
                      Positioned(
                        bottom: 0, right: 0,
                        child: InkWell(
                          onTap: _uploadImage,
                          child: const CircleAvatar(
                            radius: 18,
                            backgroundColor: Colors.white,
                            child: Icon(Icons.camera_alt, color: Colors.black, size: 20),
                          ),
                        ),
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Text('${user.firstName} ${user.lastName}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                
                const SizedBox(height: 30),

                // Read Only Email
                _ProfileField(label: 'Email', value: user.email, isEditable: false),
                
                // Editable Fields
                _EditableField(label: 'Phone Number', controller: _phoneCtrl, isEnabled: _isEditing),
                
                _EditableField(
                  label: 'BVN', 
                  controller: _bvnCtrl, 
                  isEnabled: _isEditing && _canEditBvn,
                  hint: !_canEditBvn ? 'Max edits reached' : null,
                ),
                
                Row(
                  children: [
                    Expanded(child: _EditableField(label: 'Country', controller: _countryCtrl, isEnabled: _isEditing)),
                    const SizedBox(width: 16),
                    Expanded(child: _EditableField(label: 'City', controller: _cityCtrl, isEnabled: _isEditing)),
                  ],
                ),

                if (_isEditing && _isLoading)
                  const Padding(padding: EdgeInsets.only(top: 20), child: CircularProgressIndicator()),
                  
                const SizedBox(height: 50),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ProfileField extends StatelessWidget {
  final String label;
  final String value;
  final bool isEditable;

  const _ProfileField({required this.label, required this.value, required this.isEditable});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: Theme.of(context).inputDecorationTheme.fillColor?.withOpacity(0.5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.withOpacity(0.2)),
            ),
            child: Text(value, style: TextStyle(color: Colors.grey[400])),
          ),
        ],
      ),
    );
  }
}

class _EditableField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool isEnabled;
  final String? hint;

  const _EditableField({required this.label, required this.controller, required this.isEnabled, this.hint});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            enabled: isEnabled,
            decoration: InputDecoration(
              hintText: hint,
              disabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.withOpacity(0.1)),
              ),
              fillColor: isEnabled 
                  ? Theme.of(context).inputDecorationTheme.fillColor 
                  : Theme.of(context).scaffoldBackgroundColor,
            ),
          ),
        ],
      ),
    );
  }
}