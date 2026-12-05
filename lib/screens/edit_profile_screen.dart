import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import '../state/user_state.dart';
import '../theme.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _nameController = TextEditingController();
  File? _photo;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<UserState>().user;
    if (user != null) {
      _nameController.text = user.name;
    }
  }

  Future<void> _pickPhoto() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      imageQuality: 80,
    );
    if (picked == null) return;
    setState(() => _photo = File(picked.path));
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Name cannot be empty')));
      return;
    }

    setState(() => _saving = true);
    final state = context.read<UserState>();

    try {
      String? avatarUrl = state.user?.avatarUrl;
      if (_photo != null) {
        avatarUrl = await state.uploadAvatar(_photo!);
      }

      await state.updateProfile(name, avatarUrl);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<UserState>();
    final currentAvatar = state.user?.avatarUrl;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Edit Profile', style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.navy,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            GestureDetector(
              onTap: _pickPhoto,
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: AppTheme.navy,
                    backgroundImage: _photo != null
                        ? FileImage(_photo!)
                        : (currentAvatar != null ? NetworkImage(currentAvatar) : null) as ImageProvider?,
                    child: (_photo == null && currentAvatar == null)
                        ? const Icon(Icons.person, size: 60, color: AppTheme.gold)
                        : null,
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(color: AppTheme.gold, shape: BoxShape.circle),
                    child: const Icon(Icons.camera_alt, color: AppTheme.navy, size: 20),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            Text('Display Name', style: AppTheme.labelStyle),
            const SizedBox(height: 8),
            TextField(
              controller: _nameController,
              style: GoogleFonts.inter(),
              decoration: InputDecoration(
                hintText: 'e.g., Keza Uwase',
                prefixIcon: const Icon(Icons.person_outline, color: AppTheme.gold, size: 20),
                filled: true,
                fillColor: Theme.of(context).cardColor,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),

            const SizedBox(height: 32),
            FilledButton(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.navy,
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(_saving ? 'Saving...' : 'Save Changes', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
            ),

            const SizedBox(height: 32),
            const Divider(),

            SwitchListTile(
              title: Text('Dark Mode', style: AppTheme.labelStyle),
              value: themeNotifier.value == ThemeMode.dark,
              activeColor: AppTheme.gold,
              onChanged: (_) {
                themeNotifier.value = themeNotifier.value == ThemeMode.dark
                    ? ThemeMode.light
                    : ThemeMode.dark;
              },
            ),

            const Divider(),
            const SizedBox(height: 16),

            TextButton.icon(
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Delete Account?', style: TextStyle(color: Colors.red)),
                    content: const Text('This will permanently delete your profile and all your data. This cannot be undone.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                      FilledButton(
                          style: FilledButton.styleFrom(backgroundColor: Colors.red),
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Delete Forever')
                      ),
                    ],
                  ),
                );
                if (confirm == true && mounted) {
                  try {
                    await context.read<UserState>().deleteAccount();
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                    }
                  }
                }
              },
              icon: const Icon(Icons.warning_amber, color: Colors.red),
              label: Text('Delete My Account', style: GoogleFonts.inter(color: Colors.red, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}