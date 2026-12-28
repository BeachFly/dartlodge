
/**
 * End-to-End: Burma Road manual scoring and completion.
 *
 * The default target sequence is 20, 19, Doubles, 18, 17, Triples, 16, 15,
 * Bull, 14, 13, and 3 in a Bed. Score the target in each round, then advance
 * the solo turn.
 *
 * Serve a sim-enabled web build on :6780 (see docs/E2E_REGRESSION.md).
 */

import { test, expect, Browser, Page } from '@playwright/test';

const BASE_URL = 'http://localhost:6780';
const PIXEL_6A = { viewport: { width: 412, height: 915 } };
const TARGETS = [
  '20', '19', 'DOUBLE', '18', '17', 'TRIPLE', '16', '15', 'BULL', '14', '13',
  '3 IN A BED',
];

async function boot(browser: Browser): Promise<Page> {
  const context = await browser.newContext(PIXEL_6A);
  const page = await context.newPage();
  await page.goto(BASE_URL, { waitUntil: 'domcontentloaded' });
  await page.waitForSelector('flutter-view, flt-glass-pane', { timeout: 60000 });
  await page.evaluate(() =>
    document.querySelector('flt-semantics-placeholder')
      ?.dispatchEvent(new MouseEvent('click', { bubbles: true })));
  await page.waitForFunction(
    // eslint-disable-next-line @typescript-eslint/no-explicit-any
    () => !!(window as any).dartlodgeSim, { timeout: 60000 });
  return page;
}

function winningDartLabel(target: string): string {
  if (target === 'DOUBLE') return 'Double 20 20';
  if (target === 'TRIPLE') return 'Triple 20 20';
  if (target === 'BULL') return 'Single Bull 25 BULL';
  if (target === '3 IN A BED') return 'Single 20 20';
  return `Single ${target} ${target}`;
}

test.describe('Burma Road', { tag: ['@burmaroad'] }, () => {
  test('scores the default sequence through manual entry and completes', async ({
    browser,
  }) => {
    test.setTimeout(240000);
    const page = await boot(browser);
    await page.getByRole('button', { name: /Casual/i }).click();
    await page.getByRole('button', { name: /Select Burma Road/i }).click();
    await expect(page.getByText('No players yet')).toBeVisible();
    const addPlayer = page.getByRole('button', {
      name: 'Add new player',
      exact: true,
    });
    await expect(addPlayer).toBeVisible();
    await addPlayer.click();
    const nameField = page.getByRole('textbox', { name: /Player name/i });
    await expect(nameField).toBeVisible();
    await nameField.fill('Eli');
    await page.getByRole('button', { name: /CREATE PLAYER/i }).click();
    await page.getByRole('button', { name: /START GAME/i }).click();
    await expect(page).toHaveURL(/#\/practice-board\/[^/]+$/);

    for (let i = 0; i < TARGETS.length; i++) {
      const target = TARGETS[i];
      const unusedDarts = page.getByText('dart not thrown', { exact: true });
      await expect(page.getByText(target, { exact: true }).first())
        .toBeVisible({ timeout: 15000 });
      await expect(unusedDarts).toHaveCount(3);
      const miss = page.getByRole('button', { name: 'Miss MISS', exact: true });
      const requiredHits = target === '3 IN A BED' ? 3 : 1;
      for (let dart = 0; dart < requiredHits; dart++) {
        await page.getByRole('button', {
          name: winningDartLabel(target),
          exact: true,
        }).click({ force: true });
        await expect(unusedDarts).toHaveCount(2 - dart);
      }
      for (let dart = requiredHits; dart < 3; dart++) {
        await miss.click({ force: true });
        await expect(unusedDarts).toHaveCount(2 - dart);
      }
      const nextRound = page.getByRole('button', { name: /NEXT ROUND/i });
      await expect(nextRound).toBeEnabled();
      await nextRound.click({ force: true });

      if (i < TARGETS.length - 1) {
        await expect(page.getByText(`Round ${i + 2}/12`))
          .toBeVisible({ timeout: 15000 });
      }
    }

    await expect(page.getByRole('button', { name: /DONE/i }))
      .toBeVisible({ timeout: 15000 });
    await expect(page.getByText('Burma Road').first()).toBeVisible();
    await expect(page.getByText(/Eli/i).first()).toBeVisible();
    await page.context().close();
  });
});
