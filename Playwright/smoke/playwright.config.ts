import { defineConfig } from '@playwright/test';

// SEB owns the browser, so every test shares its one context and runs serially.
export default defineConfig({
  testDir: '.',
  timeout: 60_000,
  workers: 1,
  reporter: 'list',
});
