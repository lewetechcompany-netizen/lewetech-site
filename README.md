# lewetech-site

The website for Lewe Tech Oy, live at https://lewetech.info (GitHub Pages).

| File | What it is |
|---|---|
| `index.html` | Lewe Tech home page: Elevon, HappyHuman and Friendspin |
| `elevon.html` | Elevon page with every feature, all workouts, workout search, Premium and the privacy policy (Google Play links to `elevon.html#privacy`) |
| `friendspin.html` | Friendspin page (in Finnish, with an English summary) |
| `happyhuman.html` | Redirects to https://happyhuman.info |
| `llms.txt`, `llms-full.txt` | Plain-text facts for AI assistants (ChatGPT, Claude, Perplexity and others) |
| `robots.txt`, `sitemap.xml` | For search engines and AI crawlers |

## Updating Elevon workouts or Friendspin details

`elevon.html`, `friendspin.html` and `llms-full.txt` are generated. Edit the files in `_build/`, then run:

```powershell
powershell -ExecutionPolicy Bypass -File _build\build.ps1
```

- `_build/workouts.json`: Elevon's ready-made workouts (names, levels, days, exercises)
- `_build/elevon.template.html`, `_build/elevon-privacy.html`: Elevon page and privacy policy
- `_build/friendspin.template.html`, `_build/friendspin-data.json`: Friendspin page, interests and areas
- FAQ texts are in `_build/build.ps1`

GitHub Pages does not publish the `_build/` folder.
