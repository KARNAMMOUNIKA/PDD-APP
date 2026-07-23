class AllergyModel {
  final String allergen;
  final String severity;
  final String? description;

  const AllergyModel({
    required this.allergen,
    required this.severity,
    this.description,
  });

  factory AllergyModel.fromJson(Map<String, dynamic> json) => AllergyModel(
        allergen: json['allergen'] ?? '',
        severity: json['severity'] ?? 'mild',
        description: json['description'],
      );

  Map<String, dynamic> toJson() => {
        'allergen': allergen,
        'severity': severity,
        if (description != null) 'description': description,
      };
}

class ChronicDiseaseModel {
  final String disease;
  final String severity;
  final int? diagnosedYear;

  const ChronicDiseaseModel({
    required this.disease,
    required this.severity,
    this.diagnosedYear,
  });

  factory ChronicDiseaseModel.fromJson(Map<String, dynamic> json) =>
      ChronicDiseaseModel(
        disease: json['disease'] ?? '',
        severity: json['severity'] ?? 'mild',
        diagnosedYear: json['diagnosedYear'],
      );

  Map<String, dynamic> toJson() => {
        'disease': disease,
        'severity': severity,
        if (diagnosedYear != null) 'diagnosedYear': diagnosedYear,
      };
}

class MedicationModel {
  final String name;
  final String? dosage;
  final String? frequency;

  const MedicationModel({
    required this.name,
    this.dosage,
    this.frequency,
  });

  factory MedicationModel.fromJson(Map<String, dynamic> json) =>
      MedicationModel(
        name: json['name'] ?? '',
        dosage: json['dosage'],
        frequency: json['frequency'],
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        if (dosage != null) 'dosage': dosage,
        if (frequency != null) 'frequency': frequency,
      };
}

class EmergencyContactModel {
  final String name;
  final String relationship;
  final String phone;

  const EmergencyContactModel({
    required this.name,
    required this.relationship,
    required this.phone,
  });

  factory EmergencyContactModel.fromJson(Map<String, dynamic> json) =>
      EmergencyContactModel(
        name: json['name'] ?? '',
        relationship: json['relationship'] ?? '',
        phone: json['phone'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'relationship': relationship,
        'phone': phone,
      };
}

class DoctorInfoModel {
  final String? name;
  final String? phone;
  final String? hospital;

  const DoctorInfoModel({this.name, this.phone, this.hospital});

  factory DoctorInfoModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const DoctorInfoModel();
    return DoctorInfoModel(
      name: json['name'],
      phone: json['phone'],
      hospital: json['hospital'],
    );
  }

  Map<String, dynamic> toJson() => {
        if (name != null) 'name': name,
        if (phone != null) 'phone': phone,
        if (hospital != null) 'hospital': hospital,
      };
}

class MedicalProfileModel {
  final String? id;
  final String dob;
  final String gender;
  final String bloodGroup;
  final double? height;
  final double? weight;
  final String organDonorStatus;
  final List<AllergyModel> allergies;
  final List<ChronicDiseaseModel> chronicDiseases;
  final List<MedicationModel> currentMedications;
  final List<EmergencyContactModel> emergencyContacts;
  final DoctorInfoModel doctorInfo;
  final String riskScore;
  final List<String> riskBreakdown;

  const MedicalProfileModel({
    this.id,
    required this.dob,
    required this.gender,
    required this.bloodGroup,
    this.height,
    this.weight,
    required this.organDonorStatus,
    required this.allergies,
    required this.chronicDiseases,
    required this.currentMedications,
    required this.emergencyContacts,
    required this.doctorInfo,
    required this.riskScore,
    required this.riskBreakdown,
  });

  factory MedicalProfileModel.fromJson(Map<String, dynamic> json) =>
      MedicalProfileModel(
        id: json['_id'],
        dob: json['dob'] ?? '',
        gender: json['gender'] ?? 'Prefer not to say',
        bloodGroup: json['bloodGroup'] ?? 'Unknown',
        height: (json['height'] as num?)?.toDouble(),
        weight: (json['weight'] as num?)?.toDouble(),
        organDonorStatus: json['organDonorStatus'] ?? 'Undecided',
        allergies: (json['allergies'] as List<dynamic>? ?? [])
            .map((e) => AllergyModel.fromJson(e))
            .toList(),
        chronicDiseases: (json['chronicDiseases'] as List<dynamic>? ?? [])
            .map((e) => ChronicDiseaseModel.fromJson(e))
            .toList(),
        currentMedications:
            (json['currentMedications'] as List<dynamic>? ?? [])
                .map((e) => MedicationModel.fromJson(e))
                .toList(),
        emergencyContacts: (json['emergencyContacts'] as List<dynamic>? ?? [])
            .map((e) => EmergencyContactModel.fromJson(e))
            .toList(),
        doctorInfo: DoctorInfoModel.fromJson(
            json['doctorInfo'] as Map<String, dynamic>?),
        riskScore: json['riskScore'] ?? 'Normal',
        riskBreakdown: List<String>.from(json['riskBreakdown'] ?? []),
      );

  MedicalProfileModel empty() => const MedicalProfileModel(
        dob: '',
        gender: 'Prefer not to say',
        bloodGroup: 'Unknown',
        organDonorStatus: 'Undecided',
        allergies: [],
        chronicDiseases: [],
        currentMedications: [],
        emergencyContacts: [],
        doctorInfo: DoctorInfoModel(),
        riskScore: 'Normal',
        riskBreakdown: [],
      );
}
