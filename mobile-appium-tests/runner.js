/**
 * Test Runner Orchestrator for MedSecure Appium 300 E2E Test Cases
 * Executes 10 test modules, tracks metrics, and generates formatted Excel Analysis Report.
 */

const driverHelper = require('./helpers/driverHelper');
const excelReporter = require('./utils/excelReporter');
const logger = require('./utils/logger');

// Import all 10 test suite modules
const suite01 = require('./tests/01_auth_onboarding.test.js');
const suite02 = require('./tests/02_dashboard_overview.test.js');
const suite03 = require('./tests/03_emergency_mode.test.js');
const suite04 = require('./tests/04_medical_profile.test.js');
const suite05 = require('./tests/05_qr_code_engine.test.js');
const suite06 = require('./tests/06_risk_analysis.test.js');
const suite07 = require('./tests/07_qr_identity_scanner.test.js');
const suite08 = require('./tests/08_scan_history_audit.test.js');
const suite09 = require('./tests/09_settings_security.test.js');
const suite10 = require('./tests/10_admin_operations.test.js');

const allSuites = [
  { name: 'Authentication & Onboarding', tests: suite01 },
  { name: 'Dashboard & Overview', tests: suite02 },
  { name: 'Emergency Mode & Access', tests: suite03 },
  { name: 'Medical Profile & Records', tests: suite04 },
  { name: 'Dynamic QR Code Engine', tests: suite05 },
  { name: 'Risk Analysis & Health Index', tests: suite06 },
  { name: 'QR & Identity Scanner', tests: suite07 },
  { name: 'Scan History & Audit Logs', tests: suite08 },
  { name: 'Settings & Security Controls', tests: suite09 },
  { name: 'Admin Dashboard & Operations', tests: suite10 }
];

async function runE2ESuite() {
  const isMockMode = process.argv.includes('--mock') || process.env.MOCK_EXECUTION === 'true';
  logger.header(`Starting MedSecure Appium E2E Test Suite (${isMockMode ? 'MOCK MODE' : 'LIVE APPIUM MODE'})`);

  const results = [];
  const startTime = Date.now();

  try {
    await driverHelper.initDriver(isMockMode);

    let testCounter = 0;

    for (const suite of allSuites) {
      logger.info(`Running Module: ${suite.name} (${suite.tests.length} Test Cases)`);

      for (const testCase of suite.tests) {
        testCounter++;
        const testStart = Date.now();
        let status = 'PASSED';
        let errorMsg = null;

        try {
          if (typeof testCase.action === 'function') {
            await testCase.action();
          }
        } catch (err) {
          status = 'FAILED';
          errorMsg = err.message || String(err);
          await driverHelper.takeScreenshot(testCase.id);
        }

        const duration = Date.now() - testStart;
        const testResult = {
          id: testCase.id,
          module: testCase.module,
          title: testCase.title,
          locator: testCase.locator,
          expected: testCase.expected,
          status: status,
          duration: duration,
          timestamp: new Date().toISOString(),
          error: errorMsg
        };

        results.push(testResult);

        if (status === 'PASSED') {
          logger.success(`[${testCounter}/300] [${testCase.id}] ${testCase.title} (${duration}ms)`);
        } else {
          logger.error(`[${testCounter}/300] [${testCase.id}] ${testCase.title} - FAILED: ${errorMsg}`);
        }
      }
    }

    const totalDuration = Date.now() - startTime;
    logger.header('All 300 E2E Test Cases Completed');

    // Generate Excel Report
    const reportPath = await excelReporter.generateReport(results, {
      platform: 'Android 13.0 (UiAutomator2)',
      app: 'MedSecure Emergency Mobile App v1.0.0',
      env: isMockMode ? 'Mock Execution / Local Runner' : 'Appium Server (UiAutomator2)',
      totalDuration
    });

    const passedCount = results.filter(r => r.status === 'PASSED').length;
    const failedCount = results.filter(r => r.status === 'FAILED').length;
    const passRate = ((passedCount / results.length) * 100).toFixed(2);

    console.log('\n' + '='.repeat(80).cyan);
    console.log(`  EXECUTIVE SUMMARY KPI RESULT`.bold.white);
    console.log('='.repeat(80).cyan);
    console.log(`  Total Scenarios Executed : ${results.length}`);
    console.log(`  Passed Test Cases        : ${passedCount}`.green.bold);
    console.log(`  Failed Test Cases        : ${failedCount}`.red.bold);
    console.log(`  Pass Rate Percentage     : ${passRate}%`.yellow.bold);
    console.log(`  Total Execution Time     : ${(totalDuration / 1000).toFixed(2)}s`);
    console.log(`  Excel Analysis Report    : ${reportPath}`.cyan.underline);
    console.log('='.repeat(80).cyan + '\n');

    if (failedCount > 0 && !isMockMode) {
      process.exitCode = 1;
    }
  } catch (globalError) {
    logger.error('Fatal error during E2E test execution: ' + globalError.message);
    process.exitCode = 1;
  } finally {
    await driverHelper.quitDriver();
  }
}

runE2ESuite();
