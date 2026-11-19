import test from 'node:test';
import assert from 'node:assert/strict';
import http from 'node:http';
import { mkdtemp, writeFile, mkdir } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { checkMarkdown, parseTextFragment, normalize, htmlToText } from './check-evidence.mjs';

const PAGE = '<html><body><p>Dev stores can&rsquo;t be converted to production stores.</p><script>var x = "hidden text";</script></body></html>';

const withServer = async (fn) => {
    const server = http.createServer((req, res) => {
        if (req.url === '/page') { res.writeHead(200, { 'content-type': 'text/html' }); res.end(PAGE); return; }
        if (req.url === '/blocked') { res.writeHead(403); res.end('no'); return; }
        // Like otexts.com: drop the connection for the full Chrome user agent.
        if (req.url === '/picky') {
            if (/Chrome/.test(req.headers['user-agent'] ?? '')) { req.socket.destroy(); return; }
            res.writeHead(200, { 'content-type': 'text/html' }); res.end(PAGE); return;
        }
        res.writeHead(404); res.end('missing');
    });
    await new Promise((r) => server.listen(0, '127.0.0.1', r));
    try { return await fn('http://127.0.0.1:' + server.address().port); } finally { server.close(); }
};

const makeDoc = async (body) => {
    const dir = await mkdtemp(path.join(tmpdir(), 'check-evidence-'));
    await mkdir(path.join(dir, 'anh'));
    await writeFile(path.join(dir, 'anh', 'ok.png'), 'png');
    const file = path.join(dir, 'README.md');
    await writeFile(file, body);
    return file;
};

test('parseTextFragment reads start, end, prefix and suffix', () => {
    assert.deepEqual(parseTextFragment('https://a.b/c#:~:text=hello%20world'), { start: 'hello world', end: null });
    assert.deepEqual(parseTextFragment('https://a.b/c#:~:text=pre-,start,end,-suf'), { start: 'start', end: 'end' });
    assert.equal(parseTextFragment('https://a.b/c#top'), null);
});

test('normalize makes curly quotes and spaces match', () => {
    assert.equal(normalize(htmlToText('<p>can&rsquo;t&nbsp; be</p>')), normalize("can't be"));
});

test('a correct document passes', async () => {
    await withServer(async (base) => {
        const file = await makeDoc('![a](anh/ok.png)\n[src](' + base + '/page#:~:text=converted%20to%20production%20stores)\n');
        const r = await checkMarkdown(file);
        assert.equal(r.fail, 0);
        assert.equal(r.ok, 2);
    });
});

test('a missing image and a wrong quote are both reported', async () => {
    await withServer(async (base) => {
        const file = await makeDoc('![a](anh/ok.png)\n![b](anh/missing.png)\n[src](' + base + '/page#:~:text=converted%20to%20staging%20stores)\n');
        const r = await checkMarkdown(file);
        assert.equal(r.fail, 1);
        assert.equal(r.warn, 1);
        assert.match(r.results.find((x) => x.target === 'anh/missing.png').note, /not found/);
    });
});

test('text inside <script> does not count as page text', async () => {
    await withServer(async (base) => {
        const file = await makeDoc('[src](' + base + '/page#:~:text=hidden%20text)\n');
        assert.equal((await checkMarkdown(file)).warn, 1);
    });
});

test('404 fails, 403 warns, absolute image path fails', async () => {
    await withServer(async (base) => {
        const file = await makeDoc('![c](C:/x/y.png)\n[a](' + base + '/gone#:~:text=x)\n[b](' + base + '/blocked#:~:text=x)\n');
        const r = await checkMarkdown(file);
        assert.equal(r.fail, 2);
        assert.equal(r.warn, 1);
    });
});

test('a site that drops the Chrome user agent is retried with a short one', async () => {
    await withServer(async (base) => {
        const file = await makeDoc('[src](' + base + '/picky#:~:text=converted%20to%20production%20stores)\n');
        const r = await checkMarkdown(file);
        assert.equal(r.fail, 0);
        assert.equal(r.ok, 1);
    });
});

test('--offline checks only images', async () => {
    const file = await makeDoc('![a](anh/ok.png)\n[src](http://127.0.0.1:9/page#:~:text=x)\n');
    const r = await checkMarkdown(file, { offline: true });
    assert.equal(r.results.length, 1);
    assert.equal(r.fail, 0);
});
