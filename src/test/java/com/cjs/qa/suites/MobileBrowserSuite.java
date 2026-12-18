package com.cjs.qa.suites;

import org.junit.platform.suite.api.SelectClasses;
import org.junit.platform.suite.api.Suite;

import com.cjs.qa.junit.tests.mobile.MobileBrowserTests;

/** Run by the CI Mobile Browser job. */
@Suite
@SelectClasses(MobileBrowserTests.class)
public class MobileBrowserSuite {}
