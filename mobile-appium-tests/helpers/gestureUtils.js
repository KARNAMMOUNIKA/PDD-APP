/**
 * Android Touch Gestures Utility for Appium UiAutomator2
 */

const driverHelper = require('./driverHelper');
const logger = require('../utils/logger');

class GestureUtils {
  /**
   * Scroll down on screen
   */
  async scrollDown(distance = 0.5) {
    if (driverHelper.isMockMode) return;
    try {
      const driver = driverHelper.driver;
      const { width, height } = await driver.getWindowSize();
      const startX = Math.floor(width / 2);
      const startY = Math.floor(height * 0.8);
      const endY = Math.floor(height * (0.8 - distance));

      await driver.performActions([
        {
          type: 'pointer',
          id: 'finger1',
          parameters: { pointerType: 'touch' },
          actions: [
            { type: 'pointerMove', duration: 0, x: startX, y: startY },
            { type: 'pointerDown', button: 0 },
            { type: 'pause', duration: 100 },
            { type: 'pointerMove', duration: 500, x: startX, y: endY },
            { type: 'pointerUp', button: 0 }
          ]
        }
      ]);
      await driver.releaseActions();
    } catch (err) {
      logger.warn('Scroll down gesture error: ' + err.message);
    }
  }

  /**
   * Scroll until text is visible
   */
  async scrollToText(text) {
    if (driverHelper.isMockMode) return true;
    try {
      const selector = `android=new UiScrollable(new UiSelector().scrollable(true)).scrollIntoView(new UiSelector().text("${text}"))`;
      const el = await driverHelper.driver.$(selector);
      return await el.isDisplayed();
    } catch (err) {
      logger.warn(`Scroll to text "${text}" failed: ` + err.message);
      return false;
    }
  }

  /**
   * Swipe left (for carousels/tabs)
   */
  async swipeLeft() {
    if (driverHelper.isMockMode) return;
    try {
      const driver = driverHelper.driver;
      const { width, height } = await driver.getWindowSize();
      const startX = Math.floor(width * 0.9);
      const endX = Math.floor(width * 0.1);
      const y = Math.floor(height / 2);

      await driver.performActions([
        {
          type: 'pointer',
          id: 'finger1',
          parameters: { pointerType: 'touch' },
          actions: [
            { type: 'pointerMove', duration: 0, x: startX, y },
            { type: 'pointerDown', button: 0 },
            { type: 'pause', duration: 100 },
            { type: 'pointerMove', duration: 400, x: endX, y },
            { type: 'pointerUp', button: 0 }
          ]
        }
      ]);
      await driver.releaseActions();
    } catch (err) {
      logger.warn('Swipe left gesture error: ' + err.message);
    }
  }

  /**
   * Tap by percentage coordinates
   */
  async tapByPercentage(pctX, pctY) {
    if (driverHelper.isMockMode) return;
    try {
      const driver = driverHelper.driver;
      const { width, height } = await driver.getWindowSize();
      const x = Math.floor(width * (pctX / 100));
      const y = Math.floor(height * (pctY / 100));

      await driver.performActions([
        {
          type: 'pointer',
          id: 'finger1',
          parameters: { pointerType: 'touch' },
          actions: [
            { type: 'pointerMove', duration: 0, x, y },
            { type: 'pointerDown', button: 0 },
            { type: 'pause', duration: 50 },
            { type: 'pointerUp', button: 0 }
          ]
        }
      ]);
      await driver.releaseActions();
    } catch (err) {
      logger.warn('Tap by percentage error: ' + err.message);
    }
  }
}

module.exports = new GestureUtils();
