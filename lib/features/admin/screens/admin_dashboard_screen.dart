import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/risk_badge.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _loading = true;
  String? _errorMsg;

  // Stats states
  int _totalUsers = 0;
  int _totalScans = 0;
  int _criticalCases = 0;
  int _activeEmergencies = 0;

  // Lists states
  List<dynamic> _users = [];
  List<dynamic> _scans = [];
  List<dynamic> _securityLogs = [];

  // Search state
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _fetchAdminData());
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchAdminData() async {
    setState(() {
      _loading = true;
      _errorMsg = null;
    });

    final auth = AuthProviderScope.of(context);
    final headers = auth.authHeaders;

    try {
      // 1. Fetch Stats
      final statsRes = await http.get(Uri.parse(ApiConstants.adminAnalytics), headers: headers);
      final statsData = jsonDecode(statsRes.body);
      if (statsData['success'] == true && statsData['stats'] != null) {
        final st = statsData['stats'];
        _totalUsers = st['totalUsers'] ?? 0;
        _totalScans = st['totalScans'] ?? 0;
        _criticalCases = st['criticalCases'] ?? 0;
        _activeEmergencies = st['activeEmergencies'] ?? 0;
      }

      // 2. Fetch Users
      final usersRes = await http.get(Uri.parse(ApiConstants.adminUsers), headers: headers);
      final usersData = jsonDecode(usersRes.body);
      if (usersData['success'] == true) {
        _users = usersData['users'] ?? [];
      }

      // 3. Fetch Scans
      final scansRes = await http.get(Uri.parse(ApiConstants.adminScanLogs), headers: headers);
      final scansData = jsonDecode(scansRes.body);
      if (scansData['success'] == true) {
        _scans = scansData['logs'] ?? [];
      }

      // 4. Fetch Security Logs
      final logsRes = await http.get(Uri.parse(ApiConstants.adminSecurityLogs), headers: headers);
      final logsData = jsonDecode(logsRes.body);
      if (logsData['success'] == true) {
        _securityLogs = logsData['logs'] ?? [];
      }
    } catch (e) {
      _errorMsg = 'Failed to fetch administrator dashboard telemetry.';
    }

    if (mounted) {
      setState(() => _loading = false);
    }
  }

  Future<void> _handleToggleSuspend(String userId) async {
    final auth = AuthProviderScope.of(context);
    try {
      final res = await http.put(
        Uri.parse(ApiConstants.adminSuspendUser(userId)),
        headers: auth.authHeaders,
      );

      final data = jsonDecode(res.body);
      if (!res.statusCode.toString().startsWith('2')) {
        throw Exception(data['message'] ?? 'Error updating suspension status');
      }

      // Refresh data
      _fetchAdminData();
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Patient suspension updated successfully!'),
          backgroundColor: AppColors.colorSuccess,
        ),
      );
    } catch (err) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppColors.bgSecondary,
          title: const Text('Action Error'),
          content: Text(err.toString().replaceAll('Exception: ', '')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthProviderScope.of(context);
    final user = auth.user;

    // Route guard safety check (double safeguard)
    if (user == null || !user.isAdmin) {
      return Scaffold(
        backgroundColor: AppColors.bgPrimary,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.lock_outline, color: AppColors.colorDanger, size: 64),
                const SizedBox(height: 16),
                const Text(
                  'Access Restriction',
                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'This console is reserved exclusively for system administrators.',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => auth.logout(),
                  child: const Text('Return to Login'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_loading) {
      return Scaffold(
        backgroundColor: AppColors.bgPrimary,
        appBar: AppBar(
          backgroundColor: AppColors.bgPrimary,
          title: const Text('Admin Console'),
        ),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: AppColors.colorPrimary),
              SizedBox(height: 16),
              Text(
                'Initializing Admin Dashboard...',
                style: TextStyle(color: AppColors.colorPrimary, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      );
    }

    // Filter patient accounts
    final filteredUsers = _users.where((u) {
      final q = _searchQuery.toLowerCase();
      final name = (u['name'] ?? '').toString().toLowerCase();
      final email = (u['email'] ?? '').toString().toLowerCase();
      final phone = (u['phone'] ?? '').toString().toLowerCase();
      return name.contains(q) || email.contains(q) || phone.contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        backgroundColor: AppColors.bgPrimary,
        title: const Text('Administration Console'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchAdminData,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => auth.logout(),
          ),
        ],
      ),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Administration Console',
                      style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Monitor medical QR analytics, manage active patient registrations, and review safety audit history logs.',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                    ),
                    const SizedBox(height: 20),

                    if (_errorMsg != null)
                      Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: AppColors.colorDanger.withOpacity(0.1),
                          border: Border.all(color: AppColors.colorDanger.withOpacity(0.2)),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(_errorMsg!, style: const TextStyle(color: AppColors.colorDanger, fontSize: 13)),
                      ),

                    // Stats Grid Layout
                    GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      childAspectRatio: 1.6,
                      children: [
                        _buildStatCard(
                          icon: Icons.people_outline,
                          iconColor: AppColors.colorPrimary,
                          label: 'Total Patients',
                          value: '$_totalUsers',
                        ),
                        _buildStatCard(
                          icon: Icons.qr_code_2,
                          iconColor: AppColors.colorSuccess,
                          label: 'QR Scans Logged',
                          value: '$_totalScans',
                        ),
                        _buildStatCard(
                          icon: Icons.warning_amber_rounded,
                          iconColor: _criticalCases > 0 ? AppColors.colorDanger : Colors.white,
                          label: 'Critical Cases',
                          value: '$_criticalCases',
                          isAlert: _criticalCases > 0,
                        ),
                        _buildStatCard(
                          icon: Icons.history,
                          iconColor: AppColors.colorWarning,
                          label: 'Active (24H)',
                          value: '$_activeEmergencies',
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Tab Selection Bar
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.bgSecondary,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white.withOpacity(0.05)),
                      ),
                      child: TabBar(
                        controller: _tabController,
                        indicator: BoxDecoration(
                          color: AppColors.colorPrimary,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        labelColor: Colors.white,
                        unselectedLabelColor: AppColors.textSecondary,
                        labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                        tabs: const [
                          Tab(text: 'Patients'),
                          Tab(text: 'Scan Logs'),
                          Tab(text: 'Security'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: [
            // TAB 1: Patients
            _buildPatientsTab(filteredUsers),

            // TAB 2: Scan Logs
            _buildScanLogsTab(),

            // TAB 3: Security Logs
            _buildSecurityLogsTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
    bool isAlert = false,
  }) {
    return GlassCard(
      borderColor: isAlert ? AppColors.colorDanger.withOpacity(0.3) : AppColors.glassBorder,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 9, fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: TextStyle(
                      color: isAlert ? AppColors.colorDanger : Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPatientsTab(List<dynamic> filteredUsers) {
    return RefreshIndicator(
      onRefresh: _fetchAdminData,
      color: AppColors.colorPrimary,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Search Input
            TextField(
              controller: _searchController,
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                hintText: 'Search patients by name, email, phone...',
                prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: AppColors.textSecondary),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
              ),
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
            const SizedBox(height: 16),

            if (filteredUsers.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40.0),
                child: Center(
                  child: Text(
                    'No patient accounts found.',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filteredUsers.length,
                itemBuilder: (context, index) {
                  final patient = filteredUsers[index];
                  final isSuspended = patient['isSuspended'] ?? false;
                  final createdDate = patient['createdAt'] != null
                      ? DateFormat.yMMMd().format(DateTime.tryParse(patient['createdAt']) ?? DateTime.now())
                      : 'Unknown';

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: GlassCard(
                      borderColor: isSuspended ? AppColors.colorDanger.withOpacity(0.2) : AppColors.glassBorder,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    patient['name'] ?? 'Unknown Name',
                                    style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                RiskBadge(riskLevel: patient['riskScore'] ?? 'Normal'),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              patient['email'] ?? 'No email',
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                            ),
                            Text(
                              patient['phone'] ?? 'No telephone',
                              style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                            ),
                            const SizedBox(height: 12),
                            const Divider(color: AppColors.glassBorder),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Registration Date', style: TextStyle(color: AppColors.textMuted, fontSize: 9)),
                                    const SizedBox(height: 2),
                                    Text(createdDate, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                                  ],
                                ),
                                ElevatedButton(
                                  onPressed: () => _handleToggleSuspend(patient['_id']),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    foregroundColor: isSuspended ? AppColors.colorSuccess : AppColors.colorDanger,
                                    side: BorderSide(color: isSuspended ? AppColors.colorSuccess : AppColors.colorDanger),
                                    minimumSize: const Size(110, 36),
                                    padding: const EdgeInsets.symmetric(horizontal: 10),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(isSuspended ? Icons.lock_open : Icons.lock_outline, size: 14),
                                      const SizedBox(width: 4),
                                      Text(
                                        isSuspended ? 'Reactivate' : 'Suspend',
                                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildScanLogsTab() {
    return RefreshIndicator(
      onRefresh: _fetchAdminData,
      color: AppColors.colorPrimary,
      child: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: _scans.length,
        itemBuilder: (context, index) {
          final scan = _scans[index];
          final dateStr = scan['scanTime'] != null
              ? DateFormat.yMMMd().add_jm().format(DateTime.tryParse(scan['scanTime']) ?? DateTime.now())
              : 'Unknown';
          final patientName = scan['user'] != null ? scan['user']['name'] ?? 'Deleted Patient' : 'Deleted Patient';
          final patientEmail = scan['user'] != null ? scan['user']['email'] ?? 'N/A' : 'N/A';

          return Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: GlassCard(
              borderColor: AppColors.glassBorder,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(dateStr, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                        RiskBadge(riskLevel: scan['riskLevelViewed'] ?? 'Normal'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Divider(color: AppColors.glassBorder),
                    const SizedBox(height: 8),
                    
                    const Text('Patient Name', style: TextStyle(color: AppColors.textMuted, fontSize: 9)),
                    Text(patientName, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                    Text(patientEmail, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                    const SizedBox(height: 10),

                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Scanner Node', style: TextStyle(color: AppColors.textMuted, fontSize: 9)),
                              Text(scan['location'] ?? 'Unknown', style: const TextStyle(color: AppColors.colorPrimary, fontSize: 12, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('IP Address', style: TextStyle(color: AppColors.textMuted, fontSize: 9)),
                              Text(scan['ipAddress'] ?? 'Unknown', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontFamily: 'monospace')),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSecurityLogsTab() {
    return RefreshIndicator(
      onRefresh: _fetchAdminData,
      color: AppColors.colorPrimary,
      child: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: _securityLogs.length,
        itemBuilder: (context, index) {
          final log = _securityLogs[index];
          final dateStr = log['timestamp'] != null
              ? DateFormat.yMMMd().add_jm().format(DateTime.tryParse(log['timestamp']) ?? DateTime.now())
              : 'Unknown';
          final action = log['action'] ?? 'AUDIT';
          final isFail = action.contains('FAILURE') || action.contains('SUSPENDED');
          final userEmail = log['user'] != null ? log['user']['email'] ?? 'System/Guest' : 'System/Guest';

          return Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: GlassCard(
              borderColor: isFail ? AppColors.colorDanger.withOpacity(0.2) : AppColors.glassBorder,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(dateStr, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: isFail ? AppColors.colorDanger.withOpacity(0.1) : AppColors.colorSuccess.withOpacity(0.1),
                            border: Border.all(color: isFail ? AppColors.colorDanger.withOpacity(0.3) : AppColors.colorSuccess.withOpacity(0.3)),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            action,
                            style: TextStyle(
                              color: isFail ? AppColors.colorDanger : AppColors.colorSuccess,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Divider(color: AppColors.glassBorder),
                    const SizedBox(height: 8),

                    const Text('Trigger User', style: TextStyle(color: AppColors.textMuted, fontSize: 9)),
                    Text(userEmail, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),

                    const Text('Audit Details', style: TextStyle(color: AppColors.textMuted, fontSize: 9)),
                    Text(
                      log['details'] ?? 'No security details.',
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.4),
                    ),
                    const SizedBox(height: 10),

                    const Text('IP Address', style: TextStyle(color: AppColors.textMuted, fontSize: 9)),
                    Text(log['ipAddress'] ?? '0.0.0.0', style: const TextStyle(color: AppColors.textMuted, fontSize: 11, fontFamily: 'monospace')),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
