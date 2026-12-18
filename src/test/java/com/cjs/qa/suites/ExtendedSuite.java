package com.cjs.qa.suites;

import org.junit.platform.suite.api.SelectClasses;
import org.junit.platform.suite.api.Suite;

import com.cjs.qa.junit.tests.AdvancedFeaturesTests;
import com.cjs.qa.junit.tests.DataDrivenTests;
import com.cjs.qa.junit.tests.NegativeTests;
import com.cjs.qa.junit.tests.mobile.MobileBrowserTests;
import com.cjs.qa.junit.tests.mobile.ResponsiveDesignTests;

/** Broader coverage; selected by the CI Grid job when {@code test_suite=extended}. */
@Suite
@SelectClasses({
  DataDrivenTests.class,
  NegativeTests.class,
  AdvancedFeaturesTests.class,
  MobileBrowserTests.class,
  ResponsiveDesignTests.class,
})
public class ExtendedSuite {}
