#!/usr/bin/env node
/**
 * Replace all template step bodies (TODO-only) with throw new Error('Not yet implemented').
 * Goal: 0 undefined steps, all scenarios fail with "Not yet implemented".
 *
 * Usage: node scripts/batch-implement-red-light.js
 */

const fs = require('fs');
const path = require('path');

const STEPS_DIR = path.join(__dirname, '../specs/features/steps/system-actor');
const STUB_BODY = "  throw new Error('Not yet implemented');\n";

function isTemplateFile(content) {
  return (
    content.includes('TODO:') &&
    (content.includes('TODO.*Handler') ||
      content.includes('TODO: [事件風暴部位') ||
      content.includes('TODO: 參考') ||
      content.includes('TODO: 從 this.lastResult')) &&
    !content.includes("throw new Error('Not yet implemented')") &&
    !content.includes('this.prisma.') &&
    !content.includes('this.services.') &&
    !content.includes('this.lastResult =') &&
    !content.includes('this.lastError =')
  );
}

function replaceTemplateBody(content) {
  // Match: { followed by /** ... */ and closing }
  const todoBlockRe = /\{\s*\/\*\*[\s\S]*?\*\/\s*\}/;
  if (todoBlockRe.test(content)) {
    return content.replace(todoBlockRe, '{\n' + STUB_BODY + '  }');
  }
  return null;
}

function walk(dir, callback) {
  const entries = fs.readdirSync(dir, { withFileTypes: true });
  for (const e of entries) {
    const full = path.join(dir, e.name);
    if (e.isDirectory()) {
      walk(full, callback);
    } else if (e.name.endsWith('.ts')) {
      callback(full);
    }
  }
}

let updated = 0;
let skipped = 0;

walk(STEPS_DIR, (filePath) => {
  const content = fs.readFileSync(filePath, 'utf8');
  if (!isTemplateFile(content)) {
    skipped++;
    return;
  }
  const newContent = replaceTemplateBody(content);
  if (newContent) {
    fs.writeFileSync(filePath, newContent);
    updated++;
  } else {
    skipped++;
  }
});

console.log(`Updated: ${updated}, Skipped: ${skipped}`);
