package com.cjs.qa.suites;

import org.junit.platform.suite.api.SelectClasses;
import org.junit.platform.suite.api.Suite;

import com.cjs.qa.junit.tests.EnhancedGridTests;
import com.cjs.qa.junit.tests.SimpleGridTest;

/** Selenium Grid checks; the browser comes from {@code -Dbrowser} (default chrome). */
@Suite
@SelectClasses({EnhancedGridTests.class, SimpleGridTest.class})
public class GridSuite {}
