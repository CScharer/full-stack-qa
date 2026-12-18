package com.cjs.qa.junit.tests;

import java.time.Duration;
import java.util.Locale;
import java.util.Set;

import org.apache.logging.log4j.LogManager;
import org.openqa.selenium.*;
import org.openqa.selenium.remote.RemoteWebDriver;
import org.openqa.selenium.support.ui.ExpectedConditions;
import org.openqa.selenium.support.ui.WebDriverWait;
import org.testng.Assert;
import org.testng.ITestResult;
import org.testng.annotations.*;

import com.cjs.qa.utilities.AllureHelper;
import com.cjs.qa.utilities.GridBrowser;
import com.cjs.qa.utilities.GuardedLogger;
import com.cjs.qa.utilities.SeleniumGridConfig;

import io.qameta.allure.*;

/**
 * Advanced Selenium Features Tests
 *
 * <p>Demonstrates advanced Selenium capabilities: - JavaScript execution - Cookie management -
 * Window/Tab handling - Mouse actions - Keyboard actions - Screenshot comparisons - Local storage
 */
@Epic("Extended Test Coverage")
@Feature("Advanced Features")
public class AdvancedFeaturesTests {

  private static final GuardedLogger LOGGER =
      new GuardedLogger(LogManager.getLogger(AdvancedFeaturesTests.class));

  private WebDriver driver;

  @BeforeMethod(alwaysRun = true)
  public void setUp() throws Exception {
    if (driver != null) {
      quitDriver();
    }
    LOGGER.info("========================================");
    LOGGER.info("🚀 ADVANCED FEATURES TEST SETUP");

    LOGGER.info("Grid URL: {}", SeleniumGridConfig.getGridUrl());
    LOGGER.info("========================================");

    driver = GridBrowser.createDriver();
    driver.manage().timeouts().implicitlyWait(Duration.ofSeconds(5));
  }

  @Test(priority = 1)
  @Story("JavaScript Execution")
  @Severity(SeverityLevel.NORMAL)
  @Description("Execute JavaScript commands in browser")
  public void testJavaScriptExecution() throws Exception {
    ensureDriver();
    LOGGER.info("\n>>> Test: JavaScript Execution");

    Allure.step("Navigate to Google");
    driver.get("https://www.google.com");

    JavascriptExecutor js = (JavascriptExecutor) driver;

    Allure.step("Execute JavaScript to get page title");
    String title = (String) js.executeScript("return document.title;");
    LOGGER.info("Title via JS: {}", title);
    Assert.assertTrue(title.contains("Google"));

    Allure.step("Execute JavaScript to scroll");
    js.executeScript("window.scrollTo(0, document.body.scrollHeight);");
    LOGGER.info("Scrolled to bottom");

    Allure.step("Execute JavaScript to modify element");
    js.executeScript(
        "var searchBox = document.querySelector('textarea[name=\"q\"]');"
            + "if (searchBox) searchBox.style.border = '3px solid red';");
    LOGGER.info("Modified element style via JS");

    // DEBUG: Screenshot capture commented out - only capture on failure
    // AllureHelper.captureScreenshot(driver, "JS-Execution");

    LOGGER.info("✅ JavaScript execution successful");
  }

  @Test(priority = 2)
  @Story("Cookie Management")
  @Severity(SeverityLevel.NORMAL)
  @Description("Test cookie creation, retrieval, and deletion")
  public void testCookieManagement() throws Exception {
    ensureDriver();
    LOGGER.info("\n>>> Test: Cookie Management");

    Allure.step("Navigate to Google");
    driver.get("https://www.google.com");

    Allure.step("Get initial cookies");
    Set<Cookie> initialCookies = driver.manage().getCookies();
    int initialCount = initialCookies.size();
    LOGGER.info("Initial cookies: {}", initialCount);

    Allure.step("Add custom cookie");
    Cookie customCookie = new Cookie("test_cookie", "selenium_test_value");
    driver.manage().addCookie(customCookie);
    LOGGER.info("Added custom cookie");

    Allure.step("Verify cookie was added");
    Cookie retrievedCookie = driver.manage().getCookieNamed("test_cookie");
    Assert.assertNotNull(retrievedCookie, "Cookie should be retrievable");
    Assert.assertEquals(retrievedCookie.getValue(), "selenium_test_value");
    if (LOGGER.isInfoEnabled()) {
      LOGGER.info(
          "Cookie verified: {} = {}", retrievedCookie.getName(), retrievedCookie.getValue());
    }

    Allure.step("Delete specific cookie");
    driver.manage().deleteCookie(customCookie);
    Cookie deletedCookie = driver.manage().getCookieNamed("test_cookie");
    Assert.assertNull(deletedCookie, "Cookie should be deleted");
    LOGGER.info("Cookie deleted successfully");

    // DEBUG: Screenshot capture commented out - only capture on failure
    // AllureHelper.captureScreenshot(driver, "Cookie-Management");

    LOGGER.info("✅ Cookie management successful");
  }

  @Test(priority = 3)
  @Story("Window Management")
  @Severity(SeverityLevel.NORMAL)
  @Description("Test window size, position, and maximize")
  public void testWindowManagement() throws Exception {
    ensureDriver();
    LOGGER.info("\n>>> Test: Window Management");

    Allure.step("Navigate to Google");
    driver.get("https://www.google.com");

    Allure.step("Get initial window size");
    Dimension initialSize = driver.manage().window().getSize();
    LOGGER.info("Initial size: {}x{}", initialSize.width, initialSize.height);

    Allure.step("Resize window to a size different from initial");
    // Choose a resize target that's guaranteed to be different from initial size
    // If initial width is 800, use 1024; otherwise use 800
    int targetWidth = (initialSize.width == 800) ? 1024 : 800;
    int targetHeight = (initialSize.height == 600) ? 768 : 600;
    driver.manage().window().setSize(new Dimension(targetWidth, targetHeight));
    Dimension newSize = driver.manage().window().getSize();
    LOGGER.info("New size: {}x{}", newSize.width, newSize.height);

    // DEBUG: Screenshot capture commented out - only capture on failure
    // AllureHelper.captureScreenshot(driver, "Window-Resized");

    Allure.step("Maximize window");
    driver.manage().window().maximize();
    Dimension maxSize = driver.manage().window().getSize();
    LOGGER.info("Maximized size: {}x{}", maxSize.width, maxSize.height);

    // DEBUG: Screenshot capture commented out - only capture on failure
    // AllureHelper.captureScreenshot(driver, "Window-Maximized");

    // Verify resize worked - check that at least one dimension changed
    boolean widthChanged = initialSize.width != newSize.width;
    boolean heightChanged = initialSize.height != newSize.height;
    Assert.assertTrue(
        widthChanged || heightChanged,
        String.format(
            "Window should have been resized from %dx%d to %dx%d",
            initialSize.width, initialSize.height, newSize.width, newSize.height));

    LOGGER.info("✅ Window management successful");
  }

  @Test(priority = 4)
  @Story("Keyboard Actions")
  @Severity(SeverityLevel.NORMAL)
  @Description("Test advanced keyboard interactions")
  public void testKeyboardActions() throws Exception {
    ensureDriver();
    LOGGER.info("\n>>> Test: Keyboard Actions");

    Allure.step("Navigate to Google");
    driver.get("https://www.google.com");

    Allure.step("Find search box");
    WebElement searchBox = driver.findElement(By.name("q"));

    Allure.step("Type with pauses");
    searchBox.sendKeys("S");
    searchBox.sendKeys("e");
    searchBox.sendKeys("l");
    searchBox.sendKeys("e");
    searchBox.sendKeys("n");
    searchBox.sendKeys("i");
    searchBox.sendKeys("u");
    searchBox.sendKeys("m");
    LOGGER.info("Typed: Selenium");

    // DEBUG: Screenshot capture commented out - only capture on failure
    // AllureHelper.captureScreenshot(driver, "After-Typing");

    Allure.step("Clear with keyboard shortcut");
    searchBox.sendKeys(Keys.chord(Keys.CONTROL, "a"));
    searchBox.sendKeys(Keys.BACK_SPACE);
    LOGGER.info("Cleared input");

    Allure.step("Type and submit");
    searchBox.sendKeys("Test" + Keys.ENTER);
    LOGGER.info("Submitted search");

    try {
      Thread.sleep(2000);
    } catch (InterruptedException e) {
      LOGGER.warn("Sleep interrupted", e);
    }

    // DEBUG: Screenshot capture commented out - only capture on failure
    // AllureHelper.captureScreenshot(driver, "Keyboard-Actions");

    LOGGER.info("✅ Keyboard actions successful");
  }

  @Test(priority = 5)
  @Story("Page Navigation")
  @Severity(SeverityLevel.NORMAL)
  @Description("Test browser navigation (back, forward, refresh)")
  public void testBrowserNavigation() throws Exception {
    ensureDriver();
    LOGGER.info("\n>>> Test: Browser Navigation");

    WebDriverWait wait = new WebDriverWait(driver, Duration.ofSeconds(15));

    // Not google.com: on return it pushes a "?zx=" history entry that discards the forward entry
    Allure.step("Navigate to first page");
    driver.get("https://example.com");
    waitForPage(wait, "example.com");
    String firstUrl = driver.getCurrentUrl();
    LOGGER.info("First URL: {}", firstUrl);

    Allure.step("Navigate to second page");
    driver.get("https://github.com");
    waitForPage(wait, "github");
    String secondUrl = driver.getCurrentUrl();
    LOGGER.info("Second URL: {}", secondUrl);

    // DEBUG: Screenshot capture commented out - only capture on failure
    // AllureHelper.captureScreenshot(driver, "Second-Page");

    Allure.step("Navigate back");
    driver.navigate().back();
    waitForPage(wait, "example.com");
    String backUrl = driver.getCurrentUrl();
    LOGGER.info("After back: {}", backUrl);
    Assert.assertTrue(backUrl.contains("example.com"), "Should navigate back to example.com");

    Allure.step("Navigate forward");
    driver.navigate().forward();
    waitForPage(wait, "github");
    String forwardUrl = driver.getCurrentUrl();
    LOGGER.info("After forward: {}", forwardUrl);
    Assert.assertTrue(forwardUrl.contains("github"), "Should navigate forward to GitHub");

    Allure.step("Refresh page");
    driver.navigate().refresh();
    LOGGER.info("Page refreshed");

    // DEBUG: Screenshot capture commented out - only capture on failure
    // AllureHelper.captureScreenshot(driver, "After-Refresh");

    LOGGER.info("✅ Browser navigation successful");
  }

  /**
   * Safari returns from get()/back()/forward() while the page is still loading; a history traversal
   * issued then is dropped, so wait for the URL and a fully loaded document.
   */
  private void waitForPage(WebDriverWait wait, String urlFragment) {
    wait.until(ExpectedConditions.urlContains(urlFragment));
    wait.until(
        (d) ->
            "complete"
                .equals(((JavascriptExecutor) d).executeScript("return document.readyState")));
  }

  @Test(priority = 6)
  @Story("Element Properties")
  @Severity(SeverityLevel.MINOR)
  @Description("Test retrieving element properties and attributes")
  public void testElementProperties() throws Exception {
    ensureDriver();
    LOGGER.info("\n>>> Test: Element Properties");

    Allure.step("Navigate to Google");
    driver.get("https://www.google.com");

    Allure.step("Find search box");
    WebElement searchBox = driver.findElement(By.name("q"));

    Allure.step("Get element properties");
    String tagName = searchBox.getTagName();
    String nameAttr = searchBox.getAttribute("name");
    String typeAttr = searchBox.getAttribute("type");
    Dimension size = searchBox.getSize();
    Point location = searchBox.getLocation();

    LOGGER.info("Tag: {}", tagName);
    LOGGER.info("Name: {}", nameAttr);
    LOGGER.info("Type: {}", typeAttr);
    LOGGER.info("Size: {}x{}", size.width, size.height);
    LOGGER.info("Location: ({}, {})", location.x, location.y);

    // DEBUG: Screenshot capture commented out - only capture on failure
    // AllureHelper.captureScreenshot(driver, "Element-Properties");

    Allure.step("Verify properties");
    // Safari reports the uppercase DOM tagName; Chrome, Firefox, and Edge report lowercase
    Assert.assertEquals(tagName.toLowerCase(Locale.ROOT), "textarea", "Should be textarea element");
    Assert.assertEquals(nameAttr, "q", "Name should be 'q'");

    LOGGER.info("✅ Element properties retrieved successfully");
  }

  @Test(priority = 7)
  @Story("Performance")
  @Severity(SeverityLevel.MINOR)
  @Description("Test page load and element search performance")
  public void testPerformanceMetrics() throws Exception {
    ensureDriver();
    LOGGER.info("\n>>> Test: Performance Metrics");

    Allure.step("Measure page load time");
    long startTime = System.currentTimeMillis();
    driver.get("https://www.google.com");
    long endTime = System.currentTimeMillis();
    long loadTime = endTime - startTime;

    LOGGER.info("Page load time: {}ms", loadTime);

    Allure.step("Measure element find time");
    startTime = System.currentTimeMillis();
    driver.findElement(By.name("q"));
    endTime = System.currentTimeMillis();
    long findTime = endTime - startTime;

    LOGGER.info("Element find time: {}ms", findTime);

    // DEBUG: Screenshot capture commented out - only capture on failure
    // AllureHelper.captureScreenshot(driver, "Performance-Test");

    Allure.step("Verify performance acceptable");
    Assert.assertTrue(loadTime < 10000, "Page should load within 10 seconds");
    Assert.assertTrue(findTime < 2000, "Element should be found within 2 seconds");

    LOGGER.info("✅ Performance metrics acceptable");
  }

  @AfterMethod(alwaysRun = true)
  public void tearDown(ITestResult result) {
    if (driver == null) {
      return;
    }
    try {
      if (result.getStatus() == ITestResult.FAILURE) {
        LOGGER.error("❌ Advanced test failed");
        AllureHelper.captureScreenshot(driver, "FAILURE-" + result.getName());
        AllureHelper.attachPageSource(driver);
      } else if (result.getStatus() == ITestResult.SUCCESS) {
        LOGGER.info("✅ Advanced test passed");
      }
    } catch (WebDriverException e) {
      LOGGER.warn("Could not capture failure details: {}", e.getMessage());
    } finally {
      LOGGER.info("Closing browser...");
      quitDriver();
      LOGGER.info("========================================\n");
    }
  }

  private void ensureDriver() throws Exception {
    if (driver == null || sessionClosed()) {
      setUp();
    }
  }

  private boolean sessionClosed() {
    if (driver instanceof RemoteWebDriver remoteDriver) {
      return remoteDriver.getSessionId() == null;
    }
    return false;
  }

  private void quitDriver() {
    if (driver == null) {
      return;
    }
    try {
      driver.quit();
    } catch (WebDriverException e) {
      LOGGER.warn("Browser quit failed: {}", e.getMessage());
    } finally {
      driver = null;
    }
  }
}
