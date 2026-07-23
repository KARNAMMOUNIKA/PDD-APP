import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/risk_badge.dart';

class EmergencyViewScreen extends StatefulWidget {
  final String qrToken;
  const EmergencyViewScreen({super.key, required this.qrToken});

  @override
  State<EmergencyViewScreen> createState() => _EmergencyViewScreenState();
}

class _EmergencyViewScreenState extends State<EmergencyViewScreen> {
  bool _agreed = false;
  bool _loading = false;
  String? _error;
  Map<String, dynamic>? _emergencyData;

  Future<void> _fetchEmergencyData() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final auth = AuthProviderScope.of(context);
    final headers = <String, String>{};
    if (auth.isLoggedIn) {
      headers.addAll(auth.authHeaders);
    }

    try {
      final res = await http.get(
        Uri.parse(ApiConstants.emergencyProfile(widget.qrToken)),
        headers: headers,
      );

      final data = jsonDecode(res.body);
      if (res.statusCode.toString().startsWith('2') && data['success'] == true) {
        setState(() {
          _emergencyData = data['emergencyData'];
        });
      } else {
        setState(() {
          _error = data['message'] ?? 'Deactivated or suspended medical identity.';
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Network error or invalid QR token decryption state.';
      });
    }

    if (mounted) {
      setState(() => _loading = false);
    }
  }

  Future<void> _makeCall(String? phoneNumber) async {
    if (phoneNumber == null || phoneNumber.trim().isEmpty) return;
    
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber.replaceAll(RegExp(r'\s+'), ''),
    );
    try {
      if (await canLaunchUrl(launchUri)) {
        await launchUrl(launchUri);
      } else {
        throw 'Could not launch dialer';
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Cannot make call to $phoneNumber on this device.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // 1. Render Verification Agreement Check Screen
    if (!_agreed) {
      return Scaffold(
        backgroundColor: const Color(0xFF070A13),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 480),
              child: GlassCard(
                borderColor: AppColors.colorDanger.withOpacity(0.3),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(
                        child: Column(
                          children: [
                            Icon(
                              Icons.report_problem,
                              color: AppColors.colorDanger,
                              size: 56,
                            ),
                            SizedBox(height: 12),
                            Text(
                              'Critical Medical Portal',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              'Authorized Access Required',
                              style: TextStyle(
                                color: AppColors.colorDanger,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'You are attempting to access a secured patient medical history under the MedSecure Emergency Dispatch protocol.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          height: 1.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),

                      // Telemetry Alert Box
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.25),
                          border: Border.all(color: Colors.white.withOpacity(0.05)),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '🔒 Security Telemetry Active:',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            _buildTelemetryBullet('Your device IP Address and headers will be recorded.'),
                            _buildTelemetryBullet("A real-time notification will be pushed to the patient's safety settings."),
                            _buildTelemetryBullet('All scans are legally audited to prevent unauthorized profile snooping.'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      ElevatedButton(
                        onPressed: () {
                          setState(() => _agreed = true);
                          _fetchEmergencyData();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.colorDanger,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text(
                          'AGREE & DECRYPT PROFILE',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Center(
                        child: Text(
                          'MedSecure Incident Response & HIPAA Audit Policy',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 10,
                          ),
                          textAlign: TextAlign.center,
                        ),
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

    // 2. Loading State
    if (_loading) {
      return const Scaffold(
        backgroundColor: Color(0xFF070A13),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: AppColors.colorDanger),
              SizedBox(height: 16),
              Text(
                'DECRYPTING EMERGENCY DATA...',
                style: TextStyle(
                  color: AppColors.colorDanger,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // 3. Error / Invalid Code State
    if (_error != null || _emergencyData == null) {
      return Scaffold(
        backgroundColor: const Color(0xFF070A13),
        appBar: AppBar(
          backgroundColor: const Color(0xFF070A13),
          elevation: 0,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.lock_outline,
                  color: AppColors.colorDanger,
                  size: 64,
                ),
                const SizedBox(height: 20),
                const Text(
                  'Access Denied',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _error ?? 'Deactivated or suspended medical identity.',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    // 4. Main Medical Data View
    final data = _emergencyData!;
    final allergies = data['allergies'] as List? ?? [];
    final chronicDiseases = data['chronicDiseases'] as List? ?? [];
    final medications = data['currentMedications'] as List? ?? [];
    final contacts = data['emergencyContacts'] as List? ?? [];
    final doctor = data['doctorInfo'] as Map? ?? {};

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Red Urgent Header Fold
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.colorDanger,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.colorDanger.withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.warning, color: Colors.white, size: 24),
                        SizedBox(width: 8),
                        Text(
                          'EMERGENCY MEDICAL ID',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        DateFormat.jm().format(DateTime.now()),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Patient Name & Blood Group
              GlassCard(
                borderColor: AppColors.colorDanger.withOpacity(0.4),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      Text(
                        data['name'] ?? 'Unknown Patient',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          RiskBadge(riskLevel: data['riskScore'] ?? 'Normal'),
                          if (data['organDonorStatus'] == 'Yes') ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.colorPrimary.withOpacity(0.1),
                                border: Border.all(color: AppColors.colorPrimary.withOpacity(0.3)),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'ORGAN DONOR',
                                style: TextStyle(
                                  color: AppColors.colorPrimary,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Large Blood Circle
                      const Text(
                        'BLOOD GROUP',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: AppColors.colorDanger.withOpacity(0.08),
                          border: Border.all(color: AppColors.colorDanger, width: 3),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            data['bloodGroup'] ?? 'N/A',
                            style: const TextStyle(
                              color: AppColors.colorDanger,
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Clinical Data Block
              GlassCard(
                borderColor: AppColors.glassBorder,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Allergies
                      _buildHeaderRow(Icons.error_outline, AppColors.colorDanger, 'Allergies'),
                      const SizedBox(height: 8),
                      if (allergies.isEmpty)
                        const Text('No allergies reported.', style: TextStyle(color: AppColors.textSecondary, fontSize: 13))
                      else
                        ...allergies.map((a) => _buildBulletItem(
                              label: a['allergen'] ?? '',
                              badgeText: a['severity'] ?? 'mild',
                              badgeColor: _getSeverityColor(a['severity']),
                            )),

                      const SizedBox(height: 16),
                      const Divider(color: AppColors.glassBorder),
                      const SizedBox(height: 12),

                      // Chronic Conditions
                      _buildHeaderRow(Icons.bolt, AppColors.colorPrimary, 'Chronic Conditions'),
                      const SizedBox(height: 8),
                      if (chronicDiseases.isEmpty)
                        const Text('No chronic conditions reported.', style: TextStyle(color: AppColors.textSecondary, fontSize: 13))
                      else
                        ...chronicDiseases.map((d) => _buildBulletItem(
                              label: d['disease'] ?? '',
                              badgeText: d['severity'] ?? 'mild',
                              badgeColor: _getSeverityColor(d['severity']),
                            )),

                      const SizedBox(height: 16),
                      const Divider(color: AppColors.glassBorder),
                      const SizedBox(height: 12),

                      // Current Medications
                      _buildHeaderRow(Icons.medical_services_outlined, AppColors.colorSuccess, 'Active Medications'),
                      const SizedBox(height: 8),
                      if (medications.isEmpty)
                        const Text('No medications reported.', style: TextStyle(color: AppColors.textSecondary, fontSize: 13))
                      else
                        ...medications.map((m) => Padding(
                              padding: const EdgeInsets.only(bottom: 6.0),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.02),
                                  border: Border.all(color: Colors.white.withOpacity(0.04)),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.circle, size: 6, color: AppColors.colorSuccess),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: RichText(
                                        text: TextSpan(
                                          children: [
                                            TextSpan(
                                              text: '${m['name'] ?? ''} ',
                                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                                            ),
                                            TextSpan(
                                              text: '(${m['dosage'] ?? ''} - ${m['frequency'] ?? ''})',
                                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Emergency Contacts Block
              GlassCard(
                borderColor: AppColors.glassBorder,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildHeaderRow(Icons.phone_outlined, AppColors.colorPrimary, 'Emergency Contacts'),
                      const SizedBox(height: 4),
                      const Text(
                        'Call immediately to notify family members of active dispatch:',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                      ),
                      const SizedBox(height: 16),
                      if (contacts.isEmpty)
                        const Text('No emergency contacts configured.', style: TextStyle(color: AppColors.textSecondary, fontSize: 13))
                      else
                        ...contacts.map((c) => Padding(
                              padding: const EdgeInsets.only(bottom: 10.0),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.02),
                                  border: Border.all(color: Colors.white.withOpacity(0.05)),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            c['name'] ?? '',
                                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          Text(
                                            c['relationship'] ?? '',
                                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    ElevatedButton.icon(
                                      onPressed: () => _makeCall(c['phone']),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.colorSuccess,
                                        minimumSize: const Size(120, 38),
                                        padding: const EdgeInsets.symmetric(horizontal: 10),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                      ),
                                      icon: const Icon(Icons.phone, size: 14),
                                      label: const Text('Call Contact', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                    ),
                                  ],
                                ),
                              ),
                            )),

                      // Primary Physician Info if available
                      if (doctor['name'] != null || doctor['phone'] != null || doctor['hospital'] != null) ...[
                        const SizedBox(height: 12),
                        const Divider(color: AppColors.glassBorder),
                        const SizedBox(height: 12),
                        const Text('Physician Information', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.01),
                            border: Border.all(color: Colors.white.withOpacity(0.03)),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      doctor['name'] ?? 'Primary Doctor',
                                      style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 13),
                                    ),
                                    if (doctor['hospital'] != null)
                                      Text(
                                        'Hospital: ${doctor['hospital']}',
                                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                                      ),
                                  ],
                                ),
                              ),
                              if (doctor['phone'] != null)
                                OutlinedButton.icon(
                                  onPressed: () => _makeCall(doctor['phone']),
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size(110, 36),
                                    padding: const EdgeInsets.symmetric(horizontal: 8),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                  ),
                                  icon: const Icon(Icons.phone, size: 12),
                                  label: const Text('Call Doctor', style: TextStyle(fontSize: 10)),
                                ),
                            ],
                          ),
                        ),
                      ],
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

  Widget _buildTelemetryBullet(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 6.0),
            child: Icon(Icons.circle, size: 4, color: AppColors.textMuted),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 11, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderRow(IconData icon, Color iconColor, String title) {
    return Row(
      children: [
        Icon(icon, color: iconColor, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildBulletItem({
    required String label,
    required String badgeText,
    required Color badgeColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.02),
          border: Border.all(color: Colors.white.withOpacity(0.04)),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: badgeColor.withOpacity(0.1),
                border: Border.all(color: badgeColor.withOpacity(0.3)),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                badgeText,
                style: TextStyle(
                  color: badgeColor,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getSeverityColor(String? severity) {
    switch (severity?.toLowerCase()) {
      case 'severe':
      case 'critical':
      case 'high':
        return AppColors.colorDanger;
      case 'moderate':
        return AppColors.colorWarning;
      case 'mild':
      case 'normal':
      default:
        return AppColors.colorSuccess;
    }
  }
}
