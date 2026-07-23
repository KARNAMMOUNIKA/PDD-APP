class ScannedByModel {
  final String name;
  final String email;
  final String phone;

  const ScannedByModel({
    required this.name,
    required this.email,
    required this.phone,
  });

  factory ScannedByModel.fromJson(Map<String, dynamic> json) => ScannedByModel(
        name: json['name'] ?? '',
        email: json['email'] ?? '',
        phone: json['phone'] ?? '',
      );
}

class ScanLogModel {
  final String id;
  final DateTime scanTime;
  final String ipAddress;
  final String userAgent;
  final String location;
  final String riskLevelViewed;
  final ScannedByModel? scannedBy;

  const ScanLogModel({
    required this.id,
    required this.scanTime,
    required this.ipAddress,
    required this.userAgent,
    required this.location,
    required this.riskLevelViewed,
    this.scannedBy,
  });

  factory ScanLogModel.fromJson(Map<String, dynamic> json) => ScanLogModel(
        id: json['_id'] ?? '',
        scanTime: DateTime.tryParse(json['scanTime'] ?? '') ?? DateTime.now(),
        ipAddress: json['ipAddress'] ?? '',
        userAgent: json['userAgent'] ?? '',
        location: json['location'] ?? 'Unknown',
        riskLevelViewed: json['riskLevelViewed'] ?? 'Normal',
        scannedBy: json['scannedBy'] != null
            ? ScannedByModel.fromJson(json['scannedBy'])
            : null,
      );
}
