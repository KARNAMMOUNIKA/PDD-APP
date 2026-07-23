import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/models/medical_profile_model.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/risk_meter.dart';

class RiskAnalysisScreen extends StatefulWidget {
  const RiskAnalysisScreen({super.key});

  @override
  State<RiskAnalysisScreen> createState() => _RiskAnalysisScreenState();
}

class _RiskAnalysisScreenState extends State<RiskAnalysisScreen> {
  MedicalProfileModel? _profile;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _fetchProfile());
  }

  Future<void> _fetchProfile() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final auth = AuthProviderScope.of(context);
    try {
      final res = await http.get(
        Uri.parse(ApiConstants.myProfile),
        headers: auth.authHeaders,
      );

      final data = jsonDecode(res.body);
      if (data['success'] == true && data['profile'] != null) {
        _profile = MedicalProfileModel.fromJson(data['profile']);
      } else {
        _error = data['message'] ?? 'Failed to retrieve clinical metrics.';
      }
    } catch (e) {
      _error = 'Error fetching clinical metrics. Check your connection.';
    }

    if (mounted) {
      setState(() => _loading = false);
    }
  }

  List<String> _getClinicalAdvice(String score) {
    switch (score) {
      case 'Critical':
        return [
          'Immediate clinical review: Share this dashboard with your primary physician as soon as possible.',
          'Physical alert wear: We strongly recommend wearing a physical metal alert band printed with your MedSecure QR code.',
          'Solitary constraints: Avoid isolated workouts or remote traveling without a companion who understands your heart/allergic triggers.',
          'EpiPen availability: Ensure your adrenaline injector is not expired and remains carried at all times.',
        ];
      case 'High':
        return [
          'Monthly telemetry: Monitor and record blood glucose and blood pressure logs twice daily.',
          'Medication compliance: Ensure prescriptions are pre-packed in dispenser boxes to prevent double-dosages.',
          'Responder coordination: Notify family members of your emergency contacts setup to guarantee fast dispatch responses.',
        ];
      case 'Moderate':
        return [
          'Controlled activity: Aim for 150 minutes of moderate aerobic workouts (like walking/swimming) weekly.',
          'Quarterly review: Visit your local physician for routine blood assays and metric evaluations.',
          'Medication monitoring: Maintain a clean list of drug dosages; immediately log any modifications in your profile.',
        ];
      case 'Normal':
      default:
        return [
          'Active prevention: Maintain clean sleep hygiene (7-8 hours) and eat a whole-food, fiber-rich diet.',
          'Annual physical: Schedule standard annual biometric screenings (cholesterol, glucose, BP).',
          'Profile accuracy: Keep your contacts list updated in the event of accidents.',
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        backgroundColor: AppColors.bgPrimary,
        appBar: AppBar(
          backgroundColor: AppColors.bgPrimary,
          title: const Text('Risk Analysis'),
        ),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: AppColors.colorPrimary),
              SizedBox(height: 16),
              Text(
                'Analyzing Clinical Analytics...',
                style: TextStyle(
                  color: AppColors.colorPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_error != null || _profile == null) {
      return Scaffold(
        backgroundColor: AppColors.bgPrimary,
        appBar: AppBar(
          backgroundColor: AppColors.bgPrimary,
          title: const Text('Risk Analysis'),
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.shield_outlined,
                color: AppColors.colorWarning,
                size: 64,
              ),
              const SizedBox(height: 20),
              const Text(
                'No Medical Records Detected',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                _error ?? 'Please fill out your medical profile to generate your diagnostic risk assessment score.',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),
              ElevatedButton(
                onPressed: () => context.go('/profile'),
                child: const Text('Setup Profile'),
              ),
            ],
          ),
        ),
      );
    }

    final advice = _getClinicalAdvice(_profile!.riskScore);

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        backgroundColor: AppColors.bgPrimary,
        title: const Text('Risk Score Analysis'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchProfile,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _fetchProfile,
        color: AppColors.colorPrimary,
        backgroundColor: AppColors.bgSecondary,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Risk Score Analysis',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'A detailed breakdown of your calculated triage risk score based on recorded medical indicators.',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 24),

              // Gauge Card
              GlassCard(
                borderColor: AppColors.glassBorder,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24.0, horizontal: 16.0),
                  child: RiskMeter(score: _profile!.riskScore),
                ),
              ),
              const SizedBox(height: 16),

              // Warning Indicators Card
              GlassCard(
                borderColor: AppColors.glassBorder,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.error_outline,
                            color: AppColors.colorDanger,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Warning Indicators',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Key factors that determined your severity score:',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (_profile!.riskBreakdown.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.colorSuccess.withOpacity(0.05),
                            border: Border.all(
                              color: AppColors.colorSuccess.withOpacity(0.2),
                              style: BorderStyle.solid,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'No severe clinical conditions or allergy combinations detected.',
                            style: TextStyle(
                              color: AppColors.colorSuccess,
                              fontSize: 13,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        )
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _profile!.riskBreakdown.length,
                          itemBuilder: (context, index) {
                            final item = _profile!.riskBreakdown[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.colorDanger.withOpacity(0.03),
                                  border: Border.all(
                                    color: AppColors.colorDanger.withOpacity(0.15),
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(top: 6.0),
                                      child: Container(
                                        width: 6,
                                        height: 6,
                                        decoration: const BoxDecoration(
                                          color: AppColors.colorDanger,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        item,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 13,
                                          height: 1.4,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Recommendations Card
              GlassCard(
                borderColor: AppColors.colorSuccess.withOpacity(0.15),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.favorite_border,
                            color: AppColors.colorSuccess,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Health Recommendations',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Suggested medical safety actions for your ${_profile!.riskScore} profile:',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: advice.length,
                        itemBuilder: (context, index) {
                          final item = advice[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.check_box_outlined,
                                  color: AppColors.colorSuccess,
                                  size: 18,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    item,
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 13,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
