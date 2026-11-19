---
name: bang-chung
description: Write a decision record in Markdown where every claim carries checkable evidence (a link that jumps to the quoted sentence, a marked screenshot, why this option and not the others, the trade-off). Use when the user asks to present or justify decisions with evidence ("trình bày quyết định", "bằng chứng cho mỗi quyết định"), or to compare options against sources.
---

# Decision record with evidence

The output is one folder the user opens to see every decision and its proof:

- `README.md`: the record, written in the user's language from [references/template.md](references/template.md).
- `anh/`: marked screenshots, linked with relative paths.
- `du-lieu/`: raw material (CSV, verbatim AI answers, measurement scripts).

Put the folder next to the project's other docs. Read [references/gotchas.md](references/gotchas.md) before step 3.

## Steps

1. **Frame.** Write down each decision, its options (at least two), and one set of criteria applied to every option. Done when each decision has a comparison table whose rows are the same criteria for every option.

2. **Collect raw evidence** for every cell of every table, from the primary source, never from memory or a summary:
   - Web page: URL, a verbatim quote of one or two sentences, the date read.
   - Code: `file:line`, found by search and confirmed by reading the lines.
   - Measurement or AI answer that can vary: run it at least twice (an AI question in a fresh chat each time) and keep every run's value.
   - Say which part is the source's rule and which part is our own choice.
   - A claim with no source stays in the record as "not verified" (in the user's language).

   Done when every table cell points to one evidence item.

3. **Capture marked screenshots.** For each web quote, open the page, wrap the quote in `<mark>` with a red outline, scroll it into view and save `anh/<id>.png`. For an AI or chat answer, capture the whole answer and mark the sentences you use. Record the HTTP status and whether the quote was found on the page. Per-tool commands and the in-page script: [references/capture.md](references/capture.md).

4. **Write the record** from the template. Each evidence item carries:
   - a link with a text fragment (`#:~:text=`);
   - the quote;
   - one line on what it proves;
   - its image.

   Each decision carries six parts: context, comparison, choice, why not the others, trade-off, evidence.

5. **Check.**
   - Run `node scripts/check-evidence.mjs <path-to-README.md>` from this skill's folder. It checks that every image exists at a relative path, and that every text-fragment link answers HTTP 200 with the quote in the page.
   - Done when it reports FAIL 0. Fix each WARN, or open that link in a browser, confirm the quote is highlighted, and list it in the report.
   - Then render the Markdown to HTML, serve it over a local HTTP server, and confirm that every `<img>` has `naturalWidth > 0`.

6. **Report.** Put the result first. Then list each check with its counts. Mark anything not run as NOT_RUN and give the reason.
