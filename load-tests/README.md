# MedSecure Baseline & Load Testing Framework

This module provides an automated **Baseline & Load Testing Suite** designed to evaluate system stability and response times under an expected normal concurrent workload of **100 virtual users (VUs)** running continuously for **1 minute (60 seconds)**.

---

## 📊 Workload & SLA Profile

- **Concurrent Users (VUs)**: `100` simultaneous connections
- **Duration**: `60 seconds` (1 minute continuous traffic)
- **Target Operations**: System Health Check, User Login, Profile Retrieval, Dynamic QR Token Generation, Risk Score Calculation
- **Service Level Agreement (SLA) Targets**:
  - **Success Rate**: ≥ 99.5%
  - **Average Response Time**: ≤ 150 ms
  - **95th Percentile (p95)**: ≤ 350 ms
  - **99th Percentile (p99)**: ≤ 500 ms

---

## 🛠️ Installation & Setup

1. **Install Load Testing Dependencies**:
   ```bash
   cd load-tests
   npm install
   ```

---

## 🚀 Running the Baseline Load Test

### 1. Standard 100 VUs x 1 Minute Baseline Test
```bash
npm run test:load
```

### 2. Custom VUs and Duration
```bash
node runner.js --connections 100 --duration 60
```

### 3. Quick 10-Second Sanity Test
```bash
npm run test:load:quick
```

---

## 📈 Excel Analysis Report Output (`reports/baseline_load_test_report.xlsx`)

The test runner automatically generates a multi-sheet Excel performance report containing:

1. **Executive Dashboard**: Overall KPI summary, throughput (req/sec), total request count, pass/fail totals, average/p95/p99 latency metrics, and SLA pass/fail status.
2. **Latency Breakdown**: Percentile distribution curve (Min, p50, p75, p90, p95, p99, Max) with color-coded SLA compliance pills.
3. **Endpoint Scenarios**: Granular metrics for each API endpoint route.
