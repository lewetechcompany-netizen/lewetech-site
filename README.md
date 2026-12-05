# lewetech-site

The website for Lewe Tech Oy, live at https://lewetech.info (GitHub Pages).

| File | What it is |
|---|---|
| `index.html` | Lewe Tech home page: Elevon, HappyHuman and Friendspin |
| `elevon.html` | Elevon page with every feature, all workouts, workout search, Premium and the privacy policy (Google Play links to `elevon.html#privacy`) |
| `friendspin.html` | Friendspin page (in Finnish, with an English summary) |
| `friendspin-privacy.html` | Friendspin privacy policy (Finnish and English); account deletion at `#poista-tili` |
| `happyhuman.html` | Redirects to https://happyhuman.info |
| `llms.txt`, `llms-full.txt` | Plain-text facts for AI assistants (ChatGPT, Claude, Perplexity and others) |
| `robots.txt`, `sitemap.xml` | For search engines and AI crawlers |

## Updating Elevon workouts or Friendspin details

`elevon.html`, `friendspin.html` and `llms-full.txt` are generated. Edit the files in `_build/`, then run:

```powershell
powershell -ExecutionPolicy Bypass -File _build\import-firestore.ps1
powershell -ExecutionPolicy Bypass -File _build\build.ps1
```

`import-firestore.ps1` fetches every ready-made workout from the Elevon app's Firestore into `_build/workouts.json`. You only need it when the app's workouts change.

- `_build/workouts.json`: Elevon's ready-made workouts (names, levels, days, exercises)
- `_build/categories.json`: the category of each workout. A new workout that is not listed here appears under "More workouts".
- `_build/elevon.template.html`, `_build/elevon-privacy.html`: Elevon page and privacy policy
- `_build/friendspin.template.html`, `_build/friendspin-data.json`: Friendspin page, interests and areas
- FAQ texts are in `_build/build.ps1`

GitHub Pages does not publish the `_build/` folder.
