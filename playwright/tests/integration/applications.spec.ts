import { test, expect, Page } from '@playwright/test';
import { HomePage } from '../pages/HomePage';
import { ApplicationsPage } from '../pages/ApplicationsPage';
import { ApplicationFormPage } from '../pages/ApplicationFormPage';
import { ApplicationDetailPage } from '../pages/ApplicationDetailPage';
import { WizardStep1Page } from '../pages/WizardStep1Page';
import { PlaywrightApiRequestUtility } from '../../helpers/api-utils';

/**
 * Integration tests for Applications CRUD operations
 * Tests the full stack: Frontend + Backend + Database
 *
 * Applications are created through the two-step wizard (Step 1: contact, Step 2: details).
 * Each test creates its own contact and application and deletes them through the API afterwards.
 */
test.describe('Applications Integration Tests', () => {
  let homePage: HomePage;
  let applicationsPage: ApplicationsPage;
  let formPage: ApplicationFormPage;
  let detailPage: ApplicationDetailPage;
  let wizardStep1Page: WizardStep1Page;
  let apiUtils: PlaywrightApiRequestUtility;
  let createdContactIds: number[];
  let createdApplicationIds: number[];

  test.beforeEach(async ({ page, request }) => {
    await page.setViewportSize({ width: 1920, height: 1080 });
    homePage = new HomePage(page);
    applicationsPage = new ApplicationsPage(page);
    formPage = new ApplicationFormPage(page);
    detailPage = new ApplicationDetailPage(page);
    wizardStep1Page = new WizardStep1Page(page);
    apiUtils = new PlaywrightApiRequestUtility(request);
    createdContactIds = [];
    createdApplicationIds = [];
  });

  test.afterEach(async () => {
    // Contacts reference their application, so remove them first
    for (const id of createdContactIds) {
      await apiUtils.deleteEntity('contacts', id);
    }
    for (const id of createdApplicationIds) {
      await apiUtils.deleteEntity('applications', id);
    }
  });

  async function createApplication(
    page: Page,
    data: { position: string; status: string; workSetting: string; location?: string; jobLink?: string }
  ): Promise<number> {
    await applicationsPage.navigate();
    await applicationsPage.clickNewApplication();
    await wizardStep1Page.verifyPageLoaded();

    const unique = Date.now();
    createdContactIds.push(await wizardStep1Page.createContact('Integration', `Contact ${unique}`));
    await wizardStep1Page.clickNext();

    await expect(formPage.title).toContainText('Step 2: Details');
    await formPage.fillForm(data);
    await formPage.submit();

    await expect(page).toHaveURL(/\/applications\/\d+$/);
    const applicationId = parseInt(page.url().match(/\/applications\/(\d+)$/)![1]);
    createdApplicationIds.push(applicationId);
    await expect(detailPage.getTitleLocator(applicationId)).toContainText(data.position);
    return applicationId;
  }

  test('should navigate to applications from home page', async ({ page }) => {
    await homePage.navigate();
    await expect(homePage.title).toContainText('Job Search Application');
    await expect(homePage.applicationsCard).toBeVisible();

    await homePage.clickApplications();
    await expect(page).toHaveURL(/.*\/applications/);
    await expect(applicationsPage.title).toContainText('Applications');
  });

  test('should create a new application', async ({ page }) => {
    const testData = {
      position: `Test Position ${Date.now()}`,
      status: 'Pending',
      workSetting: 'Remote',
      location: 'San Francisco, CA',
      jobLink: 'https://example.com/job/123',
    };

    const applicationId = await createApplication(page, testData);

    await expect(detailPage.getStatusBadge(applicationId)).toHaveText(testData.status);
  });

  test('should view application details', async ({ page }) => {
    const testData = {
      position: `View Test ${Date.now()}`,
      status: 'Interview',
      workSetting: 'Hybrid',
    };

    const applicationId = await createApplication(page, testData);

    await applicationsPage.navigate();
    await applicationsPage.clickApplication(applicationId);
    await expect(page).toHaveURL(new RegExp(`/applications/${applicationId}$`));
    await expect(detailPage.getTitleLocator(applicationId)).toContainText(testData.position);
    await expect(detailPage.getStatusBadge(applicationId)).toHaveText(testData.status);
  });

  test('should edit an existing application', async ({ page }) => {
    const applicationId = await createApplication(page, {
      position: `Edit Test ${Date.now()}`,
      status: 'Pending',
      workSetting: 'Remote',
    });

    await detailPage.clickEdit(applicationId);
    await expect(page).toHaveURL(new RegExp(`/applications/${applicationId}/edit$`));

    const updateData = {
      position: `Updated Position ${Date.now()}`,
      status: 'Interview',
      workSetting: 'Hybrid',
      location: 'New York, NY',
    };
    await formPage.fillEditForm(applicationId, updateData);
    await formPage.submitEdit(applicationId);

    await expect(page).toHaveURL(new RegExp(`/applications/${applicationId}$`));
    await expect(detailPage.getTitleLocator(applicationId)).toContainText(updateData.position);
    await expect(detailPage.getStatusBadge(applicationId)).toHaveText(updateData.status);
  });

  test('should delete an application', async ({ page }) => {
    const applicationId = await createApplication(page, {
      position: `Delete Test ${Date.now()}`,
      status: 'Pending',
      workSetting: 'Remote',
    });

    page.once('dialog', async (dialog) => {
      expect(dialog.type()).toBe('confirm');
      await dialog.accept();
    });
    await detailPage.clickDelete(applicationId);

    await expect(page).toHaveURL(/\/applications$/);
    await expect(applicationsPage.title).toContainText('Applications');
    await expect(applicationsPage.getApplicationRow(applicationId)).toHaveCount(0);
  });

  test('should list applications', async ({ page }) => {
    const applicationId = await createApplication(page, {
      position: `List Test ${Date.now()}`,
      status: 'Pending',
      workSetting: 'Remote',
    });

    await applicationsPage.navigate();
    await expect(applicationsPage.title).toContainText('Applications');
    await expect(applicationsPage.applicationsTable.locator('thead')).toBeVisible();
    await expect(applicationsPage.getApplicationRow(applicationId)).toBeVisible();
  });

  test('should handle empty applications list', async () => {
    await applicationsPage.navigate();
    await expect(applicationsPage.title).toContainText('Applications');

    // Whether or not applications exist, the page shows either the table or the empty state,
    // and the Add button is always available
    await expect(applicationsPage.applicationsTable.or(applicationsPage.emptyState)).toBeVisible();
    await expect(applicationsPage.newApplicationButton).toBeVisible();
  });
});
