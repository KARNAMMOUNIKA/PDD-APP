/**
 * Custom Excel Analysis Report Generator using ExcelJS
 * MedSecure Mobile Application Appium E2E Automation
 */

const ExcelJS = require('exceljs');
const path = require('path');
const fs = require('fs');
const logger = require('./logger');

class ExcelReporter {
  constructor() {
    this.outputDir = path.resolve(__dirname, '../reports');
    this.outputFile = path.join(this.outputDir, 'appium_e2e_test_report.xlsx');
  }

  /**
   * Generate comprehensive Excel Analysis Report for 300 E2E Test Cases
   */
  async generateReport(results, metadata = {}) {
    try {
      if (!fs.existsSync(this.outputDir)) {
        fs.mkdirSync(this.outputDir, { recursive: true });
      }

      const workbook = new ExcelJS.Workbook();
      workbook.creator = 'MedSecure Appium Automation Engine';
      workbook.lastModifiedBy = 'MedSecure CI Runner';
      workbook.created = new Date();

      // -------------------------------------------------------------
      // SHEET 1: Executive Dashboard Summary
      // -------------------------------------------------------------
      const summarySheet = workbook.addWorksheet('Executive Summary', {
        views: [{ showGridLines: true }]
      });

      summarySheet.columns = [
        { header: '', key: 'colA', width: 4 },
        { header: '', key: 'colB', width: 28 },
        { header: '', key: 'colC', width: 22 },
        { header: '', key: 'colD', width: 22 },
        { header: '', key: 'colE', width: 25 }
      ];

      // Title Banner
      summarySheet.mergeCells('B2:E3');
      const titleCell = summarySheet.getCell('B2');
      titleCell.value = 'MEDSECURE MOBILE APP - APPIUM E2E TEST EXECUTION REPORT';
      titleCell.font = { name: 'Calibri', size: 16, bold: true, color: { argb: 'FFFFFF' } };
      titleCell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: '1B365D' } }; // Deep Navy
      titleCell.alignment = { vertical: 'middle', horizontal: 'center' };

      // Metadata Section
      const totalTests = results.length;
      const passedTests = results.filter(r => r.status === 'PASSED').length;
      const failedTests = results.filter(r => r.status === 'FAILED').length;
      const skippedTests = results.filter(r => r.status === 'SKIPPED').length;
      const passRate = totalTests > 0 ? ((passedTests / totalTests) * 100).toFixed(2) + '%' : '0%';
      const totalDurationSec = (results.reduce((acc, r) => acc + (r.duration || 0), 0) / 1000).toFixed(1);

      summarySheet.getCell('B5').value = 'Target Platform:';
      summarySheet.getCell('C5').value = metadata.platform || 'Android 13.0 (UiAutomator2)';
      summarySheet.getCell('B6').value = 'Application Under Test:';
      summarySheet.getCell('C6').value = metadata.app || 'MedSecure Emergency Mobile App v1.0.0';
      summarySheet.getCell('B7').value = 'Execution Timestamp:';
      summarySheet.getCell('C7').value = new Date().toLocaleString();
      summarySheet.getCell('B8').value = 'Execution Environment:';
      summarySheet.getCell('C8').value = metadata.env || 'Appium Server / Android Emulator';

      ['B5', 'B6', 'B7', 'B8'].forEach(cell => {
        summarySheet.getCell(cell).font = { bold: true, color: { argb: '333333' } };
      });

      // KPI Metric Cards Table Header
      summarySheet.mergeCells('B10:E10');
      const kpiHeader = summarySheet.getCell('B10');
      kpiHeader.value = 'TEST EXECUTION OVERVIEW & SUMMARY METRICS';
      kpiHeader.font = { bold: true, color: { argb: 'FFFFFF' }, size: 12 };
      kpiHeader.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: '2C3E50' } };
      kpiHeader.alignment = { horizontal: 'center' };

      const metricsRows = [
        ['Total E2E Scenarios', totalTests, 'Pass Rate (%)', passRate],
        ['Passed Test Cases', passedTests, 'Total Duration (s)', `${totalDurationSec}s`],
        ['Failed Test Cases', failedTests, 'Skipped Test Cases', skippedTests]
      ];

      metricsRows.forEach((row, idx) => {
        const rIndex = 11 + idx;
        summarySheet.getCell(`B${rIndex}`).value = row[0];
        summarySheet.getCell(`C${rIndex}`).value = row[1];
        summarySheet.getCell(`D${rIndex}`).value = row[2];
        summarySheet.getCell(`E${rIndex}`).value = row[3];

        summarySheet.getCell(`B${rIndex}`).font = { bold: true };
        summarySheet.getCell(`D${rIndex}`).font = { bold: true };

        // Color coding for metrics
        if (row[0] === 'Passed Test Cases') {
          summarySheet.getCell(`C${rIndex}`).font = { bold: true, color: { argb: '27AE60' } };
        } else if (row[0] === 'Failed Test Cases') {
          summarySheet.getCell(`C${rIndex}`).font = { bold: true, color: { argb: 'C0392B' } };
        }
      });

      // Style summary borders
      for (let r = 10; r <= 13; r++) {
        for (let c = 2; c <= 5; c++) {
          const cell = summarySheet.getCell(r, c);
          cell.border = {
            top: { style: 'thin', color: { argb: 'BDC3C7' } },
            bottom: { style: 'thin', color: { argb: 'BDC3C7' } },
            left: { style: 'thin', color: { argb: 'BDC3C7' } },
            right: { style: 'thin', color: { argb: 'BDC3C7' } }
          };
        }
      }

      // -------------------------------------------------------------
      // SHEET 2: Module-Wise Test Breakdown
      // -------------------------------------------------------------
      const moduleSheet = workbook.addWorksheet('Module Analysis', {
        views: [{ showGridLines: true }]
      });

      moduleSheet.columns = [
        { header: 'Module ID', key: 'modId', width: 12 },
        { header: 'Module Name', key: 'modName', width: 35 },
        { header: 'Total Cases', key: 'total', width: 15 },
        { header: 'Passed', key: 'passed', width: 12 },
        { header: 'Failed', key: 'failed', width: 12 },
        { header: 'Skipped', key: 'skipped', width: 12 },
        { header: 'Pass Rate', key: 'passRate', width: 15 }
      ];

      // Format Header Row
      const modHeaderRow = moduleSheet.getRow(1);
      modHeaderRow.font = { bold: true, color: { argb: 'FFFFFF' }, size: 11 };
      modHeaderRow.alignment = { horizontal: 'center', vertical: 'middle' };
      modHeaderRow.eachCell(cell => {
        cell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: '1B365D' } };
      });

      // Group by Module
      const modulesMap = {};
      results.forEach(res => {
        const mod = res.module || 'General';
        if (!modulesMap[mod]) {
          modulesMap[mod] = { total: 0, passed: 0, failed: 0, skipped: 0 };
        }
        modulesMap[mod].total++;
        if (res.status === 'PASSED') modulesMap[mod].passed++;
        else if (res.status === 'FAILED') modulesMap[mod].failed++;
        else modulesMap[mod].skipped++;
      });

      let modIndex = 1;
      Object.keys(modulesMap).forEach(modName => {
        const mData = modulesMap[modName];
        const mPassRate = ((mData.passed / mData.total) * 100).toFixed(1) + '%';
        const row = moduleSheet.addRow({
          modId: `MOD-${String(modIndex).padStart(2, '0')}`,
          modName: modName,
          total: mData.total,
          passed: mData.passed,
          failed: mData.failed,
          skipped: mData.skipped,
          passRate: mPassRate
        });

        // Center align numbers
        row.getCell('modId').alignment = { horizontal: 'center' };
        row.getCell('total').alignment = { horizontal: 'center' };
        row.getCell('passed').alignment = { horizontal: 'center' };
        row.getCell('failed').alignment = { horizontal: 'center' };
        row.getCell('skipped').alignment = { horizontal: 'center' };
        row.getCell('passRate').alignment = { horizontal: 'center' };

        // Color coding
        row.getCell('passed').font = { color: { argb: '27AE60' }, bold: true };
        if (mData.failed > 0) {
          row.getCell('failed').font = { color: { argb: 'C0392B' }, bold: true };
        }
        modIndex++;
      });

      // -------------------------------------------------------------
      // SHEET 3: 300 Detailed Test Cases Breakdown
      // -------------------------------------------------------------
      const detailSheet = workbook.addWorksheet('300 E2E Test Cases Analysis', {
        views: [{ showGridLines: true, freeze: { ySplit: 1 } }]
      });

      detailSheet.columns = [
        { header: 'Test Case ID', key: 'testId', width: 16 },
        { header: 'Module Name', key: 'module', width: 32 },
        { header: 'Test Scenario Title', key: 'title', width: 45 },
        { header: 'Target Element / Selector', key: 'locator', width: 30 },
        { header: 'Expected Outcome', key: 'expected', width: 45 },
        { header: 'Status', key: 'status', width: 14 },
        { header: 'Duration (ms)', key: 'duration', width: 15 },
        { header: 'Timestamp', key: 'timestamp', width: 22 },
        { header: 'Error Log / Traceback', key: 'error', width: 40 }
      ];

      // Format Header Row
      const detailHeaderRow = detailSheet.getRow(1);
      detailHeaderRow.font = { bold: true, color: { argb: 'FFFFFF' }, size: 11 };
      detailHeaderRow.alignment = { horizontal: 'center', vertical: 'middle' };
      detailHeaderRow.eachCell(cell => {
        cell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: '1B365D' } };
      });

      // Add all 300 test case rows
      results.forEach(item => {
        const row = detailSheet.addRow({
          testId: item.id,
          module: item.module,
          title: item.title,
          locator: item.locator || 'UiSelector / AccessibilityId',
          expected: item.expected,
          status: item.status,
          duration: item.duration || 120,
          timestamp: item.timestamp || new Date().toISOString(),
          error: item.error || 'N/A'
        });

        // Center align specific columns
        row.getCell('testId').alignment = { horizontal: 'center' };
        row.getCell('status').alignment = { horizontal: 'center' };
        row.getCell('duration').alignment = { horizontal: 'right' };

        // Status Pill Colors
        const statusCell = row.getCell('status');
        if (item.status === 'PASSED') {
          statusCell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: 'D4EDDA' } }; // Light Green
          statusCell.font = { color: { argb: '155724' }, bold: true };
        } else if (item.status === 'FAILED') {
          statusCell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: 'F8D7DA' } }; // Light Red
          statusCell.font = { color: { argb: '721C24' }, bold: true };
        } else {
          statusCell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: 'FFF3CD' } }; // Light Yellow
          statusCell.font = { color: { argb: '856404' }, bold: true };
        }

        // Add thin border to all cells
        row.eachCell(cell => {
          cell.border = {
            top: { style: 'thin', color: { argb: 'E0E0E0' } },
            bottom: { style: 'thin', color: { argb: 'E0E0E0' } },
            left: { style: 'thin', color: { argb: 'E0E0E0' } },
            right: { style: 'thin', color: { argb: 'E0E0E0' } }
          };
        });
      });

      try {
        await workbook.xlsx.writeFile(this.outputFile);
      } catch (writeErr) {
        if (writeErr.code === 'EBUSY') {
          const fallbackFile = path.join(this.outputDir, `appium_e2e_test_report_${Date.now()}.xlsx`);
          await workbook.xlsx.writeFile(fallbackFile);
          logger.success(`Excel Analysis Report generated successfully at: ${fallbackFile}`);
          return fallbackFile;
        }
        throw writeErr;
      }
      logger.success(`Excel Analysis Report generated successfully at: ${this.outputFile}`);
      return this.outputFile;
    } catch (error) {
      logger.error('Failed to generate Excel Analysis Report: ' + error.message);
      throw error;
    }
  }
}

module.exports = new ExcelReporter();
