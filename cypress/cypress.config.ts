import { defineConfig } from 'cypress'
import { execFileSync } from 'child_process'
import path from 'path'
import { getFrontendUrl } from '../config/port-config'

// Get default frontend URL from centralized config
const getDefaultBaseUrl = (): string => {
  try {
    const env = (process.env.ENVIRONMENT || 'dev').toLowerCase()
    return getFrontendUrl(env)
  } catch (error) {
    // Fallback if config can't be read (shouldn't happen, but safe fallback)
    console.warn('Could not read frontend URL from config, using default:', error)
    return 'http://localhost:3003'
  }
}

export default defineConfig({
  e2e: {
    baseUrl: process.env.BASE_URL || getDefaultBaseUrl(),
    viewportWidth: 1920,
    viewportHeight: 1080,
    video: false,
    screenshotOnRunFailure: true,
    defaultCommandTimeout: 15000,
    requestTimeout: 15000,
    responseTimeout: 15000,
    pageLoadTimeout: 30000,
    /* Retry configuration - global retry for all tests */
    retries: {
      runMode: 1,
      openMode: 0,
    },
    setupNodeEvents(on, config) {
      // implement node event listeners here
      // Allow baseUrl to be overridden by environment variable
      // Standardized to use BASE_URL (consistent with other frameworks)
      if (process.env.BASE_URL) {
        config.baseUrl = process.env.BASE_URL
      }
      
      // Make environment variables available to Cypress tests via Cypress.expose()
      // This is necessary because process.env is not available in the browser context
      config.expose = config.expose || {}
      if (process.env.BACKEND_URL) {
        config.expose.BACKEND_URL = process.env.BACKEND_URL
      }
      if (process.env.ENVIRONMENT) {
        config.expose.ENVIRONMENT = process.env.ENVIRONMENT
      }

      on('task', {
        queryJobSearchSites({ helperScriptPath, environment, includeDeleted }: {
          helperScriptPath: string
          environment: string
          includeDeleted: boolean
        }) {
          const args = [
            path.resolve(config.projectRoot, helperScriptPath),
            'job-search-sites',
            '--environment',
            environment,
          ]
          if (includeDeleted) {
            args.push('--include-deleted')
          }
          const stdout = execFileSync('python3', args, {
            cwd: config.projectRoot,
            encoding: 'utf8',
            stdio: ['ignore', 'pipe', 'pipe'],
          })
          return JSON.parse(stdout)
        },
      })
      
      // Note: Test utilities are now imported directly from lib/test-utils.ts
      // No need for readTestUtilsJson task anymore
      
      // Generate JSON results for Allure conversion
      on('after:run', (results) => {
        // Write results summary to JSON file for Allure conversion
        const fs = require('fs')
        const path = require('path')
        const resultsDir = path.join(__dirname, 'cypress', 'results')
        if (!fs.existsSync(resultsDir)) {
          fs.mkdirSync(resultsDir, { recursive: true })
        }
        const resultsFile = path.join(resultsDir, 'cypress-results.json')
        // Handle both CypressRunResult and CypressFailedRunResult types
        const stats = {
          tests: ('totalTests' in results ? results.totalTests : 0) || 0,
          passes: ('totalPassed' in results ? results.totalPassed : 0) || 0,
          failures: ('totalFailed' in results ? results.totalFailed : 0) || 0,
          pending: ('totalPending' in results ? results.totalPending : 0) || 0,
          duration: ('totalDuration' in results ? results.totalDuration : 0) || 0
        }
        fs.writeFileSync(resultsFile, JSON.stringify({
          stats,
          results: ('runs' in results ? results.runs : []) || []
        }, null, 2))
      })
      
      return config
    },
  },
  component: {
    devServer: {
      framework: 'react',
      bundler: 'webpack',
    },
  },
})

