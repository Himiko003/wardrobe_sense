import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/network/api_exceptions.dart';
import '../../../../core/network/image_url_resolver.dart';
import '../../../../design/design.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../../../../shared/widgets/inputs/app_text_field.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _imagePicker = ImagePicker();
  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _displayNameController;
  String? _avatarObjectKey;
  Uint8List? _pendingAvatarBytes;
  bool _isUploadingAvatar = false;
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController();
    _lastNameController = TextEditingController();
    _displayNameController = TextEditingController();
    _loadProfile();
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _displayNameController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    try {
      final repo = ref.read(authRepositoryProvider);
      final profile = await repo.getProfile();

      if (mounted) {
        setState(() {
          _firstNameController.text = profile.firstName ?? '';
          _lastNameController.text = profile.lastName ?? '';
          _displayNameController.text = profile.displayName ?? '';
          _avatarObjectKey = profile.avatarObjectKey;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  String _resolveMimeType(XFile picked) {
    final mime = picked.mimeType?.trim().toLowerCase();
    if (mime == 'image/png' || mime == 'image/webp' || mime == 'image/jpeg') {
      return mime!;
    }
    final lower = picked.name.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }

  String _formatErrorMessage(Object error) {
    if (error is ApiException) return error.message;
    if (error is DioException) {
      final statusCode = error.response?.statusCode;
      if (statusCode != null) {
        return ApiException.fromResponseData(
          statusCode,
          error.response?.data,
        ).message;
      }
      return 'Unable to reach server. Please check your connection.';
    }
    return error.toString();
  }

  Future<void> _pickAndUploadAvatar(ImageSource source) async {
    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (picked == null || !mounted) return;

      final bytes = await picked.readAsBytes();
      final mimeType = _resolveMimeType(picked);
      final filename = picked.name.trim().isNotEmpty
          ? picked.name.trim()
          : (mimeType == 'image/png'
              ? 'avatar.png'
              : mimeType == 'image/webp'
                  ? 'avatar.webp'
                  : 'avatar.jpg');

      setState(() {
        _pendingAvatarBytes = bytes;
        _isUploadingAvatar = true;
      });

      final updated = await ref.read(authRepositoryProvider).uploadAvatar(
            bytes: bytes,
            filename: filename,
            mimeType: mimeType,
          );
      ref.invalidate(userProfileProvider);

      if (!mounted) return;
      setState(() {
        _avatarObjectKey = updated.avatarObjectKey;
        _pendingAvatarBytes = null;
        _isUploadingAvatar = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          duration: Duration(seconds: 3),
          content: Text('Profile photo updated.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _pendingAvatarBytes = null;
        _isUploadingAvatar = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 4),
          content: Text('Failed to upload photo: ${_formatErrorMessage(e)}'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  Future<void> _removeAvatar() async {
    if (_isUploadingAvatar) return;
    setState(() => _isUploadingAvatar = true);
    try {
      await ref.read(authRepositoryProvider).deleteAvatar();
      ref.invalidate(userProfileProvider);
      if (!mounted) return;
      setState(() {
        _avatarObjectKey = null;
        _pendingAvatarBytes = null;
        _isUploadingAvatar = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          duration: Duration(seconds: 3),
          content: Text('Profile photo removed.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isUploadingAvatar = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 4),
          content: Text('Failed to remove photo: ${_formatErrorMessage(e)}'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  void _showAvatarOptions() {
    if (_isUploadingAvatar) return;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.secondarySurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.md)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Profile Photo',
                  style: AppType.display(
                    22,
                    color: AppColors.primaryTypographyInk,
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Icon(
                    Icons.camera_alt_outlined,
                    color: AppColors.deepLuxuryAccent,
                  ),
                  title: const Text('Take a photo'),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    _pickAndUploadAvatar(ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.photo_library_outlined,
                    color: AppColors.deepLuxuryAccent,
                  ),
                  title: const Text('Choose from gallery'),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    _pickAndUploadAvatar(ImageSource.gallery);
                  },
                ),
                if (_avatarObjectKey != null && _avatarObjectKey!.isNotEmpty)
                  ListTile(
                    leading: const Icon(
                      Icons.delete_outline,
                      color: AppColors.danger,
                    ),
                    title: const Text(
                      'Remove photo',
                      style: TextStyle(color: AppColors.danger),
                    ),
                    onTap: () {
                      Navigator.of(ctx).pop();
                      _removeAvatar();
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAvatarFallback(String initial) {
    return ColoredBox(
      color: AppColors.sageSurfaceTint,
      child: Center(
        child: Text(
          initial,
          style: AppType.display(
            36,
            color: AppColors.deepLuxuryAccent,
          ),
        ),
      ),
    );
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final repo = ref.read(authRepositoryProvider);
      final updated = await repo.updateProfile(
        firstName: _firstNameController.text.trim().isEmpty
            ? null
            : _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim().isEmpty
            ? null
            : _lastNameController.text.trim(),
        displayName: _displayNameController.text.trim().isEmpty
            ? null
            : _displayNameController.text.trim(),
      );

      ref
          .read(authControllerProvider.notifier)
          .updateDisplayName(updated.displayName);
      ref.invalidate(userProfileProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully.')),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            duration: const Duration(seconds: 4),
            content: Text('Failed to update profile: ${_formatErrorMessage(e)}'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryCanvas,
      appBar: AppBar(
        backgroundColor: AppColors.primaryCanvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leadingWidth: 64,
        leading: EditorialBackButton(
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Edit Profile',
          style: AppType.display(
            24,
            color: AppColors.primaryTypographyInk,
          ),
        ),
        centerTitle: false,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.deepLuxuryAccent,
              ),
            )
          : SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      20,
                      16,
                      20,
                      24 + MediaQuery.viewInsetsOf(context).bottom,
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Column(
                              children: [
                                Semantics(
                                  button: true,
                                  label: 'Change profile photo',
                                  child: InkWell(
                                    onTap: _showAvatarOptions,
                                    customBorder: const CircleBorder(),
                                    child: Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        Container(
                                          width: 92,
                                          height: 92,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: AppColors.hairlineDivider,
                                              width: 1.5,
                                            ),
                                          ),
                                          child: ClipOval(
                                            child: _pendingAvatarBytes != null
                                                ? Image.memory(
                                                    _pendingAvatarBytes!,
                                                    fit: BoxFit.cover,
                                                  )
                                                : (_avatarObjectKey != null &&
                                                        _avatarObjectKey!
                                                            .isNotEmpty)
                                                    ? AppNetworkImage(
                                                        rawUrl:
                                                            _avatarObjectKey,
                                                        fit: BoxFit.cover,
                                                        placeholder:
                                                            _buildAvatarFallback(
                                                          _displayNameController
                                                                  .text
                                                                  .trim()
                                                                  .isNotEmpty
                                                              ? _displayNameController
                                                                  .text
                                                                  .trim()[0]
                                                                  .toUpperCase()
                                                              : 'W',
                                                        ),
                                                      )
                                                    : _buildAvatarFallback(
                                                        _displayNameController
                                                                .text
                                                                .trim()
                                                                .isNotEmpty
                                                            ? _displayNameController
                                                                .text
                                                                .trim()[0]
                                                                .toUpperCase()
                                                            : 'W',
                                                      ),
                                          ),
                                        ),
                                        if (_isUploadingAvatar)
                                          Positioned.fill(
                                            child: ClipOval(
                                              child: ColoredBox(
                                                color: AppColors
                                                    .primaryTypographyInk
                                                    .withValues(alpha: 0.45),
                                                child: const Center(
                                                  child: SizedBox(
                                                    width: 24,
                                                    height: 24,
                                                    child:
                                                        CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                      color: AppColors
                                                          .primaryCanvas,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        Positioned(
                                          right: 0,
                                          bottom: 0,
                                          child: Container(
                                            width: 30,
                                            height: 30,
                                            decoration: BoxDecoration(
                                              color: AppColors.deepLuxuryAccent,
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: AppColors.primaryCanvas,
                                                width: 2,
                                              ),
                                            ),
                                            child: const Icon(
                                              Icons.camera_alt_outlined,
                                              size: 15,
                                              color: AppColors.primaryCanvas,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                TextButton(
                                  onPressed: _isUploadingAvatar
                                      ? null
                                      : _showAvatarOptions,
                                  child: Text(
                                    _avatarObjectKey != null &&
                                            _avatarObjectKey!.isNotEmpty
                                        ? 'Change Photo'
                                        : 'Add Profile Photo',
                                    style: AppType.label(
                                      size: 11,
                                      weight: FontWeight.w700,
                                      tracking: 1.0,
                                      color: AppColors.deepLuxuryAccent,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          Padding(
                            padding: const EdgeInsets.only(left: 2),
                            child: Text(
                              'PERSONAL DETAILS',
                              style: AppType.label(
                                size: 10.5,
                                weight: FontWeight.w700,
                                tracking: 1.5,
                                color: AppColors.secondaryMutedText,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            decoration: BoxDecoration(
                              color: AppColors.secondarySurface,
                              borderRadius: BorderRadius.circular(AppRadius.xs),
                              border: Border.all(color: AppColors.hairlineDivider),
                            ),
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              children: [
                                AppTextField(
                                  label: 'First Name',
                                  hint: 'Your first name',
                                  controller: _firstNameController,
                                  prefixIcon: Icons.person_outline,
                                  textInputAction: TextInputAction.next,
                                ),
                                const SizedBox(height: 18),
                                AppTextField(
                                  label: 'Last Name',
                                  hint: 'Your last name',
                                  controller: _lastNameController,
                                  prefixIcon: Icons.person_outline,
                                  textInputAction: TextInputAction.next,
                                ),
                                const SizedBox(height: 18),
                                AppTextField(
                                  label: 'Display Name',
                                  hint: 'How you appear in styling',
                                  controller: _displayNameController,
                                  prefixIcon: Icons.badge_outlined,
                                  textInputAction: TextInputAction.done,
                                  onFieldSubmitted: (_) => _saveProfile(),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 28),
                          PrimaryButton(
                            label: 'Save Changes',
                            isLoading: _isSaving,
                            onPressed: _saveProfile,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
