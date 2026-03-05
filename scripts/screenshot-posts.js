#!/usr/bin/env node
/**
 * Screenshot all individual posts from startup-grid.html at 1080×1350.
 * Usage: node scripts/screenshot-posts.js [html-file]
 * Default: posts/startup-grid.html
 * Output: exports/ directory (created if needed)
 *
 * Requires: npx playwright (auto-installed)
 */

const { chromium } = require('playwright');
const path = require('path');
const fs = require('fs');

const htmlFile = process.argv[2] || 'posts/startup-grid.html';
const outputDir = path.join(process.cwd(), 'exports');
const filePath = path.resolve(htmlFile);

if (!fs.existsSync(filePath)) {
  console.error(`File not found: ${filePath}`);
  process.exit(1);
}

fs.mkdirSync(outputDir, { recursive: true });

(async () => {
  const browser = await chromium.launch();
  const page = await browser.newPage();

  // Load the page with a viewport wide enough for 1080px posts
  await page.setViewportSize({ width: 1200, height: 1600 });
  await page.goto(`file://${filePath}`, { waitUntil: 'networkidle' });

  // Wait for fonts to load
  await page.waitForTimeout(2000);

  // Find all individual posts (the ones inside .singles, with id="post-*")
  const posts = await page.$$('[id^="post-"]');

  if (posts.length === 0) {
    console.log('No posts with id="post-*" found. Looking for .singles .post...');
    const fallback = await page.$$('.singles .post');
    if (fallback.length === 0) {
      console.error('No posts found to screenshot.');
      await browser.close();
      process.exit(1);
    }
  }

  console.log(`Found ${posts.length} posts to screenshot.\n`);

  for (let i = 0; i < posts.length; i++) {
    const postId = await posts[i].getAttribute('id');
    const filename = `${postId || `post-${i + 1}`}.png`;
    const filepath = path.join(outputDir, filename);

    // Scroll into view
    await posts[i].scrollIntoViewIfNeeded();
    await page.waitForTimeout(300);

    // Screenshot at exact element dimensions (1080×1350)
    await posts[i].screenshot({
      path: filepath,
      type: 'png',
    });

    console.log(`  ✓ ${filename} (1080×1350)`);
  }

  // Also screenshot the grid overview
  const grid = await page.$('.grid');
  if (grid) {
    const gridPath = path.join(outputDir, 'grid-overview.png');
    await grid.scrollIntoViewIfNeeded();
    await page.waitForTimeout(300);
    await grid.screenshot({ path: gridPath, type: 'png' });
    console.log(`  ✓ grid-overview.png`);
  }

  await browser.close();
  console.log(`\nDone! ${posts.length + 1} images saved to exports/`);
})();
