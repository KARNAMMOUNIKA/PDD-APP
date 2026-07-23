# MedSecure Mobile Application - Appium Android E2E Testing Suite

This repository contains the complete **Appium End-to-End (E2E) Test Suite** for the **MedSecure Android Mobile Application** (`PDD-APP`). The framework covers **300 modular E2E test cases** across 10 core application modules and produces a multi-sheet **Excel Analytical Test Execution Report (`.xlsx`)**.

---

## 📁 Directory Structure (`mobile-appium-tests/`)

```
mobile-appium-tests/
├── config/
│   └── appium.config.js          # Appium UiAutomator2 Android Driver capabilities & server port settings
├── helpers/
│   ├── driverHelper.js          # Appium WebdriverIO session manager, element locators & screenshots
│   └── gestureUtils.js          # Android touch gesture helpers (scroll, swipe, tap by coordinates)
├── utils/
│   ├── excelReporter.js         # Custom ExcelJS reporter generating formatted 3-sheet .xlsx analysis report
│   ├── logger.js                # Timestamped console & file logging utility
│   └── testData.js              # Patient profiles, credentials, emergency contacts & QR fixtures
├── tests/                       # 10 test suites containing 300 E2E test scenarios (30 test cases each)
│   ├── 01_auth_onboarding.test.js      # APP-AUTH-001 to APP-AUTH-030 (Authentication & Onboarding)
│   ├── 02_dashboard_overview.test.js   # APP-DASH-001 to APP-DASH-030 (Dashboard & Navigation)
│   ├── 03_emergency_mode.test.js       # APP-EMERG-001 to APP-EMERG-030 (Emergency SOS & First Responder)
│   ├── 04_medical_profile.test.js      # APP-PROF-001 to APP-PROF-030 (Digital Medical Profile & Records)
│   ├── 05_qr_code_engine.test.js       # APP-QR-001 to APP-QR-030 (Dynamic QR Code Engine)
│   ├── 06_risk_analysis.test.js        # APP-RISK-001 to APP-RISK-030 (Health Risk Analysis & Vitals)
│   ├── 07_qr_identity_scanner.test.js  # APP-SCAN-001 to APP-SCAN-030 (QR & Identity Camera Scanner)
│   ├── 08_scan_history_audit.test.js   # APP-HIST-001 to APP-HIST-030 (Scan History & Audit Logs)
│   ├── 09_settings_security.test.js    # APP-SETT-001 to APP-SETT-030 (System Settings & Security Controls)
│   └── 10_admin_operations.test.js     # APP-ADM-001 to APP-ADM-030 (Admin Dashboard & System Operations)
├── reports/                     # Output directory for appium_e2e_test_report.xlsx and failure screenshots
├── runner.js                    # Node.js test runner orchestrating all 300 test cases and report generation
├── package.json                 # Node.js framework dependencies
└── README.md                    # Project documentation
```

---

## 🛠️ Prerequisites & Setup

1. **Node.js**: Ensure Node.js 18+ is installed on your machine.
2. **Appium 2.x**: Install Appium globally and the UiAutomator2 driver:
   ```bash
   npm install -g appium
   appium driver install uiautomator2
   ```
3. **Android SDK & Emulator**:
   - Ensure `ANDROID_HOME` environment variable is set.
   - Start an Android Emulator or connect a physical Android device with USB Debugging enabled.

4. **Install Project Dependencies**:
   ```bash
   cd mobile-appium-tests
   npm install
   ```

---

## 🚀 Running the Appium E2E Tests

### 1. Mock Execution Mode (Validation & Report Verification)
To execute all 300 test cases and generate the Excel Analysis Report without connecting to a live Appium server:
```bash
npm run test:mock
```

### 2. Live Appium E2E Mode (Targeting Android Device/Emulator)
Start the Appium server in a separate terminal:
```bash
appium
```
Build the Flutter debug APK and execute the Appium runner:
```bash
flutter build apk --debug
npm test
```

---

## 📊 Excel Test Report Analysis (`reports/appium_e2e_test_report.xlsx`)

The test runner automatically creates a formatted Excel file containing 3 dedicated worksheets:

1. **Sheet 1: Executive Summary**
   - High-level KPIs: Total Executed (300), Passed Count, Failed Count, Pass Rate %, Duration, Execution Timestamp, and Environment Details.
2. **Sheet 2: Module Analysis Matrix**
   - Aggregated Pass/Fail metrics for each of the 10 core application modules.
3. **Sheet 3: 300 E2E Test Cases Breakdown**
   - Detailed granular table listing all 300 test cases (`APP-AUTH-001` through `APP-ADM-030`), including Target Selectors, Expected Outcomes, Status Pills (Green for Pass, Red for Fail), Duration (ms), Timestamps, and Error Tracebacks.

---

## ⚙️ GitHub Actions CI Workflow

The workflow is defined at `.github/workflows/flutter-appium.yml` and automatically:
1. Provisions Java 17, Flutter SDK, Node.js 20, and Android SDK command-line tools.
2. Launches reactive Android Emulator (KVM accelerated).
3. Builds the Flutter Android APK.
4. Launches the Appium Server (`appium-uiautomator2-driver`).
5. Runs the 300 Appium E2E test cases.
6. Uploads `appium_e2e_test_report.xlsx` as a workflow build artifact.
