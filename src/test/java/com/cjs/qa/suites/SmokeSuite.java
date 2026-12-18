package com.cjs.qa.suites;

import org.junit.platform.suite.api.SelectClasses;
import org.junit.platform.suite.api.Suite;

import com.cjs.qa.junit.tests.SecretManagerSmokeTest;
import com.cjs.qa.junit.tests.SmokeTests;
import com.cjs.qa.utilities.PageObjectGeneratorBrowserTest;

/** Critical-path smoke checks run by the CI Smoke and Grid jobs. */
@Suite
@SelectClasses({
  SmokeTests.class,
  SecretManagerSmokeTest.class,
  PageObjectGeneratorBrowserTest.class
})
public class SmokeSuite {}
