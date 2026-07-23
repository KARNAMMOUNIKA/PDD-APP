/**
 * Baseline / Load Test Suite Configuration
 * Target: 100 Virtual Users (VUs) for 60 Seconds (1 Minute)
 */

const path = require('path');

module.exports = {
  // Target API Configuration
  target: {
    baseUrl: process.env.LOAD_TARGET_URL || 'http://127.0.0.1:8080',
    headers: {
      'Content-Type': 'application/json',
      'User-Agent': 'MedSecure-LoadTestEngine/1.0',
      'Authorization': 'Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.loadtest'
    }
  },

  // Workload Profile: 100 VUs, 60 seconds
  workload: {
    connections: parseInt(process.env.VUS || '100', 10), // 100 Virtual Users
    duration: parseInt(process.env.DURATION || '60', 10), // 60 Seconds (1 Minute)
    pipelining: 1,
    timeout: 10 // seconds per request
  },

  // Service Level Agreement (SLA) Threshold Assertions
  slaThresholds: {
    maxAvgLatencyMs: 150,     // Target average response time < 150ms
    maxP95LatencyMs: 350,     // Target 95th percentile < 350ms
    maxP99LatencyMs: 500,     // Target 99th percentile < 500ms
    minSuccessRatePct: 99.5,  // Target success rate >= 99.5%
    minRps: 200               // Target throughput >= 200 requests/sec
  },

  // Benchmark API Endpoints Scenarios
  requests: [
    {
      name: 'GET System Health Check',
      method: 'GET',
      path: '/api/v1/health'
    },
    {
      name: 'POST Auth User Login Payload',
      method: 'POST',
      path: '/api/v1/auth/login',
      body: JSON.stringify({
        email: 'loadtest.user@medsecure.org',
        password: 'SecurePassword123!'
      })
    },
    {
      name: 'GET Patient Medical Profile',
      method: 'GET',
      path: '/api/v1/profile/details'
    },
    {
      name: 'POST Dynamic QR Token Payload',
      method: 'POST',
      path: '/api/v1/qrcode/generate',
      body: JSON.stringify({
        patientId: 'PAT-99201-X7',
        includeVitals: true
      })
    },
    {
      name: 'POST Calculate Health Risk Index',
      method: 'POST',
      path: '/api/v1/risk/calculate',
      body: JSON.stringify({
        bpSystolic: 125,
        bpDiastolic: 82,
        glucose: 110,
        heartRate: 72
      })
    }
  ],

  // Output Reports Directory
  reporting: {
    outputDir: path.resolve(__dirname, '../reports'),
    excelFilename: 'baseline_load_test_report.xlsx'
  }
};
