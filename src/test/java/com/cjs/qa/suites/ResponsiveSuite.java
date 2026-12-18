package com.cjs.qa.suites;

import org.junit.platform.suite.api.SelectClasses;
import org.junit.platform.suite.api.Suite;

import com.cjs.qa.junit.tests.mobile.ResponsiveDesignTests;

/** Run by the CI Responsive Design job. */
@Suite
@SelectClasses(ResponsiveDesignTests.class)
public class ResponsiveSuite {}
