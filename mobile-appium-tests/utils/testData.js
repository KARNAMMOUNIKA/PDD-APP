/**
 * Test Data Fixtures for 300 E2E Test Cases
 */

module.exports = {
  users: {
    validUser: {
      email: 'john.doe@medsecure.org',
      password: 'SecurePassword123!',
      fullName: 'Johnathan Doe',
      phone: '+1-555-019-2834',
      dob: '1988-05-14',
      bloodType: 'O+'
    },
    adminUser: {
      email: 'admin.operator@medsecure.org',
      password: 'AdminRootPassword99!',
      role: 'SUPER_ADMIN',
      pin: '9876'
    },
    emergencyContact: {
      name: 'Sarah Doe',
      relationship: 'Spouse',
      phone: '+1-555-982-1102'
    }
  },

  medicalProfile: {
    chronicConditions: ['Type 2 Diabetes', 'Hypertension', 'Asthma'],
    allergies: ['Penicillin', 'Peanuts', 'Latex'],
    medications: [
      { name: 'Metformin', dosage: '500mg', frequency: 'Twice daily' },
      { name: 'Lisinopril', dosage: '10mg', frequency: 'Once daily' }
    ],
    organDonor: true,
    insurance: {
      provider: 'Blue Cross Shield',
      policyNumber: 'BCS-99201-X7',
      groupNumber: 'GRP-88192'
    }
  },

  qrConfig: {
    refreshIntervalSeconds: 30,
    securityPin: '4321',
    qrFormat: 'MEDSECURE_V2_ENCRYPTED'
  },

  riskMetrics: {
    bpSystolic: 125,
    bpDiastolic: 82,
    heartRate: 72,
    glucoseLevel: 110,
    expectedRiskCategory: 'Moderate Low'
  }
};
