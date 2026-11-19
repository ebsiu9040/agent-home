# Gotchas

- **Quote wording drifts.** The page may use `’` where your note has `'`, or summaries may reword the text. Normalize quotes before you search. Always copy the page's exact sentence into the record.
- **Text fragments.** Encode `-`, `,` and `&` inside `#:~:text=` (`%2D`, `%2C`, `%26`). A short and distinctive phrase is more reliable than a long sentence. Avoid apostrophes in the fragment.
- **Sites that block scripts.** Some help centers answer 403 to a bare script request. `check-evidence.mjs` sends browser-like headers. A WARN that remains means you confirm the link in a browser.
- **JavaScript-rendered pages.** The quote may be missing from the static HTML. The checker reports WARN. Confirm the quote in a browser.
- **Screenshot timeouts.** Fonts and animations can stall a screenshot. Use a 30 s timeout and disable animations.
- **`file://` is blocked** in automated browsers. Serve the folder with `python -m http.server <port> --bind 127.0.0.1 --directory <dir>`, and stop the server when you are done.
- **Images and `.gitignore`.** Many repos ignore `*.png`. Check with `git check-ignore -v <image>`. If an image is ignored, tell the user that committing it needs `git add -f`. Keep images in `anh/` next to the record, never in a scratch folder.
- **AI answers vary.** Two runs of the same question can give different numbers or advice. Report both runs, and the difference between them.
- **Source rule and own choice.** Write which numbers the source requires, and which you chose (with the reason). Mixing them up is the most common error in a record.
- **Personal data.** Screenshots can show account names, emails or store data. Crop or pick a view without them.
