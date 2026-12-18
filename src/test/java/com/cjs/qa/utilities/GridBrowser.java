package com.cjs.qa.utilities;

import java.net.MalformedURLException;
import java.net.URI;
import java.net.URL;
import java.util.Locale;

import org.apache.logging.log4j.LogManager;
import org.openqa.selenium.MutableCapabilities;
import org.openqa.selenium.SessionNotCreatedException;
import org.openqa.selenium.chrome.ChromeOptions;
import org.openqa.selenium.edge.EdgeOptions;
import org.openqa.selenium.firefox.FirefoxOptions;
import org.openqa.selenium.remote.RemoteWebDriver;
import org.openqa.selenium.safari.SafariOptions;

/**
 * Creates Selenium Grid sessions for the browser selected with {@code -Dbrowser}.
 *
 * <ul>
 *   <li>{@code -Dbrowser}: {@code chrome} (default), {@code firefox}, {@code edge}, or {@code
 *       safari}. The CI {@code grid-tests} matrix passes one per job; Safari runs in its own macOS
 *       job.
 *   <li>{@code -Dheadless}: {@code true} (default) or {@code false}. Safari has no headless mode
 *       and always opens a window.
 * </ul>
 *
 * <p>Safari only runs on macOS through {@code safaridriver}, one session at a time; see {@code
 * scripts/services/start-safari-node.sh}.
 *
 * <p>An unknown browser name fails instead of falling back to Chrome, so a typo cannot make a
 * Firefox or Edge job silently run Chrome.
 */
public final class GridBrowser {

  private static final GuardedLogger LOG =
      new GuardedLogger(LogManager.getLogger(GridBrowser.class));

  public static final String BROWSER_PROPERTY = "browser";
  public static final String CHROME = "chrome";
  public static final String FIREFOX = "firefox";
  public static final String EDGE = "edge";
  public static final String SAFARI = "safari";

  // safaridriver can refuse a new session for a few seconds after the previous one quits
  private static final int SAFARI_SESSION_ATTEMPTS = 3;
  private static final long SAFARI_RETRY_DELAY_MS = 3000;

  private GridBrowser() {
    // Utility class - do not instantiate
  }

  /**
   * @return the requested browser, lower case: {@code chrome}, {@code firefox}, {@code edge}, or
   *     {@code safari}
   * @throws IllegalArgumentException if {@code -Dbrowser} names any other browser
   */
  public static String name() {
    String browser =
        System.getProperty(BROWSER_PROPERTY, CHROME).trim().toLowerCase(Locale.ENGLISH);
    if (browser.isEmpty()) {
      return CHROME;
    }
    if (!CHROME.equals(browser)
        && !FIREFOX.equals(browser)
        && !EDGE.equals(browser)
        && !SAFARI.equals(browser)) {
      throw new IllegalArgumentException(
          "Unsupported -D"
              + BROWSER_PROPERTY
              + "="
              + browser
              + " (use chrome, firefox, edge, or safari)");
    }
    return browser;
  }

  /**
   * @return {@code true} unless {@code -Dheadless=false}; always {@code false} for Safari
   */
  public static boolean isHeadless() {
    return !SAFARI.equals(name())
        && !"false".equalsIgnoreCase(System.getProperty("headless", "true"));
  }

  /**
   * @return Grid options for {@link #name()}, honoring {@link #isHeadless()}
   */
  public static MutableCapabilities options() {
    boolean headless = isHeadless();
    switch (name()) {
      case FIREFOX:
        FirefoxOptions firefox = new FirefoxOptions();
        if (headless) {
          firefox.addArguments("-headless");
        }
        return firefox;
      case EDGE:
        EdgeOptions edge = new EdgeOptions();
        if (headless) {
          edge.addArguments("--headless");
        }
        edge.addArguments("--no-sandbox", "--disable-dev-shm-usage", "--disable-gpu");
        return edge;
      case SAFARI:
        return new SafariOptions();
      default:
        ChromeOptions chrome = new ChromeOptions();
        if (headless) {
          chrome.addArguments("--headless");
        }
        chrome.addArguments("--no-sandbox", "--disable-dev-shm-usage", "--disable-gpu");
        return chrome;
    }
  }

  /**
   * Starts a session on the Grid from {@link SeleniumGridConfig#getGridUrl()} and logs the browser
   * and version the Grid actually provided.
   */
  public static RemoteWebDriver createDriver() throws MalformedURLException {
    URL gridUrl = URI.create(SeleniumGridConfig.getGridUrl()).toURL();
    RemoteWebDriver driver = startSession(gridUrl);
    LOG.info(
        "✅ Grid session: requested {}, got {} {} ({} mode)",
        name(),
        driver.getCapabilities().getBrowserName(),
        driver.getCapabilities().getBrowserVersion(),
        isHeadless() ? "headless" : "headed");
    return driver;
  }

  private static RemoteWebDriver startSession(URL gridUrl) {
    int attempts = SAFARI.equals(name()) ? SAFARI_SESSION_ATTEMPTS : 1;
    for (int attempt = 1; ; attempt++) {
      try {
        return new RemoteWebDriver(gridUrl, options());
      } catch (SessionNotCreatedException e) {
        if (attempt >= attempts) {
          throw e;
        }
        LOG.warn(
            "⚠️  Safari session not created (attempt {}/{}); retrying in {} ms",
            attempt,
            attempts,
            SAFARI_RETRY_DELAY_MS);
      }
      waitBeforeRetry();
    }
  }

  private static void waitBeforeRetry() {
    try {
      Thread.sleep(SAFARI_RETRY_DELAY_MS);
    } catch (InterruptedException e) {
      Thread.currentThread().interrupt();
      throw new IllegalStateException("Interrupted while waiting to retry the Safari session", e);
    }
  }
}
