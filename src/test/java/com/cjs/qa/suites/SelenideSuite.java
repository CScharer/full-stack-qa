package com.cjs.qa.suites;

import org.junit.platform.suite.api.SelectClasses;
import org.junit.platform.suite.api.Suite;

import com.cjs.qa.junit.tests.HomePageTests;

/** Run by the CI Selenide job against the app under test. */
@Suite
@SelectClasses(HomePageTests.class)
public class SelenideSuite {}
