import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sleep_pilot/core/accessibility/voice_assistance_button.dart';

import '../../auth/presentation/auth_validators.dart';
import '../data/profile_storage.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _storage = ProfileStorage();
  final _imagePicker = ImagePicker();

  late Future<UserProfile> _profileFuture;
  UserProfile? _profile;
  bool _isEditing = false;
  bool _isSaving = false;
  bool _isChangingPhoto = false;

  @override
  void initState() {
    super.initState();
    _profileFuture = _loadProfile();
  }

  Future<UserProfile> _loadProfile() async {
    final profile = await _storage.load();
    if (mounted) {
      _profile = profile;
      _setFieldValues(profile);
    }
    return profile;
  }

  void _setFieldValues(UserProfile profile) {
    _nameController.text = profile.name;
    _ageController.text = profile.age;
    _emailController.text = profile.email;
    _phoneController.text = profile.phoneNumber;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _showError(String message) {
    _showMessage(message);
  }

  Future<void> _saveProfile(UserProfile currentProfile) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final updatedProfile = currentProfile.copyWith(
      name: _nameController.text.trim(),
      age: _ageController.text.trim(),
      email: _emailController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
    );
    setState(() => _isSaving = true);

    try {
      await _storage.save(updatedProfile);
      if (!mounted) return;
      setState(() {
        _profile = updatedProfile;
        _isEditing = false;
      });
      _showMessage('Profile saved on this device.');
    } on PlatformException catch (error) {
      if (mounted) {
        _showError(
          'Could not save your profile: ${error.message ?? error.code}',
        );
      }
    } on StateError catch (error) {
      if (mounted) _showError(error.message.toString());
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _changePhoto(UserProfile currentProfile) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Take a photo'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;

    setState(() => _isChangingPhoto = true);
    try {
      final selectedImage = await _imagePicker.pickImage(
        source: source,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );
      if (selectedImage == null) return;

      final bytes = await selectedImage.readAsBytes();
      if (bytes.isEmpty) {
        throw StateError('The selected photo is empty.');
      }

      final updatedProfile = currentProfile.copyWith(
        photoBase64: base64Encode(bytes),
      );
      await _storage.save(updatedProfile);
      if (!mounted) return;
      setState(() => _profile = updatedProfile);
      _showMessage('Profile photo saved on this device.');
    } on PlatformException catch (error) {
      if (mounted) {
        _showError(
          'Could not update your photo: ${error.message ?? error.code}',
        );
      }
    } on StateError catch (error) {
      if (mounted) _showError(error.message.toString());
    } finally {
      if (mounted) setState(() => _isChangingPhoto = false);
    }
  }

  void _startEditing(UserProfile profile) {
    _setFieldValues(profile);
    setState(() => _isEditing = true);
  }

  void _cancelEditing(UserProfile profile) {
    _setFieldValues(profile);
    setState(() => _isEditing = false);
  }

  InputDecoration _fieldDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      border: const OutlineInputBorder(),
    );
  }

  Widget _buildAvatar(UserProfile profile) {
    final colors = Theme.of(context).colorScheme;
    final photo = profile.photoBase64;

    return CircleAvatar(
      radius: 62,
      backgroundColor: colors.primaryContainer,
      child: photo == null
          ? Icon(Icons.person_rounded, size: 64, color: colors.primary)
          : ClipOval(
              child: Image.memory(
                base64Decode(photo),
                width: 124,
                height: 124,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    Icon(Icons.person_rounded, size: 64, color: colors.primary),
              ),
            ),
    );
  }

  Widget _buildDetails(UserProfile profile) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      child: Column(
        children: [
          _ProfileDetailRow(
            icon: Icons.person_outline_rounded,
            label: 'Name',
            value: profile.name,
          ),
          Divider(height: 1, indent: 72, color: colors.outlineVariant),
          _ProfileDetailRow(
            icon: Icons.cake_outlined,
            label: 'Age',
            value: profile.age.isEmpty ? '' : '${profile.age} years',
          ),
          Divider(height: 1, indent: 72, color: colors.outlineVariant),
          _ProfileDetailRow(
            icon: Icons.email_outlined,
            label: 'Email',
            value: profile.email,
          ),
          Divider(height: 1, indent: 72, color: colors.outlineVariant),
          _ProfileDetailRow(
            icon: Icons.phone_outlined,
            label: 'Phone',
            value: profile.phoneNumber,
          ),
        ],
      ),
    );
  }

  Widget _buildEditForm(UserProfile profile) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            key: const Key('profile-name'),
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: _fieldDecoration(
              'Full name',
              Icons.person_outline_rounded,
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Enter your name.';
              }
              return null;
            },
          ),
          const SizedBox(height: 18),
          TextFormField(
            key: const Key('profile-age'),
            controller: _ageController,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            decoration: _fieldDecoration('Age', Icons.cake_outlined),
            validator: validateAge,
          ),
          const SizedBox(height: 18),
          TextFormField(
            key: const Key('profile-email'),
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            decoration: _fieldDecoration('Email address', Icons.email_outlined),
            validator: validateEmail,
          ),
          const SizedBox(height: 18),
          TextFormField(
            key: const Key('profile-phone'),
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
            decoration: _fieldDecoration('Phone number', Icons.phone_outlined),
            validator: validatePhoneNumber,
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            key: const Key('profile-save'),
            onPressed: _isSaving || _isChangingPhoto
                ? null
                : () => _saveProfile(profile),
            icon: _isSaving
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save_outlined),
            label: Text(_isSaving ? 'Saving' : 'Save changes'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _isSaving ? null : () => _cancelEditing(profile),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Widget _buildProfile(UserProfile profile) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 36),
      children: [
        Text('Your profile', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(
          'View and update your personal details.',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 24),
        Center(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Semantics(
                image: profile.photoBase64 != null,
                label: profile.photoBase64 == null
                    ? 'No profile photo'
                    : 'Profile photo',
                child: _buildAvatar(profile),
              ),
              Positioned(
                right: -2,
                bottom: -2,
                child: CircleAvatar(
                  radius: 23,
                  backgroundColor: colors.primary,
                  child: IconButton(
                    tooltip: 'Change profile photo',
                    onPressed: _isChangingPhoto
                        ? null
                        : () => _changePhoto(profile),
                    color: Colors.white,
                    icon: _isChangingPhoto
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.camera_alt_outlined),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        if (_isEditing) ...[
          _buildEditForm(profile),
        ] else ...[
          _buildDetails(profile),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            key: const Key('profile-edit'),
            onPressed: () => _startEditing(profile),
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Edit personal details'),
          ),
        ],
        const SizedBox(height: 20),
        Text(
          'Profile details and photo are stored only on this device.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildLoadError() {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Your saved profile could not be loaded.',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                setState(() => _profileFuture = _loadProfile());
              },
              child: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          const VoiceAssistanceButton(
            text:
                'Profile. View or edit your personal details and profile photo.',
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<UserProfile>(
          future: _profileFuture,
          builder: (context, snapshot) {
            if (snapshot.hasError) return _buildLoadError();
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            return _buildProfile(_profile ?? snapshot.data!);
          },
        ),
      ),
    );
  }
}

class _ProfileDetailRow extends StatelessWidget {
  const _ProfileDetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          Icon(icon, size: 28, color: colors.primary),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value.isEmpty ? 'Not provided' : value,
                  style: theme.textTheme.titleMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
