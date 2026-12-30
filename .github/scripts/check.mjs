// Fails if a page in site/ has a script that doesn't parse, or links to a local file that isn't there.
import { readFileSync, readdirSync, existsSync, statSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import vm from 'node:vm';

const root = resolve('site');
const problems = [];
const pages = readdirSync(root, { recursive: true }).filter(f => f.endsWith('.html'));

for (const page of pages) {
  const file = join(root, page);
  const html = readFileSync(file, 'utf8');
  for (const [, attrs, code] of html.matchAll(/<script\b([^>]*)>([\s\S]*?)<\/script>/g)) {
    if (/\b(src|type)\s*=/.test(attrs)) continue;
    try { new vm.Script(code, { filename: page }); }
    catch (e) { problems.push(`${page}: script doesn't parse: ${e.message}`); }
  }
  const markup = html.replace(/<script\b[\s\S]*?<\/script>/g, '');
  for (const [, link] of markup.matchAll(/\b(?:href|src)="([^"]*)"/g)) {
    if (/^([a-z][a-z0-9+.-]*:|\/\/|#)/i.test(link)) continue;
    const path = decodeURIComponent(link.split(/[?#]/)[0]);
    if (path.startsWith('/')) { problems.push(`${page}: "${link}" must be relative, or it breaks in previews`); continue; }
    let target = resolve(dirname(file), path);
    if (existsSync(target) && statSync(target).isDirectory()) target = join(target, 'index.html');
    if (!target.startsWith(root) || !existsSync(target)) problems.push(`${page}: "${link}" goes nowhere`);
  }
}

if (!existsSync(join(root, 'index.html'))) problems.push('site/index.html is missing');
problems.forEach(p => console.error(p));
console.log(`${pages.length} pages checked, ${problems.length} problems`);
process.exit(problems.length ? 1 : 0);
