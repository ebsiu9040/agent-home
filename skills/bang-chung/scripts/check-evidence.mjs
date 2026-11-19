#!/usr/bin/env node
// Checks the evidence in a decision Markdown file (skill bang-chung). Node 18+, no dependencies.
//   node check-evidence.mjs <file.md> [--offline]
// - Every image ![..](path) must be a relative path to a file that exists.
// - Every link with a text fragment (#:~:text=) must return HTTP 200, and the page text
//   must contain the fragment's text. --offline skips the network checks.
// Exit 0 when nothing FAILs. WARN lines (text not in the static HTML) need a browser check.
import { readFile, access } from 'node:fs/promises';
import { realpathSync } from 'node:fs';
import path from 'node:path';
import { pathToFileURL } from 'node:url';

// Browser-like headers: some help centers answer 403 to a bare script user agent.
const HEADERS = {
    'user-agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0 Safari/537.36',
    accept: 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
    'accept-language': 'en-US,en;q=0.9',
};

export const normalize = (s) => s
    .replace(/[‘’ʼ]/g, "'")
    .replace(/[“”]/g, '"')
    .replace(/[–—]/g, '-')
    .replace(/ /g, ' ')
    .replace(/\s+/g, ' ')
    .trim()
    .toLowerCase();

const ENTITIES = { amp: '&', lt: '<', gt: '>', quot: '"', apos: "'", nbsp: ' ', rsquo: '’', lsquo: '‘', ldquo: '“', rdquo: '”', ndash: '–', mdash: '—' };

export const htmlToText = (html) => html
    .replace(/<script[\s\S]*?<\/script>/gi, ' ')
    .replace(/<style[\s\S]*?<\/style>/gi, ' ')
    .replace(/<[^>]+>/g, ' ')
    .replace(/&#x([0-9a-f]+);/gi, (_, h) => String.fromCodePoint(parseInt(h, 16)))
    .replace(/&#(\d+);/g, (_, d) => String.fromCodePoint(Number(d)))
    .replace(/&([a-z]+);/gi, (m, n) => ENTITIES[n.toLowerCase()] ?? m);

// "#:~:text=[prefix-,]start[,end][,-suffix]" -> { start, end }
export const parseTextFragment = (url) => {
    const i = url.indexOf('#:~:text=');
    if (i < 0) return null;
    const parts = url.slice(i + 9).split('&')[0].split(',').map((p) => decodeURIComponent(p));
    const core = parts.filter((p, k) => !(k === 0 && p.endsWith('-') && parts.length > 1) && !(k === parts.length - 1 && p.startsWith('-') && parts.length > 1));
    return { start: core[0], end: core.length > 1 ? core[core.length - 1] : null };
};

export const extract = (md) => {
    const images = [...md.matchAll(/!\[[^\]]*\]\(([^)\s]+)(?:\s+"[^"]*")?\)/g)].map((m) => m[1]);
    const links = [...new Set([...md.matchAll(/(?<!!)\[[^\]]*\]\((https?:\/\/[^)\s]+#:~:text=[^)\s]+)\)/g)].map((m) => m[1]))];
    return { images, links };
};

const checkImage = async (src, baseDir) => {
    if (/^(https?:|file:|[a-zA-Z]:[\\/]|\/)/.test(src)) return { kind: 'image', target: src, status: 'FAIL', note: 'not a relative path' };
    try {
        await access(path.resolve(baseDir, decodeURI(src)));
        return { kind: 'image', target: src, status: 'OK' };
    } catch {
        return { kind: 'image', target: src, status: 'FAIL', note: 'file not found' };
    }
};

const checkLink = async (url, fetchImpl, timeoutMs) => {
    const frag = parseTextFragment(url);
    const pageUrl = url.split('#')[0];
    const get = (headers) => fetchImpl(pageUrl, { redirect: 'follow', headers, signal: AbortSignal.timeout(timeoutMs) });
    let res;
    try {
        res = await get(HEADERS);
    } catch {
        // Some sites (otexts.com) close the socket for the full Chrome user agent but answer a short one.
        try {
            res = await get({ ...HEADERS, 'user-agent': 'Mozilla/5.0' });
        } catch (error) {
            return { kind: 'link', target: url, status: 'FAIL', note: 'request failed: ' + error.message };
        }
    }
    if ([401, 403, 429].includes(res.status)) {
        return { kind: 'link', target: url, status: 'WARN', note: 'HTTP ' + res.status + ': the site blocks scripts. Open the link in a browser and confirm the text is highlighted.' };
    }
    if (res.status !== 200) return { kind: 'link', target: url, status: 'FAIL', note: 'HTTP ' + res.status };
    const text = normalize(htmlToText(await res.text()));
    const missing = [frag.start, frag.end].filter(Boolean).filter((t) => !text.includes(normalize(t)));
    if (missing.length === 0) return { kind: 'link', target: url, status: 'OK', note: 'HTTP 200, text found' };
    return { kind: 'link', target: url, status: 'WARN', note: 'HTTP 200, text not in static HTML: "' + missing.join('" / "') + '". Check in a browser (page may render with JavaScript) or fix the quote.' };
};

export const checkMarkdown = async (file, { offline = false, fetchImpl = globalThis.fetch, timeoutMs = 20000, concurrency = 4 } = {}) => {
    const md = await readFile(file, 'utf8');
    const baseDir = path.dirname(path.resolve(file));
    const { images, links } = extract(md);
    const results = [];
    for (const src of images) results.push(await checkImage(src, baseDir));
    if (!offline) {
        const queue = [...links];
        const worker = async () => { while (queue.length) { const u = queue.shift(); results.push(await checkLink(u, fetchImpl, timeoutMs)); } };
        await Promise.all(Array.from({ length: Math.min(concurrency, links.length) }, worker));
    }
    const count = (s) => results.filter((r) => r.status === s).length;
    return { results, images: images.length, links: links.length, ok: count('OK'), warn: count('WARN'), fail: count('FAIL') };
};

const main = async () => {
    const args = process.argv.slice(2);
    const file = args.find((a) => !a.startsWith('--'));
    if (!file) { console.error('usage: node check-evidence.mjs <file.md> [--offline]'); process.exit(2); }
    const r = await checkMarkdown(file, { offline: args.includes('--offline') });
    for (const x of r.results) console.log(x.status.padEnd(4) + ' ' + x.kind.padEnd(5) + ' ' + x.target + (x.note ? '  (' + x.note + ')' : ''));
    console.log('images: ' + r.images + ', text-fragment links: ' + r.links + ' | OK ' + r.ok + ', WARN ' + r.warn + ', FAIL ' + r.fail);
    process.exit(r.fail > 0 ? 1 : 0);
};

// Resolve links first: ~/.claude/skills is a junction into agent-home, and import.meta.url holds the real path.
const isMain = () => { try { return import.meta.url === pathToFileURL(realpathSync(process.argv[1])).href; } catch { return false; } };
if (isMain()) main();
