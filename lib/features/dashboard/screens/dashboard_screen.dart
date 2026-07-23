import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/models/medical_profile_model.dart';
import '../../../core/models/scan_log_model.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/risk_meter.dart';
import '../../../core/widgets/risk_badge.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  MedicalProfileModel? _profile;
  List<ScanLogModel> _scans = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _fetchData());
  }

  Future<void> _fetchData() async {
    setState(() => _loading = true);
    final auth = AuthProviderScope.of(context);
    try {
      final profileRes = await http.get(
        Uri.parse(ApiConstants.myProfile),
        headers: auth.authHeaders,
      );
      final profileData = jsonDecode(profileRes.body);
      if (profileData['success'] == true && profileData['profile'] != null) {
        _profile = MedicalProfileModel.fromJson(profileData['profile']);
      }

      final scansRes = await http.get(
        Uri.parse(ApiConstants.myScans),
        headers: auth.authHeaders,
      );
      final scansData = jsonDecode(scansRes.body);
      if (scansData['success'] == true) {
        final logs = (scansData['logs'] as List).map((e) => ScanLogModel.fromJson(e)).toList();
        _scans = logs.take(4).toList();
      }
    } catch (e) {
      _error = 'Error fetching dashboard data.';
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthProviderScope.of(context);
    final user = auth.user;

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        backgroundColor: AppColors.bgPrimary,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Welcome, ${user?.name.split(' ').first ?? ''}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const Text('Identity: Encrypted & Secured',
                style: TextStyle(fontSize: 11, color: AppColors.colorSuccess)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_outlined, color: AppColors.textSecondary),
            onPressed: _fetchData,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(color: AppColors.colorPrimary),
                SizedBox(height: 16),
                Text('Decrypting Healthcare Records...', style: TextStyle(color: AppColors.colorPrimary, fontWeight: FontWeight.w600)),
              ],
            ))
          : RefreshIndicator(
              onRefresh: _fetchData,
              color: AppColors.colorPrimary,
              backgroundColor: AppColors.bgSecondary,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Quick actions row
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => context.go('/scan'),
                            icon: const Icon(Icons.qr_code_scanner, size: 18),
                            label: const Text('Scan Patient'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                        if (_profile != null) ...[
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => context.go('/qr-code'),
                              icon: const Icon(Icons.qr_code_2, size: 18),
                              label: const Text('My QR'),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                textStyle: const TextStyle(fontSize: 13),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 16),

                    // No profile warning
                    if (_profile == null) ...[
                      GlassCard(
                        borderColor: AppColors.colorWarning.withOpacity(0.3),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.warning_amber_rounded, color: AppColors.colorWarning, size: 26),
                                SizedBox(width: 10),
                                Text('Profile Incomplete', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                              ],
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'You have not configured your medical details yet. Responders will not be able to view vital life-saving indicators.',
                              style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.5),
                            ),
                            const SizedBox(height: 14),
                            ElevatedButton.icon(
                              onPressed: () => context.go('/profile'),
                              icon: const Icon(Icons.person_add_outlined, size: 18),
                              label: const Text('Complete Medical Profile'),
                              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 46)),
                            ),
                          ],
                        ),
                      ),
                    ],

                    if (_profile != null) ...[
                      // Risk Meter card
                      GlassCard(
                        child: Column(
                          children: [
                            RiskMeter(score: _profile!.riskScore),
                            const SizedBox(height: 14),
                            GestureDetector(
                              onTap: () => context.go('/risk-analysis'),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text('Analyze Health Factors', style: TextStyle(color: AppColors.colorPrimary, fontWeight: FontWeight.w600, fontSize: 13)),
                                  SizedBox(width: 4),
                                  Icon(Icons.arrow_forward, color: AppColors.colorPrimary, size: 16),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // QR Card
                      GlassCard(
                        child: Column(
                          children: [
                            const Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Emergency QR Card', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                                      SizedBox(height: 4),
                                      Text('Responders scan this to view medical status', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                                    ],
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
                              child: Image.network(
                                'https://api.qrserver.com/v1/create-qr-code/?size=150x150&data=${Uri.encodeComponent('medsecure/emergency/${auth.user?.qrToken ?? ''}')}',
                                width: 130,
                                height: 130,
                                errorBuilder: (_, __, ___) => const Icon(Icons.qr_code_2, size: 130, color: AppColors.bgPrimary),
                              ),
                            ),
                            const SizedBox(height: 16),
                            OutlinedButton.icon(
                              onPressed: () => context.go('/qr-code'),
                              icon: const Icon(Icons.open_in_full, size: 16),
                              label: const Text('View Full QR Card'),
                              style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 44)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Emergency Contacts
                      GlassCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Emergency Contacts', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                            const SizedBox(height: 4),
                            const Text('Notified first in medical dispatch', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                            const SizedBox(height: 14),
                            ..._profile!.emergencyContacts.map((c) => _ContactItem(contact: c)),
                            const SizedBox(height: 12),
                            OutlinedButton(
                              onPressed: () => context.go('/profile'),
                              child: const Text('Manage Contacts'),
                              style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 44)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Recent Scans
                      GlassCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Recent Access Logs', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                                      SizedBox(height: 2),
                                      Text('Real-time QR scan telemetry', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                                    ],
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => context.go('/history'),
                                  child: const Row(
                                    children: [
                                      Text('View All', style: TextStyle(color: AppColors.colorPrimary, fontSize: 12, fontWeight: FontWeight.w600)),
                                      SizedBox(width: 2),
                                      Icon(Icons.arrow_forward, color: AppColors.colorPrimary, size: 14),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            if (_scans.isEmpty)
                              const Center(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(vertical: 20),
                                  child: Text('No scan records. Your QR is secure.', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                                ),
                              )
                            else
                              ..._scans.map((s) => _ScanLogItem(scan: s)),
                          ],
                        ),
                      ),
                    ],

                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(_error!, style: const TextStyle(color: AppColors.colorDanger, fontSize: 12), textAlign: TextAlign.center),
                    ],
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
    );
  }
}

class _ContactItem extends StatelessWidget {
  final EmergencyContactModel contact;
  const _ContactItem({required this.contact});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.02),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(contact.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14)),
                Text(contact.relationship, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
              ],
            ),
          ),
          GestureDetector(
            onTap: () {},
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.colorPrimaryGlow,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.colorPrimary.withOpacity(0.2)),
              ),
              child: const Icon(Icons.phone, color: AppColors.colorPrimary, size: 16),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScanLogItem extends StatelessWidget {
  final ScanLogModel scan;
  const _ScanLogItem({required this.scan});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.02),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  scan.scannedBy != null ? '${scan.scannedBy!.name} (Patient)' : scan.location,
                  style: const TextStyle(color: AppColors.colorPrimary, fontWeight: FontWeight.w600, fontSize: 12),
                ),
                const SizedBox(height: 2),
                Text(
                  '${scan.scanTime.toLocal().toString().substring(0, 16)} · ${scan.ipAddress}',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          RiskBadge(riskLevel: scan.riskLevelViewed, fontSize: 9),
        ],
      ),
    );
  }
}
