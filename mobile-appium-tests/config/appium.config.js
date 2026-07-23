/**
 * Appium UiAutomator2 Android Driver Configuration
 * MedSecure Mobile Application E2E Test Suite
 */

const path = require('path');

const DEFAULT_APK_PATH = path.resolve(
  __dirname,
  '../../build/app/outputs/flutter-apk/app-debug.apk'
);

module.exports = {
  // Appium Server Connection
  server: {
    host: process.env.APPIUM_HOST || '127.0.0.1',
    port: parseInt(process.env.APPIUM_PORT || '4723', 10),
    path: '/'
  },

  // Desired Capabilities for Android Appium Automation
  capabilities: {
    platformName: 'Android',
    'appium:automationName': 'UiAutomator2',
    'appium:deviceName': process.env.ANDROID_DEVICE_NAME || 'Android Emulator',
    'appium:platformVersion': process.env.ANDROID_PLATFORM_VERSION || '13.0',
    'appium:app': process.env.APK_PATH || DEFAULT_APK_PATH,
    'appium:appPackage': 'com.medsecure.app',
    'appium:appActivity': 'com.medsecure.app.MainActivity',
    'appium:noReset': false,
    'appium:fullReset': false,
    'appium:autoGrantPermissions': true,
    'appium:newCommandTimeout': 300,
    'appium:adbExecTimeout': 60000,
    'appium:uiautomator2ServerInstallTimeout': 60000,
    'appium:ignoreHiddenApiPolicyError': true,
    'appium:ensureWebviewsHavePages': true,
    'appium:nativeWebScreenshot': true
  },

  // Execution Settings
  timeouts: {
    implicit: 10000,
    explicit: 15000,
    pageLoad: 30000
  },

  // Report Settings
  reporting: {
    outputDir: path.resolve(__dirname, '../reports'),
    excelFilename: 'appium_e2e_test_report.xlsx',
    screenshotsDir: path.resolve(__dirname, '../reports/screenshots')
  }
};
