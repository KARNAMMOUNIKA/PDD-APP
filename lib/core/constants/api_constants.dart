class ApiConstants {
  // Production Backend URL
  static const String baseUrl = 'https://medsecure-4pxi.onrender.com/api';

  // Auth
  static const String login = '$baseUrl/auth/login';
  static const String register = '$baseUrl/auth/register';
  static const String forgotPassword = '$baseUrl/auth/forgot-password';
  static const String resetPassword = '$baseUrl/auth/reset-password';

  // Profile
  static const String myProfile = '$baseUrl/profile/me';
  static const String myScans = '$baseUrl/profile/scans';
  static String emergencyProfile(String token) =>
      '$baseUrl/profile/emergency/$token';

  // Admin
  static const String adminAnalytics = '$baseUrl/admin/analytics';
  static const String adminUsers = '$baseUrl/admin/users';
  static String adminSuspendUser(String id) =>
      '$baseUrl/admin/users/$id/suspend';
  static const String adminScanLogs = '$baseUrl/admin/scan-logs';
  static const String adminSecurityLogs = '$baseUrl/admin/security-logs';
}
