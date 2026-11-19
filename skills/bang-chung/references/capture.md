# Capturing marked screenshots

Any browser tool works if it can run JavaScript in the page and save a screenshot. Use a persistent, logged-in profile for pages behind a login, and let the user sign in themselves.

## In-page script

Run this in the page with the quote as the argument. It returns `mark` when it wrapped the exact text, `element` when it outlined the smallest element that contains the text, or `not-found`.

```js
(q) => {
  const norm = (t) => t.replace(/[\u2018\u2019]/g, "'").replace(/\s+/g, ' ');
  const walker = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT);
  for (let n; (n = walker.nextNode()); ) {
    const i = norm(n.textContent).indexOf(q);
    if (i >= 0 && n.textContent.length === norm(n.textContent).length) {
      const r = document.createRange(); r.setStart(n, i); r.setEnd(n, i + q.length);
      const m = document.createElement('mark');
      m.style.cssText = 'background:#ffe066;outline:3px solid #e00;outline-offset:3px;';
      r.surroundContents(m); m.scrollIntoView({ block: 'center' }); return 'mark';
    }
  }
  const el = [...document.querySelectorAll('p,li,td,div,span,h1,h2,h3')]
    .filter((e) => norm(e.innerText || '').includes(q))
    .sort((a, b) => a.innerText.length - b.innerText.length)[0];
  if (!el) return 'not-found';
  el.style.cssText += ';background:#ffe066;outline:3px solid #e00;outline-offset:3px;';
  el.scrollIntoView({ block: 'center' }); return 'element';
}
```

On `not-found`, search the page text for a distinctive word from the quote. Copy the page's exact wording into the record.

## Per tool

- **Claude Code**: `playwright-cli`.
  - Open with `playwright-cli -s=<name> open <url> --headed --persistent --browser=chrome`. The profile keeps the login for the next run.
  - Run the script with `playwright-cli -s=<name> run-code "async page => { const r = await page.goto(url); ...; await page.evaluate(script, quote); await page.screenshot({ path, timeout: 30000 }); }"`.
  - Pass absolute paths. The CLI's working directory can differ from yours.
- **Codex**: use the built-in browser. Run the script in the page, then save the screenshot into `anh/`. If the built-in browser cannot save files, use Playwright from the shell as above.
- **Antigravity**: ask the browser agent to open the URL, run the script, and save a screenshot to the absolute path of `anh/<id>.png`.

## AI and chat answers

- Ask each question twice, in a new chat each time.
- Save the verbatim text to `du-lieu/`.
- Reopen the conversation from the chat history to take the marked screenshot. This avoids a third, different answer.
- Mark the sentences the record uses, and capture the whole answer: resize the window taller, or take one image per part.
