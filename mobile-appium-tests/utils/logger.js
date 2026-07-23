/**
 * Logger Utility for Appium Test Automation Suite
 */

const colors = require('colors');

class Logger {
  getTimestamp() {
    return new Date().toISOString();
  }

  info(msg) {
    console.log(`[${this.getTimestamp()}] [INFO] ${msg}`.cyan);
  }

  success(msg) {
    console.log(`[${this.getTimestamp()}] [PASS] ${msg}`.green.bold);
  }

  warn(msg) {
    console.log(`[${this.getTimestamp()}] [WARN] ${msg}`.yellow);
  }

  error(msg) {
    console.log(`[${this.getTimestamp()}] [FAIL] ${msg}`.red.bold);
  }

  header(title) {
    console.log('\n' + '='.repeat(80).blue);
    console.log(`  ${title.toUpperCase()}`.bold.white);
    console.log('='.repeat(80).blue + '\n');
  }
}

module.exports = new Logger();
