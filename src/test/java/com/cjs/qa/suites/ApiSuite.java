package com.cjs.qa.suites;

import org.junit.platform.suite.api.SelectPackages;
import org.junit.platform.suite.api.Suite;

/**
 * Run by scripts/tests/frameworks/run-api-tests.sh. Needs no browser, Selenium Grid, or Docker, so
 * classes added to this package must not either.
 */
@Suite
@SelectPackages("com.cjs.qa.junit.tests.api")
public class ApiSuite {}
