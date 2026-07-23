import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/widgets/glass_card.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Privacy states
  bool _shareQrActive = true;
  bool _shareDonor = true;
  bool _emailAlerts = true;

  bool _pwSuccess = false;
  String? _pwError;

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handlePasswordChange() {
    setState(() {
      _pwError = null;
      _pwSuccess = false;
    });

    if (!_formKey.currentState!.validate()) return;

    final newPw = _newPasswordController.text;
    final confirmPw = _confirmPasswordController.text;

    if (newPw != confirmPw) {
      setState(() {
        _pwError = 'New passwords do not match';
      });
      return;
    }

    if (newPw.length < 6) {
      setState(() {
        _pwError = 'New password must be at least 6 characters';
      });
      return;
    }

    // Simulate password change success
    setState(() {
      _pwSuccess = true;
      _currentPasswordController.clear();
      _newPasswordController.clear();
      _confirmPasswordController.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Password updated successfully!'),
        backgroundColor: AppColors.colorSuccess,
      ),
    );
  }

  void _confirmDeactivate(AuthProvider auth) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.bgSecondary,
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: AppColors.colorDanger),
            SizedBox(width: 8),
            Text('Are you absolutely sure?'),
          ],
        ),
        content: const Text(
          'Deactivating your medical identity will completely wipe your medical history, delete access logs, and render your emergency QR code invalid. This action is permanent and cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.white)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              auth.logout();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.colorDanger),
            child: const Text('Yes, Deactivate'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthProviderScope.of(context);
    final user = auth.user;

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        backgroundColor: AppColors.bgPrimary,
        title: const Text('Identity Settings'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Identity Settings',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Manage password parameters, emergency privacy rules, and data sharing controls.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 24),

            // Profile info card (displaying email and phone)
            GlassCard(
              borderColor: AppColors.glassBorder,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: AppColors.colorPrimary.withOpacity(0.1),
                      child: const Icon(Icons.person, color: AppColors.colorPrimary, size: 28),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.name ?? 'Loading...',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            user?.email ?? '',
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                          ),
                          Text(
                            user?.phone ?? '',
                            style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Change Password Form
            GlassCard(
              borderColor: AppColors.glassBorder,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.shield_outlined, color: AppColors.colorPrimary, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Change Password',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (_pwError != null)
                        Container(
                          padding: const EdgeInsets.all(10),
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: AppColors.colorDanger.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppColors.colorDanger.withOpacity(0.2)),
                          ),
                          child: Text(
                            _pwError!,
                            style: const TextStyle(color: AppColors.colorDanger, fontSize: 12),
                          ),
                        ),
                      if (_pwSuccess)
                        Container(
                          padding: const EdgeInsets.all(10),
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: AppColors.colorSuccess.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppColors.colorSuccess.withOpacity(0.2)),
                          ),
                          child: const Text(
                            'Password updated successfully!',
                            style: TextStyle(color: AppColors.colorSuccess, fontSize: 12),
                          ),
                        ),
                      TextFormField(
                        controller: _currentPasswordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Current Password',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter current password';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _newPasswordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'New Password',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter new password';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _confirmPasswordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Confirm New Password',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please confirm new password';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _handlePasswordChange,
                        child: const Text('Update Password'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Privacy & Sharing Rules
            GlassCard(
              borderColor: AppColors.glassBorder,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.settings_outlined, color: AppColors.colorSuccess, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Privacy & Sharing',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Determine what data is shared during an emergency scan.',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
                    ),
                    const SizedBox(height: 12),
                    
                    // Switch 1
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Emergency QR Scans Active', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                      subtitle: const Text('Allows emergency personnel to read limited medical summary from QR scan.', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                      value: _shareQrActive,
                      activeColor: AppColors.colorPrimary,
                      onChanged: (val) => setState(() => _shareQrActive = val),
                    ),
                    const Divider(color: AppColors.glassBorder),

                    // Switch 2
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Show Organ Donor Status', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                      subtitle: const Text('Exposes your donor status badge on the public responder dashboard.', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                      value: _shareDonor,
                      activeColor: AppColors.colorPrimary,
                      onChanged: (val) => setState(() => _shareDonor = val),
                    ),
                    const Divider(color: AppColors.glassBorder),

                    // Switch 3
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Audit Email Alerts', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                      subtitle: const Text('Receive an automatic notification when your medical QR code is accessed.', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                      value: _emailAlerts,
                      activeColor: AppColors.colorPrimary,
                      onChanged: (val) => setState(() => _emailAlerts = val),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Danger Zone
            GlassCard(
              borderColor: AppColors.colorDanger.withOpacity(0.25),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.delete_outline_outlined, color: AppColors.colorDanger, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Danger Zone',
                          style: TextStyle(
                            color: AppColors.colorDanger,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Deactivating your medical identity will completely wipe your medical history, delete access logs, and render your emergency QR code invalid.',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.4),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton(
                      onPressed: () => _confirmDeactivate(auth),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.colorDanger,
                        side: const BorderSide(color: AppColors.colorDanger),
                      ),
                      child: const Text('Deactivate Identity'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Sign Out Button
            ElevatedButton.icon(
              onPressed: () => auth.logout(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.bgTertiary,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.logout_outlined),
              label: const Text('Sign Out Session'),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
