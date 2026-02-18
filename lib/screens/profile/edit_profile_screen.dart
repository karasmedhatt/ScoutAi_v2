import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/auth/presentation/cubit/auth_state.dart';
import '../../features/auth/domain/entities/user.dart';
import '../../services/storage_service.dart';
import '../../theme/app_colors.dart';

class EditProfileScreen extends StatefulWidget {
  final User user;

  const EditProfileScreen({super.key, required this.user});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _storageService = StorageService();
  final _imagePicker = ImagePicker();

  // Controllers
  late TextEditingController _nameController;
  late TextEditingController _bioController;
  late TextEditingController _phoneController;
  late TextEditingController _positionController;
  late TextEditingController _clubController;
  late TextEditingController _heightController;
  late TextEditingController _weightController;
  late TextEditingController _jerseyController;
  late TextEditingController _countryController;

  File? _profileImage;
  File? _coverImage;
  bool _isUploading = false;
  bool _isPickingImage = false; // Prevent multiple picker calls

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _bioController = TextEditingController(text: widget.user.bio);
    _phoneController = TextEditingController(text: widget.user.phone);
    _positionController = TextEditingController(text: widget.user.position);
    _clubController = TextEditingController(text: widget.user.club);
    _heightController = TextEditingController(
      text: widget.user.height?.toString() ?? '',
    );
    _weightController = TextEditingController(
      text: widget.user.weight?.toString() ?? '',
    );
    _jerseyController = TextEditingController(
      text: widget.user.jerseyNumber?.toString() ?? '',
    );
    _countryController = TextEditingController(text: widget.user.country);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    _phoneController.dispose();
    _positionController.dispose();
    _clubController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _jerseyController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  Future<void> _pickProfileImage() async {
    if (_isPickingImage) return; // Prevent multiple calls

    setState(() => _isPickingImage = true);

    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _profileImage = File(image.path);
        });
      }
    } finally {
      setState(() => _isPickingImage = false);
    }
  }

  Future<void> _pickCoverImage() async {
    if (_isPickingImage) return; // Prevent multiple calls

    setState(() => _isPickingImage = true);

    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 512,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _coverImage = File(image.path);
        });
      }
    } finally {
      setState(() => _isPickingImage = false);
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isUploading = true);

    try {
      final authCubit = context.read<AuthCubit>();

      // Upload images if selected
      String? profileImageUrl;
      String? coverImageUrl;

      if (_profileImage != null) {
        profileImageUrl = await _storageService.uploadProfileImage(
          widget.user.id,
          _profileImage!,
        );

        if (profileImageUrl != null) {
          await authCubit.updateProfileImage(profileImageUrl);
        }
      }

      if (_coverImage != null) {
        coverImageUrl = await _storageService.uploadCoverImage(
          widget.user.id,
          _coverImage!,
        );

        if (coverImageUrl != null) {
          await authCubit.updateCoverImage(coverImageUrl);
        }
      }

      // Prepare update data
      final updateData = <String, dynamic>{
        'name': _nameController.text.trim(),
        'bio': _bioController.text.trim().isEmpty
            ? null
            : _bioController.text.trim(),
        'phone': _phoneController.text.trim().isEmpty
            ? null
            : _phoneController.text.trim(),
      };

      // Player-specific fields
      if (widget.user.role == UserRole.player) {
        updateData['position'] = _positionController.text.trim().isEmpty
            ? null
            : _positionController.text.trim();
        updateData['club'] = _clubController.text.trim().isEmpty
            ? null
            : _clubController.text.trim();
        updateData['height'] = _heightController.text.trim().isEmpty
            ? null
            : double.tryParse(_heightController.text.trim());
        updateData['weight'] = _weightController.text.trim().isEmpty
            ? null
            : double.tryParse(_weightController.text.trim());
        updateData['jersey_number'] = _jerseyController.text.trim().isEmpty
            ? null
            : int.tryParse(_jerseyController.text.trim());
        updateData['country'] = _countryController.text.trim().isEmpty
            ? null
            : _countryController.text.trim();
      }

      // Update user data
      final success = await authCubit.updateUserData(updateData);

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully! ✅'),
            backgroundColor: Colors.green,
          ),
        );
        context.pop();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to update profile'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        actions: [
          TextButton(
            onPressed: _isUploading ? null : _saveProfile,
            child: _isUploading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.scoutAILime,
                    ),
                  )
                : const Text(
                    'Save',
                    style: TextStyle(
                      color: AppColors.scoutAILime,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ],
      ),
      body: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Cover Image
                  GestureDetector(
                    onTap: _pickCoverImage,
                    child: Container(
                      height: 150,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceDark,
                        borderRadius: BorderRadius.circular(12),
                        image: _coverImage != null
                            ? DecorationImage(
                                image: FileImage(_coverImage!),
                                fit: BoxFit.cover,
                              )
                            : widget.user.coverImage != null
                                ? DecorationImage(
                                    image:
                                        NetworkImage(widget.user.coverImage!),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                      ),
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.camera_alt, color: Colors.white),
                              SizedBox(width: 8),
                              Text(
                                'Change Cover',
                                style: TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Profile Image
                  Center(
                    child: GestureDetector(
                      onTap: _pickProfileImage,
                      child: Stack(
                        children: [
                          CircleAvatar(
                            radius: 60,
                            backgroundColor: AppColors.surfaceDark,
                            backgroundImage: _profileImage != null
                                ? FileImage(_profileImage!)
                                : widget.user.profileImage != null
                                    ? NetworkImage(widget.user.profileImage!)
                                        as ImageProvider
                                    : null,
                            child: _profileImage == null &&
                                    widget.user.profileImage == null
                                ? Text(
                                    widget.user.name[0].toUpperCase(),
                                    style: const TextStyle(fontSize: 32),
                                  )
                                : null,
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(
                                color: AppColors.scoutAILime,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.camera_alt,
                                size: 20,
                                color: AppColors.pureBlack,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Name
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Full Name *',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your name';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // Bio
                  TextFormField(
                    controller: _bioController,
                    decoration: const InputDecoration(
                      labelText: 'Bio',
                      prefixIcon: Icon(Icons.info_outline),
                      hintText: 'Tell us about yourself...',
                    ),
                    maxLines: 3,
                    maxLength: 200,
                  ),

                  const SizedBox(height: 16),

                  // Phone
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Phone',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                  ),

                  // Player-specific fields
                  if (widget.user.role == UserRole.player) ...[
                    const SizedBox(height: 24),
                    Text(
                      'Player Details',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _positionController,
                      decoration: const InputDecoration(
                        labelText: 'Position',
                        prefixIcon: Icon(Icons.sports_soccer),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _clubController,
                      decoration: const InputDecoration(
                        labelText: 'Club',
                        prefixIcon: Icon(Icons.shield_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _heightController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Height (cm)',
                              prefixIcon: Icon(Icons.height),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextFormField(
                            controller: _weightController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Weight (kg)',
                              prefixIcon: Icon(Icons.fitness_center),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _jerseyController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Jersey #',
                              prefixIcon: Icon(Icons.confirmation_number),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextFormField(
                            controller: _countryController,
                            decoration: const InputDecoration(
                              labelText: 'Country',
                              prefixIcon: Icon(Icons.flag),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 32),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
