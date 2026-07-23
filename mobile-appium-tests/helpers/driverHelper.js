/**
 * Driver Helper for Appium WebdriverIO Sessions & Element Interaction
 */

const { remote } = require('webdriverio');
const config = require('../config/appium.config');
const logger = require('../utils/logger');
const fs = require('fs');
const path = require('path');

class DriverHelper {
  constructor() {
    this.driver = null;
    this.isMockMode = false;
  }

  /**
   * Initialize Appium Driver session
   */
  async initDriver(isMock = false) {
    this.isMockMode = isMock;
    if (this.isMockMode) {
      logger.info('Initializing DriverHelper in MOCK execution mode');
      return true;
    }

    try {
      logger.info('Connecting to Appium Server at ' + config.server.host + ':' + config.server.port);
      this.driver = await remote({
        hostname: config.server.host,
        port: config.server.port,
        path: config.server.path,
        capabilities: config.capabilities
      });

      await this.driver.setTimeout({ implicit: config.timeouts.implicit });
      logger.info('Appium session initialized successfully');
      return true;
    } catch (error) {
      logger.error('Failed to initialize Appium session: ' + error.message);
      throw error;
    }
  }

  /**
   * Quit Appium Driver session
   */
  async quitDriver() {
    if (this.isMockMode || !this.driver) return;
    try {
      await this.driver.deleteSession();
      logger.info('Appium session terminated cleanly');
    } catch (err) {
      logger.warn('Error closing Appium session: ' + err.message);
    } finally {
      this.driver = null;
    }
  }

  /**
   * Find element by Accessibility ID (Flutter Semantics key)
   */
  async findByAccessibilityId(accessibilityId, timeout = config.timeouts.explicit) {
    if (this.isMockMode) return { isDisplayed: async () => true, click: async () => {}, setValue: async () => {} };
    const selector = `~${accessibilityId}`;
    const el = await this.driver.$(selector);
    await el.waitForDisplayed({ timeout });
    return el;
  }

  /**
   * Find element by Android UIAutomator text strategy
   */
  async findByText(text, timeout = config.timeouts.explicit) {
    if (this.isMockMode) return { isDisplayed: async () => true, click: async () => {}, getText: async () => text };
    const selector = `android=new UiSelector().text("${text}")`;
    const el = await this.driver.$(selector);
    await el.waitForDisplayed({ timeout });
    return el;
  }

  /**
   * Find element by XPath
   */
  async findByXPath(xpath, timeout = config.timeouts.explicit) {
    if (this.isMockMode) return { isDisplayed: async () => true, click: async () => {} };
    const el = await this.driver.$(xpath);
    await el.waitForDisplayed({ timeout });
    return el;
  }

  /**
   * Capture screenshot on failure or assertion
   */
  async takeScreenshot(testCaseId) {
    if (this.isMockMode || !this.driver) return null;
    try {
      const dir = config.reporting.screenshotsDir;
      if (!fs.existsSync(dir)) {
        fs.mkdirSync(dir, { recursive: true });
      }
      const filename = `${testCaseId}_${Date.now()}.png`;
      const filepath = path.join(dir, filename);
      await this.driver.saveScreenshot(filepath);
      logger.info(`Screenshot captured: ${filepath}`);
      return filepath;
    } catch (err) {
      logger.error('Failed to capture screenshot: ' + err.message);
      return null;
    }
  }
}

module.exports = new DriverHelper();
