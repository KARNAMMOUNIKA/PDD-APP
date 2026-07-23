import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/widgets/glass_card.dart';

class QrCodeScreen extends StatefulWidget {
  const QrCodeScreen({super.key});

  @override
  State<QrCodeScreen> createState() => _QrCodeScreenState();
}

class _QrCodeScreenState extends State<QrCodeScreen> {
  bool _copied = false;

  void _copyEmergencyLink(String qrToken) {
    // Generate the emergency link
    final emergencyLink = 'medsecure/emergency/$qrToken';
    Clipboard.setData(ClipboardData(text: emergencyLink));
    setState(() => _copied = true);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Emergency responder link copied to clipboard!'),
        duration: Duration(seconds: 2),
      ),
    );

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() => _copied = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthProviderScope.of(context);
    final user = auth.user;
    final qrToken = user?.qrToken ?? '';

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        backgroundColor: AppColors.bgPrimary,
        title: const Text('Emergency QR Identity'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Your Emergency QR Identity',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Responders scan this QR code to access your critical health factors during an emergency.',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),

            // Emergency QR Card
            Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 340),
                child: GlassCard(
                  borderColor: AppColors.colorPrimary.withOpacity(0.3),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Card Header
                        Row(
                          children: [
                            const Icon(
                              Icons.shield,
                              color: AppColors.colorDanger,
                              size: 28,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'MEDSECURE EMERGENCY ID',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  Text(
                                    'Scan in case of Medical Emergency',
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        
                        // QR Code image
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: QrImageView(
                            data: 'medsecure/emergency/$qrToken',
                            version: QrVersions.auto,
                            size: 180.0,
                            gapless: false,
                            foregroundColor: const Color(0xFF0A0F1D),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // User Name & Status
                        Text(
                          user?.name ?? 'Loading...',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),

                        // System Active Badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.colorSuccess.withOpacity(0.1),
                            border: Border.all(
                              color: AppColors.colorSuccess.withOpacity(0.3),
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircleAvatar(
                                radius: 3,
                                backgroundColor: AppColors.colorSuccess,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'SYSTEM ACTIVE',
                                style: TextStyle(
                                  color: AppColors.colorSuccess,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        // Footer
                        const Divider(color: AppColors.glassBorder),
                        const SizedBox(height: 4),
                        const Text(
                          'Powered by MedSecure Healthcare Networks',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 9,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Emergency Instructions Section
            const Text(
              'Emergency Instructions',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _buildInstructionItem(
              icon: Icons.phonelink_lock,
              title: 'Lock Screen Wallpaper',
              description: 'Take a screenshot of this QR card and set it as your mobile lock screen wallpaper for instant paramedic access.',
            ),
            _buildInstructionItem(
              icon: Icons.print_outlined,
              title: 'Print Wallet Card',
              description: 'Print this QR code and keep a copy in your physical wallet so responders can access it if your phone battery dies.',
            ),
            _buildInstructionItem(
              icon: Icons.watch,
              title: 'Wearable Tags',
              description: 'You can engrave this QR code on medical alert bracelets or custom tags.',
            ),
            _buildInstructionItem(
              icon: Icons.security_outlined,
              title: 'Secure Decryption',
              description: 'Responders can scan this using any standard QR code scanner or phone camera, which will log security audit details.',
            ),
            const SizedBox(height: 24),

            // Actions Block
            ElevatedButton.icon(
              onPressed: () => _copyEmergencyLink(qrToken),
              icon: Icon(_copied ? Icons.check : Icons.copy),
              label: Text(_copied ? 'Copied Responders Link' : 'Copy Responders Link'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    backgroundColor: AppColors.bgSecondary,
                    title: const Text('Save Card Instructions'),
                    content: const Text(
                      'To save your Emergency QR Card:\n\n'
                      '1. Take a screenshot of the QR card above on your device.\n'
                      '2. Crop the image to just the card border.\n'
                      '3. Save it to your photos or set it as lock screen wallpaper.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Got it'),
                      ),
                    ],
                  ),
                );
              },
              icon: const Icon(Icons.download),
              label: const Text('How to Save Card'),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildInstructionItem({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: AppColors.colorPrimary,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
