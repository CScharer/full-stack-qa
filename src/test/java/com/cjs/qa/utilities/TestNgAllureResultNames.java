package com.cjs.qa.utilities;

import java.lang.reflect.Method;
import java.util.Map;
import java.util.Optional;
import java.util.concurrent.ConcurrentHashMap;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

import org.testng.annotations.Test;

import io.qameta.allure.listener.TestLifecycleListener;
import io.qameta.allure.model.Label;
import io.qameta.allure.model.Parameter;
import io.qameta.allure.model.TestResult;
import io.qameta.allure.util.ResultsUtils;

/**
 * Gives TestNG results readable Allure names when TestNG runs on the JUnit Platform.
 *
 * <p>allure-junit-platform names each TestNG invocation after its engine display name ({@code [0]},
 * or {@code [1] alpha, 1} for a data-provider row), gives every invocation (retries included) its
 * own historyId, and uses the class name as the suite. This listener:
 *
 * <ul>
 *   <li>names the result after the {@code @Test(description)} or the method, plus any data-provider
 *       arguments (also recorded as an {@code Arguments} parameter);
 *   <li>derives historyId from class, method, and arguments, so a retry groups with the attempt it
 *       retried while each data-provider row stays a separate test;
 *   <li>turns the class-name suite into words ({@code MobileBrowserTests} becomes {@code Mobile
 *       Browser Tests}).
 * </ul>
 *
 * <p>Registered in {@code META-INF/services/io.qameta.allure.listener.TestLifecycleListener}.
 */
public class TestNgAllureResultNames implements TestLifecycleListener {

  private static final String TESTNG_ENGINE = "[engine:testng]";
  private static final Pattern INVOCATION = Pattern.compile("^\\[\\d+\\](?: (.*))?$");
  private static final Pattern CAMEL_BOUNDARY =
      Pattern.compile("(?<=[a-z0-9])(?=[A-Z])|(?<=[A-Z])(?=[A-Z][a-z])");
  private static final Map<String, Optional<String>> DESCRIPTIONS = new ConcurrentHashMap<>();

  @Override
  public void beforeTestWrite(TestResult result) {
    String uniqueId = label(result, "junit.platform.uniqueid");
    String className = label(result, "testClass");
    String methodName = label(result, "testMethod");
    if (uniqueId == null
        || !uniqueId.startsWith(TESTNG_ENGINE)
        || className == null
        || methodName == null
        || result.getName() == null) {
      return;
    }
    Matcher invocation = INVOCATION.matcher(result.getName());
    if (!invocation.matches()) {
      return;
    }
    String args = invocation.group(1) == null ? "" : invocation.group(1);
    String baseName = description(className, methodName).orElse(methodName);
    result.setName(args.isEmpty() ? baseName : baseName + " (" + args + ")");
    if (!args.isEmpty()) {
      result.getParameters().add(new Parameter().setName("Arguments").setValue(args));
    }

    String identity = ResultsUtils.md5(className + "." + methodName + "(" + args + ")");
    result.setHistoryId(identity);
    result.setTestCaseId(identity);

    for (Label label : result.getLabels()) {
      if (ResultsUtils.SUITE_LABEL_NAME.equals(label.getName())
          && className.equals(label.getValue())) {
        label.setValue(words(className.substring(className.lastIndexOf('.') + 1)));
      }
    }
  }

  private static String label(TestResult result, String name) {
    return result.getLabels().stream()
        .filter((label) -> name.equals(label.getName()))
        .map(Label::getValue)
        .findFirst()
        .orElse(null);
  }

  private static Optional<String> description(String className, String methodName) {
    return DESCRIPTIONS.computeIfAbsent(
        className + "#" + methodName,
        (key) -> {
          try {
            Class<?> testClass =
                Class.forName(className, false, Thread.currentThread().getContextClassLoader());
            for (Method method : testClass.getMethods()) {
              Test test = method.getAnnotation(Test.class);
              if (method.getName().equals(methodName)
                  && test != null
                  && !test.description().isBlank()) {
                return Optional.of(test.description());
              }
            }
          } catch (ClassNotFoundException | LinkageError ignored) {
            // Fall back to the method name.
          }
          return Optional.empty();
        });
  }

  private static String words(String simpleClassName) {
    return CAMEL_BOUNDARY.matcher(simpleClassName).replaceAll(" ");
  }
}
