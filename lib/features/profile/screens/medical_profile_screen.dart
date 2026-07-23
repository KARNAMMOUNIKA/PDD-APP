import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/models/medical_profile_model.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/widgets/glass_card.dart';

class MedicalProfileScreen extends StatefulWidget {
  const MedicalProfileScreen({super.key});
  @override
  State<MedicalProfileScreen> createState() => _MedicalProfileScreenState();
}

class _MedicalProfileScreenState extends State<MedicalProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _loading = true;
  bool _saving = false;
  String? _success;
  String? _error;

  // Personal
  final _dobCtrl = TextEditingController();
  String _gender = 'Prefer not to say';
  String _bloodGroup = 'Unknown';
  final _heightCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  String _organDonor = 'Undecided';

  // Allergies
  List<AllergyModel> _allergies = [];
  final _allergenCtrl = TextEditingController();
  String _allergenSeverity = 'mild';
  final _allergenDescCtrl = TextEditingController();

  // Diseases
  List<ChronicDiseaseModel> _diseases = [];
  final _diseaseCtrl = TextEditingController();
  String _diseaseSeverity = 'mild';
  final _diseaseYearCtrl = TextEditingController();

  // Medications
  List<MedicationModel> _medications = [];
  final _medNameCtrl = TextEditingController();
  final _medDosageCtrl = TextEditingController();
  final _medFreqCtrl = TextEditingController();

  // Contacts
  List<EmergencyContactModel> _contacts = [];
  final _contactNameCtrl = TextEditingController();
  final _contactRelCtrl = TextEditingController();
  final _contactPhoneCtrl = TextEditingController();

  // Doctor
  final _doctorNameCtrl = TextEditingController();
  final _doctorPhoneCtrl = TextEditingController();
  final _doctorHospitalCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadProfile());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final auth = AuthProviderScope.of(context);
    try {
      final res = await http.get(Uri.parse(ApiConstants.myProfile), headers: auth.authHeaders);
      final data = jsonDecode(res.body);
      if (data['success'] == true && data['profile'] != null) {
        final p = MedicalProfileModel.fromJson(data['profile']);
        setState(() {
          _dobCtrl.text = p.dob.isNotEmpty ? p.dob.substring(0, 10) : '';
          _gender = p.gender;
          _bloodGroup = p.bloodGroup;
          _heightCtrl.text = p.height?.toString() ?? '';
          _weightCtrl.text = p.weight?.toString() ?? '';
          _organDonor = p.organDonorStatus;
          _allergies = List.from(p.allergies);
          _diseases = List.from(p.chronicDiseases);
          _medications = List.from(p.currentMedications);
          _contacts = List.from(p.emergencyContacts);
          _doctorNameCtrl.text = p.doctorInfo.name ?? '';
          _doctorPhoneCtrl.text = p.doctorInfo.phone ?? '';
          _doctorHospitalCtrl.text = p.doctorInfo.hospital ?? '';
        });
      }
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _saveProfile() async {
    if (_dobCtrl.text.isEmpty) {
      setState(() { _error = 'Please specify Date of Birth.'; });
      _tabController.animateTo(0);
      return;
    }
    if (_contacts.isEmpty) {
      setState(() { _error = 'Please add at least one emergency contact.'; });
      _tabController.animateTo(3);
      return;
    }
    setState(() { _saving = true; _error = null; _success = null; });
    final auth = AuthProviderScope.of(context);
    try {
      final payload = {
        'dob': _dobCtrl.text,
        'gender': _gender,
        'bloodGroup': _bloodGroup,
        if (_heightCtrl.text.isNotEmpty) 'height': double.tryParse(_heightCtrl.text),
        if (_weightCtrl.text.isNotEmpty) 'weight': double.tryParse(_weightCtrl.text),
        'organDonorStatus': _organDonor,
        'allergies': _allergies.map((a) => a.toJson()).toList(),
        'chronicDiseases': _diseases.map((d) => d.toJson()).toList(),
        'currentMedications': _medications.map((m) => m.toJson()).toList(),
        'emergencyContacts': _contacts.map((c) => c.toJson()).toList(),
        'doctorInfo': DoctorInfoModel(
          name: _doctorNameCtrl.text,
          phone: _doctorPhoneCtrl.text,
          hospital: _doctorHospitalCtrl.text,
        ).toJson(),
      };
      final res = await http.put(
        Uri.parse(ApiConstants.myProfile),
        headers: auth.authHeaders,
        body: jsonEncode(payload),
      );
      final data = jsonDecode(res.body);
      if (!res.statusCode.toString().startsWith('2')) throw Exception(data['message']);
      setState(() => _success = 'Profile updated! Risk: ${data['profile']['riskScore']}');
    } catch (e) {
      setState(() => _error = e.toString().replaceAll('Exception: ', ''));
    }
    setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        title: const Text('Medical Identity'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelColor: AppColors.colorPrimary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.colorPrimary,
          tabs: const [
            Tab(text: 'Personal'),
            Tab(text: 'Medical'),
            Tab(text: 'Medications'),
            Tab(text: 'Contacts'),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.colorPrimary))
          : Column(
              children: [
                if (_error != null || _success != null)
                  _Banner(message: _error ?? _success!, isError: _error != null),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _PersonalTab(
                        dobCtrl: _dobCtrl,
                        gender: _gender, onGenderChanged: (v) => setState(() => _gender = v!),
                        bloodGroup: _bloodGroup, onBloodChanged: (v) => setState(() => _bloodGroup = v!),
                        heightCtrl: _heightCtrl,
                        weightCtrl: _weightCtrl,
                        organDonor: _organDonor, onDonorChanged: (v) => setState(() => _organDonor = v!),
                      ),
                      _MedicalTab(
                        allergies: _allergies,
                        allergenCtrl: _allergenCtrl,
                        allergenSeverity: _allergenSeverity,
                        onAllergenSeverityChanged: (v) => setState(() => _allergenSeverity = v!),
                        allergenDescCtrl: _allergenDescCtrl,
                        onAddAllergy: () {
                          if (_allergenCtrl.text.isEmpty) return;
                          setState(() {
                            _allergies.add(AllergyModel(allergen: _allergenCtrl.text, severity: _allergenSeverity, description: _allergenDescCtrl.text));
                            _allergenCtrl.clear(); _allergenDescCtrl.clear();
                          });
                        },
                        onRemoveAllergy: (i) => setState(() => _allergies.removeAt(i)),
                        diseases: _diseases,
                        diseaseCtrl: _diseaseCtrl,
                        diseaseSeverity: _diseaseSeverity,
                        onDiseaseSeverityChanged: (v) => setState(() => _diseaseSeverity = v!),
                        diseaseYearCtrl: _diseaseYearCtrl,
                        onAddDisease: () {
                          if (_diseaseCtrl.text.isEmpty) return;
                          setState(() {
                            _diseases.add(ChronicDiseaseModel(disease: _diseaseCtrl.text, severity: _diseaseSeverity, diagnosedYear: int.tryParse(_diseaseYearCtrl.text)));
                            _diseaseCtrl.clear(); _diseaseYearCtrl.clear();
                          });
                        },
                        onRemoveDisease: (i) => setState(() => _diseases.removeAt(i)),
                      ),
                      _MedicationsTab(
                        medications: _medications,
                        medNameCtrl: _medNameCtrl,
                        medDosageCtrl: _medDosageCtrl,
                        medFreqCtrl: _medFreqCtrl,
                        onAdd: () {
                          if (_medNameCtrl.text.isEmpty) return;
                          setState(() {
                            _medications.add(MedicationModel(name: _medNameCtrl.text, dosage: _medDosageCtrl.text, frequency: _medFreqCtrl.text));
                            _medNameCtrl.clear(); _medDosageCtrl.clear(); _medFreqCtrl.clear();
                          });
                        },
                        onRemove: (i) => setState(() => _medications.removeAt(i)),
                      ),
                      _ContactsTab(
                        contacts: _contacts,
                        nameCtrl: _contactNameCtrl,
                        relCtrl: _contactRelCtrl,
                        phoneCtrl: _contactPhoneCtrl,
                        doctorNameCtrl: _doctorNameCtrl,
                        doctorPhoneCtrl: _doctorPhoneCtrl,
                        doctorHospitalCtrl: _doctorHospitalCtrl,
                        onAdd: () {
                          if (_contactNameCtrl.text.isEmpty || _contactPhoneCtrl.text.isEmpty) return;
                          setState(() {
                            _contacts.add(EmergencyContactModel(name: _contactNameCtrl.text, relationship: _contactRelCtrl.text, phone: _contactPhoneCtrl.text));
                            _contactNameCtrl.clear(); _contactRelCtrl.clear(); _contactPhoneCtrl.clear();
                          });
                        },
                        onRemove: (i) => setState(() => _contacts.removeAt(i)),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: ElevatedButton(
                    onPressed: _saving ? null : _saveProfile,
                    child: _saving
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Text('Save & Encrypt Profile'),
                  ),
                ),
              ],
            ),
    );
  }
}

class _Banner extends StatelessWidget {
  final String message;
  final bool isError;
  const _Banner({required this.message, required this.isError});
  @override
  Widget build(BuildContext context) {
    final color = isError ? AppColors.colorDanger : AppColors.colorSuccess;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: color.withOpacity(0.1),
      child: Row(
        children: [
          Icon(isError ? Icons.error_outline : Icons.check_circle_outline, color: color, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(message, style: TextStyle(color: color, fontSize: 13))),
        ],
      ),
    );
  }
}

// --- Tab Widgets ---

class _PersonalTab extends StatelessWidget {
  final TextEditingController dobCtrl, heightCtrl, weightCtrl;
  final String gender, bloodGroup, organDonor;
  final void Function(String?) onGenderChanged, onBloodChanged, onDonorChanged;

  const _PersonalTab({
    required this.dobCtrl, required this.heightCtrl, required this.weightCtrl,
    required this.gender, required this.onGenderChanged,
    required this.bloodGroup, required this.onBloodChanged,
    required this.organDonor, required this.onDonorChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionTitle('Personal Identifiers'),
            _FieldLabel('Date of Birth *'),
            TextField(
              controller: dobCtrl,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: const InputDecoration(hintText: 'YYYY-MM-DD'),
            ),
            const SizedBox(height: 14),
            _FieldLabel('Gender *'),
            _DropdownField(value: gender, items: const ['Male', 'Female', 'Other', 'Prefer not to say'], onChanged: onGenderChanged),
            const SizedBox(height: 14),
            _FieldLabel('Blood Group *'),
            _DropdownField(value: bloodGroup, items: const ['Unknown', 'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'], onChanged: onBloodChanged),
            const SizedBox(height: 14),
            _FieldLabel('Height (cm)'),
            TextField(controller: heightCtrl, keyboardType: TextInputType.number, style: const TextStyle(color: AppColors.textPrimary), decoration: const InputDecoration(hintText: 'e.g. 175')),
            const SizedBox(height: 14),
            _FieldLabel('Weight (kg)'),
            TextField(controller: weightCtrl, keyboardType: TextInputType.number, style: const TextStyle(color: AppColors.textPrimary), decoration: const InputDecoration(hintText: 'e.g. 70')),
            const SizedBox(height: 14),
            _FieldLabel('Organ Donor Status'),
            _DropdownField(value: organDonor, items: const ['Undecided', 'Yes', 'No'], onChanged: onDonorChanged),
          ],
        ),
      ),
    );
  }
}

class _MedicalTab extends StatelessWidget {
  final List<AllergyModel> allergies;
  final TextEditingController allergenCtrl, allergenDescCtrl;
  final String allergenSeverity;
  final void Function(String?) onAllergenSeverityChanged;
  final VoidCallback onAddAllergy;
  final void Function(int) onRemoveAllergy;

  final List<ChronicDiseaseModel> diseases;
  final TextEditingController diseaseCtrl, diseaseYearCtrl;
  final String diseaseSeverity;
  final void Function(String?) onDiseaseSeverityChanged;
  final VoidCallback onAddDisease;
  final void Function(int) onRemoveDisease;

  const _MedicalTab({
    required this.allergies, required this.allergenCtrl, required this.allergenDescCtrl,
    required this.allergenSeverity, required this.onAllergenSeverityChanged,
    required this.onAddAllergy, required this.onRemoveAllergy,
    required this.diseases, required this.diseaseCtrl, required this.diseaseYearCtrl,
    required this.diseaseSeverity, required this.onDiseaseSeverityChanged,
    required this.onAddDisease, required this.onRemoveDisease,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionTitle('Severe Allergies'),
                const Text('List allergens that cause reactions', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                const SizedBox(height: 12),
                TextField(controller: allergenCtrl, style: const TextStyle(color: AppColors.textPrimary), decoration: const InputDecoration(hintText: 'Allergen (e.g. Penicillin)')),
                const SizedBox(height: 8),
                _DropdownField(value: allergenSeverity, items: const ['mild', 'moderate', 'severe'], onChanged: onAllergenSeverityChanged),
                const SizedBox(height: 8),
                TextField(controller: allergenDescCtrl, style: const TextStyle(color: AppColors.textPrimary), decoration: const InputDecoration(hintText: 'Reaction details (optional)')),
                const SizedBox(height: 8),
                OutlinedButton.icon(onPressed: onAddAllergy, icon: const Icon(Icons.add, size: 18), label: const Text('Add Allergy'), style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 44))),
                const SizedBox(height: 12),
                ..._buildList(allergies.map((a) => '${a.allergen} (${a.severity})').toList(), onRemoveAllergy),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionTitle('Chronic Conditions'),
                const Text('List diagnosed medical conditions', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                const SizedBox(height: 12),
                TextField(controller: diseaseCtrl, style: const TextStyle(color: AppColors.textPrimary), decoration: const InputDecoration(hintText: 'Disease Name')),
                const SizedBox(height: 8),
                _DropdownField(value: diseaseSeverity, items: const ['mild', 'moderate', 'severe'], onChanged: onDiseaseSeverityChanged),
                const SizedBox(height: 8),
                TextField(controller: diseaseYearCtrl, keyboardType: TextInputType.number, style: const TextStyle(color: AppColors.textPrimary), decoration: const InputDecoration(hintText: 'Diagnosis Year (optional)')),
                const SizedBox(height: 8),
                OutlinedButton.icon(onPressed: onAddDisease, icon: const Icon(Icons.add, size: 18), label: const Text('Add Condition'), style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 44))),
                const SizedBox(height: 12),
                ..._buildList(diseases.map((d) => '${d.disease} (${d.severity})').toList(), onRemoveDisease),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildList(List<String> items, void Function(int) onRemove) {
    return items.asMap().entries.map((e) => Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.02), borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.glassBorder)),
      child: Row(
        children: [
          Expanded(child: Text(e.value, style: const TextStyle(color: Colors.white, fontSize: 13))),
          GestureDetector(onTap: () => onRemove(e.key), child: const Icon(Icons.delete_outline, color: AppColors.colorDanger, size: 18)),
        ],
      ),
    )).toList();
  }
}

class _MedicationsTab extends StatelessWidget {
  final List<MedicationModel> medications;
  final TextEditingController medNameCtrl, medDosageCtrl, medFreqCtrl;
  final VoidCallback onAdd;
  final void Function(int) onRemove;

  const _MedicationsTab({
    required this.medications, required this.medNameCtrl, required this.medDosageCtrl,
    required this.medFreqCtrl, required this.onAdd, required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionTitle('Current Medications'),
            const Text('List active pharmaceutical treatments', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            const SizedBox(height: 12),
            TextField(controller: medNameCtrl, style: const TextStyle(color: AppColors.textPrimary), decoration: const InputDecoration(hintText: 'Medication Name (e.g. Metformin)')),
            const SizedBox(height: 8),
            TextField(controller: medDosageCtrl, style: const TextStyle(color: AppColors.textPrimary), decoration: const InputDecoration(hintText: 'Dosage (e.g. 500mg)')),
            const SizedBox(height: 8),
            TextField(controller: medFreqCtrl, style: const TextStyle(color: AppColors.textPrimary), decoration: const InputDecoration(hintText: 'Frequency (e.g. Twice daily)')),
            const SizedBox(height: 8),
            OutlinedButton.icon(onPressed: onAdd, icon: const Icon(Icons.add, size: 18), label: const Text('Add Medication'), style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 44))),
            const SizedBox(height: 12),
            ...medications.asMap().entries.map((e) => Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.02), borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.glassBorder)),
              child: Row(
                children: [
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(e.value.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
                      if ((e.value.dosage ?? '').isNotEmpty || (e.value.frequency ?? '').isNotEmpty)
                        Text('${e.value.dosage ?? ''} ${e.value.frequency ?? ''}'.trim(), style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                    ],
                  )),
                  GestureDetector(onTap: () => onRemove(e.key), child: const Icon(Icons.delete_outline, color: AppColors.colorDanger, size: 18)),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }
}

class _ContactsTab extends StatelessWidget {
  final List<EmergencyContactModel> contacts;
  final TextEditingController nameCtrl, relCtrl, phoneCtrl;
  final TextEditingController doctorNameCtrl, doctorPhoneCtrl, doctorHospitalCtrl;
  final VoidCallback onAdd;
  final void Function(int) onRemove;

  const _ContactsTab({
    required this.contacts, required this.nameCtrl, required this.relCtrl, required this.phoneCtrl,
    required this.doctorNameCtrl, required this.doctorPhoneCtrl, required this.doctorHospitalCtrl,
    required this.onAdd, required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionTitle('Emergency Contacts *'),
                const Text('Add at least one contact to alert in emergencies', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                const SizedBox(height: 12),
                TextField(controller: nameCtrl, style: const TextStyle(color: AppColors.textPrimary), decoration: const InputDecoration(hintText: 'Contact Name')),
                const SizedBox(height: 8),
                TextField(controller: relCtrl, style: const TextStyle(color: AppColors.textPrimary), decoration: const InputDecoration(hintText: 'Relationship (e.g. Spouse)')),
                const SizedBox(height: 8),
                TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, style: const TextStyle(color: AppColors.textPrimary), decoration: const InputDecoration(hintText: 'Phone Number')),
                const SizedBox(height: 8),
                OutlinedButton.icon(onPressed: onAdd, icon: const Icon(Icons.person_add_outlined, size: 18), label: const Text('Add Contact'), style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 44))),
                const SizedBox(height: 12),
                ...contacts.asMap().entries.map((e) => Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.02), borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.glassBorder)),
                  child: Row(
                    children: [
                      Expanded(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(e.value.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
                          Text('${e.value.relationship} · ${e.value.phone}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                        ],
                      )),
                      GestureDetector(onTap: () => onRemove(e.key), child: const Icon(Icons.delete_outline, color: AppColors.colorDanger, size: 18)),
                    ],
                  ),
                )),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionTitle('Primary Physician'),
                const Text('Doctor details for hospital communication', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                const SizedBox(height: 12),
                TextField(controller: doctorNameCtrl, style: const TextStyle(color: AppColors.textPrimary), decoration: const InputDecoration(hintText: "Doctor's Name")),
                const SizedBox(height: 8),
                TextField(controller: doctorPhoneCtrl, keyboardType: TextInputType.phone, style: const TextStyle(color: AppColors.textPrimary), decoration: const InputDecoration(hintText: 'Physician Phone')),
                const SizedBox(height: 8),
                TextField(controller: doctorHospitalCtrl, style: const TextStyle(color: AppColors.textPrimary), decoration: const InputDecoration(hintText: 'Hospital Affiliation')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Helpers
class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(text, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
  );
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(text, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w500)),
  );
}

class _DropdownField extends StatelessWidget {
  final String value;
  final List<String> items;
  final void Function(String?) onChanged;
  const _DropdownField({required this.value, required this.items, required this.onChanged});
  @override
  Widget build(BuildContext context) => DropdownButtonFormField<String>(
    value: value,
    items: items.map((i) => DropdownMenuItem(value: i, child: Text(i))).toList(),
    onChanged: onChanged,
    dropdownColor: AppColors.bgSecondary,
    style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
    decoration: const InputDecoration(),
  );
}
