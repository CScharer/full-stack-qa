package com.cjs.qa.suites;

import org.junit.platform.suite.api.SelectClasses;
import org.junit.platform.suite.api.Suite;

import com.cjs.qa.junit.tests.mobile.MobileBrowserTests;
import com.cjs.qa.junit.tests.mobile.ResponsiveDesignTests;

/** Mobile emulation plus responsive layout checks. */
@Suite
@SelectClasses({MobileBrowserTests.class, ResponsiveDesignTests.class})
public class MobileSuite {}
