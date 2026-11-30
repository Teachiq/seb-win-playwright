import { chromium, expect, test } from '@playwright/test';

const port = process.env.SEB_REMOTE_DEBUGGING_PORT ?? '9222';

test('the Playwright build of SEB opens its start URL', async () => {
  const browser = await chromium.connectOverCDP(`http://127.0.0.1:${port}`);
  const page = browser.contexts()[0].pages()[0];

  await expect(page).toHaveURL(/^https:\/\/example\.com\//);
  expect(await page.evaluate(() => navigator.userAgent)).toMatch(/ SEB\/\S+-playwright /);
});
