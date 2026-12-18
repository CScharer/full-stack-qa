package com.cjs.qa.utilities;

import java.net.MalformedURLException;
import java.net.URI;
import java.util.Locale;

import org.apache.logging.log4j.LogManager;
import org.openqa.selenium.MutableCapabilities;
import org.openqa.selenium.chrome.ChromeOptions;
import org.openqa.selenium.edge.EdgeOptions;
import org.openqa.selenium.firefox.FirefoxOptions;
import org.openqa.selenium.remote.RemoteWebDriver;

/**
 * Creates Selenium Grid sessions for the browser selected with {@code -Dbrowser}.
 *
 * <ul>
 *   <li>{@code -Dbrowser}: {@code chrome} (default), {@code firefox}, or {@code edge}. The CI
 *       {@code grid-tests} matrix passes one per job.
 *   <li>{@code -Dheadless}: {@code true} (default) or {@code false}.
 * </ul>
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

  private GridBrowser() {
    // Utility class - do not instantiate
  }

  /**
   * @return the requested browser, lower case: {@code chrome}, {@code firefox}, or {@code edge}
   * @throws IllegalArgumentException if {@code -Dbrowser} names any other browser
   */
  public static String name() {
    String browser =
        System.getProperty(BROWSER_PROPERTY, CHROME).trim().toLowerCase(Locale.ENGLISH);
    if (browser.isEmpty()) {
      return CHROME;
    }
    if (!CHROME.equals(browser) && !FIREFOX.equals(browser) && !EDGE.equals(browser)) {
      throw new IllegalArgumentException(
          "Unsupported -D" + BROWSER_PROPERTY + "=" + browser + " (use chrome, firefox, or edge)");
    }
    return browser;
  }

  /**
   * @return {@code true} unless {@code -Dheadless=false}
   */
  public static boolean isHeadless() {
    return !"false".equalsIgnoreCase(System.getProperty("headless", "true"));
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
    String gridUrl = SeleniumGridConfig.getGridUrl();
    RemoteWebDriver driver = new RemoteWebDriver(URI.create(gridUrl).toURL(), options());
    LOG.info(
        "✅ Grid session: requested {}, got {} {} ({} mode)",
        name(),
        driver.getCapabilities().getBrowserName(),
        driver.getCapabilities().getBrowserVersion(),
        isHeadless() ? "headless" : "headed");
    return driver;
  }
}
