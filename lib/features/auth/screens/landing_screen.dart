import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/glass_card.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 40),
              // Logo & Badge
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: AppColors.colorPrimaryGlow,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppColors.colorPrimary.withOpacity(0.3)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.shield_outlined, color: AppColors.colorPrimary, size: 14),
                      SizedBox(width: 6),
                      Text(
                        'Digital Emergency Medical Identity',
                        style: TextStyle(
                          color: AppColors.colorPrimary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),
              // Hero heading with gradient
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Colors.white, AppColors.colorPrimary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ).createShader(bounds),
                child: const Text(
                  'Secure QR Codes That Save Lives',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'MedSecure creates a secure emergency identity. First responders scan your QR to view critical allergies, blood group, and emergency contacts instantly.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 36),
              // Mock Emergency Card Preview
              GlassCard(
                borderColor: AppColors.colorPrimary.withOpacity(0.3),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.shield, color: AppColors.colorDanger, size: 20),
                        const SizedBox(width: 8),
                        const Text(
                          'EMERGENCY ID',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: AppColors.colorSuccess,
                            shape: BoxShape.circle,
                            boxShadow: [BoxShadow(color: AppColors.colorSuccess, blurRadius: 4)],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.qr_code_2,
                        size: 100,
                        color: AppColors.bgPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Johnathan Doe',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.colorHigh.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AppColors.colorHigh.withOpacity(0.4)),
                      ),
                      child: const Text(
                        'Risk: HIGH',
                        style: TextStyle(color: AppColors.colorHigh, fontSize: 11, fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Divider(color: AppColors.glassBorder),
                    const SizedBox(height: 8),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Text('Blood: A+', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                        Text('Allergies: Penicillin', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 36),
              // How it works steps
              const Text(
                'How MedSecure Works',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 20),
              _StepCard(
                number: '1',
                icon: Icons.person_outline,
                iconColor: AppColors.colorPrimary,
                title: 'Setup Profile',
                description: 'Register and enter blood group, medications, allergies, and emergency contacts.',
              ),
              const SizedBox(height: 12),
              _StepCard(
                number: '2',
                icon: Icons.qr_code_2,
                iconColor: AppColors.colorSuccess,
                title: 'Generate QR Code',
                description: 'Receive a unique encrypted QR code. Save it on your phone or print it.',
              ),
              const SizedBox(height: 12),
              _StepCard(
                number: '3',
                icon: Icons.favorite_outline,
                iconColor: AppColors.colorDanger,
                title: 'Instant Scan Access',
                description: 'Responders scan it. Critical medical alerts and contacts load instantly.',
              ),
              const SizedBox(height: 40),
              // CTA Buttons
              ElevatedButton(
                onPressed: () => context.push('/register'),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Create Free Account'),
                    SizedBox(width: 8),
                    Icon(Icons.arrow_forward, size: 18),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => context.push('/login'),
                child: const Text('Sign In'),
              ),
              const SizedBox(height: 32),
              // Timeline section
              const Text(
                'Every Second Counts',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 16),
              _TimelineItem(seconds: '0s', title: 'Dispatch', desc: 'First responders arrive at the emergency scene.'),
              _TimelineItem(seconds: '5s', title: 'Scan QR', desc: 'Paramedic scans the patient\'s bracelet using a phone.'),
              _TimelineItem(seconds: '8s', title: 'Action', desc: 'Critical allergies allow paramedics to administer safe treatments.'),
              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  final String number;
  final IconData icon;
  final Color iconColor;
  final String title;
  final String description;

  const _StepCard({
    required this.number,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
                const SizedBox(height: 4),
                Text(description, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.4)),
              ],
            ),
          ),
          Text(
            number,
            style: TextStyle(
              color: Colors.white.withOpacity(0.06),
              fontSize: 36,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  final String seconds;
  final String title;
  final String desc;

  const _TimelineItem({required this.seconds, required this.title, required this.desc});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.colorPrimary.withOpacity(0.1),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.colorPrimary.withOpacity(0.4)),
                ),
                child: Center(
                  child: Text(seconds, style: const TextStyle(color: AppColors.colorPrimary, fontSize: 11, fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
                const SizedBox(height: 4),
                Text(desc, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
