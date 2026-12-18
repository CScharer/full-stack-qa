import { test, expect } from '@playwright/test';
import { HomePage } from '../pages/HomePage';
import { CompaniesPage } from '../pages/CompaniesPage';

/**
 * Integration tests for Companies
 * Tests basic navigation and page loading against the running frontend and backend
 */
test.describe('Companies Integration Tests', () => {
  test.beforeEach(async ({ page }) => {
    await page.setViewportSize({ width: 1920, height: 1080 });
  });

  test('should navigate to companies from home page', async ({ page }) => {
    const homePage = new HomePage(page);
    const companiesPage = new CompaniesPage(page);

    await homePage.navigate();
    await expect(homePage.title).toContainText('Job Search Application');
    await expect(homePage.companiesCard).toBeVisible();

    await homePage.clickCompanies();
    await expect(page).toHaveURL(/.*\/companies/);
    await expect(companiesPage.title).toContainText('Companies');
  });

  test('should load companies list page', async ({ page }) => {
    const companiesPage = new CompaniesPage(page);

    await companiesPage.navigate();
    await expect(companiesPage.title).toContainText('Companies');
    await expect(companiesPage.companiesTable.or(companiesPage.emptyState)).toBeVisible();
  });
});
