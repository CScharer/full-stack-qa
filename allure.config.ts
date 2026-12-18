// Allure3 Configuration File (TypeScript)
// This configuration enables history tracking for Allure reports
// See: https://allurereport.org/docs/v3/configure/
//
// Note: historyPath should point to the history.jsonl file (not directory)
// Since we pass 'allure-results-combined' as the results directory, historyPath should be './history/history.jsonl'
//
// CI installs Allure 3 globally. Dynamic configs that import from 'allure' require a
// local package install, so this file exports the config object directly.

export default {
  // Path to the history file (relative to results directory)
  // History file will be read from and written to this location
  // This path is relative to the results directory (allure-results-combined)
  historyPath: "./history/history.jsonl",
  
  // Append new history entries to existing history (true) or replace (false)
  // Setting to true ensures history accumulates across multiple runs
  appendHistory: true,

  // Group the tree by suite labels. Without this, Allure 3 builds the tree from each result's
  // titlePath, which Allure Java 3.x sets to package/class/method, so every Java suite (Smoke,
  // Grid, Selenide, ...) lands under "com > cjs > qa" instead of its own suite.
  plugins: {
    awesome: {
      options: {
        groupBy: ["parentSuite", "suite", "subSuite"]
      }
    }
  }
};
