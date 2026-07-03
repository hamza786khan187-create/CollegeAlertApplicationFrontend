import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../services/api_service.dart';



import "package:college_alert_application/login_screen.dart";

import "package:college_alert_application/custom_ widgets/app_theme.dart";
import "package:college_alert_application/custom_ widgets/custom_text_field.dart";
import "package:college_alert_application/auth/auth_provider.dart";

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _editing = false;
  bool _saving = false;
  late TextEditingController _nameController;
  late TextEditingController _departmentController;
  late TextEditingController _phoneController;
  late TextEditingController _studentIdController;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().currentUser;
    _nameController = TextEditingController(text: user?.name ?? '');
    _departmentController = TextEditingController(text: user?.department ?? '');
    _phoneController = TextEditingController(text: user?.phone ?? '');
    _studentIdController = TextEditingController(text: user?.studentId ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _departmentController.dispose();
    _phoneController.dispose();
    _studentIdController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final auth = context.read<AuthProvider>();
    final user = auth.currentUser;
    if (user == null) return;
    setState(() => _saving = true);
    try {
      final updated = user.copyWith(
        name: _nameController.text.trim(),
        department: _departmentController.text.trim(),
        phone: _phoneController.text.trim(),
        studentId: _studentIdController.text.trim(),
      );
      final saved = await ApiService.updateUser(updated);
      await auth.updateProfile(saved);
      if (!mounted) return;
      setState(() => _editing = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated')));
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Log out?', style: TextStyle(color: AppColors.textPrimary)),
        content: const Text('You will need to log in again to continue.', style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Log out', style: TextStyle(color: AppColors.red)),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await context.read<AuthProvider>().logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    if (user == null) return const SizedBox.shrink();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: Icon(_editing ? Icons.close : Icons.edit, color: AppColors.red),
            onPressed: () => setState(() => _editing = !_editing),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(colors: [AppColors.red, AppColors.darkRed]),
                    ),
                    child: Center(
                      child: Text(
                        user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                        style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (!_editing) ...[
                    Text(user.name, style: const TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(user.email, style: const TextStyle(color: AppColors.textSecondary)),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 28),
            if (_editing) ...[
              CustomTextField(controller: _nameController, label: 'Name', icon: Icons.person_outline),
              const SizedBox(height: 16),
              CustomTextField(controller: _studentIdController, label: 'Student ID', icon: Icons.badge_outlined),
              const SizedBox(height: 16),
              CustomTextField(controller: _departmentController, label: 'Department', icon: Icons.school_outlined),
              const SizedBox(height: 16),
              CustomTextField(controller: _phoneController, label: 'Phone', icon: Icons.phone_outlined),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
                      )
                    : const Text('Save Changes'),
              ),
            ] else ...[
              _profileTile(Icons.badge_outlined, 'Student ID', user.studentId ?? '—'),
              _profileTile(Icons.school_outlined, 'Department', user.department ?? '—'),
              _profileTile(Icons.phone_outlined, 'Phone', user.phone ?? '—'),
              const SizedBox(height: 30),
              OutlinedButton.icon(
                onPressed: _logout,
                icon: const Icon(Icons.logout),
                label: const Text('Log Out'),
                style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.red)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _profileTile(IconData icon, String label, String value) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: AppColors.red),
        title: Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        subtitle: Text(value, style: const TextStyle(color: AppColors.textPrimary, fontSize: 15)),
      ),
    );
  }
}