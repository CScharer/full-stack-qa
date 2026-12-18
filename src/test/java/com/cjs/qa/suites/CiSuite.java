package com.cjs.qa.suites;

import org.junit.platform.suite.api.SelectClasses;
import org.junit.platform.suite.api.Suite;

import com.cjs.qa.junit.tests.EnhancedGridTests;
import com.cjs.qa.junit.tests.SimpleGridTest;

/** Selected by the CI Grid job when {@code test_suite=ci}. */
@Suite
@SelectClasses({SimpleGridTest.class, EnhancedGridTests.class})
public class CiSuite {}
