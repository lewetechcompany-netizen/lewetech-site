#!/usr/bin/env python3
"""Builds the lewetech.info home page, about page and the five app pages.

Run:  python3 _build/site/build.py
Text: _build/site/en.json (English, baked into the HTML) and
      _build/site/i18n/<lang>.json (the other 32 languages, copied to /i18n/).
The home page and the five app pages also exist ready-made in every language (/fi/, /fi/apps/recallo/ ...),
so that search engines and AI assistants can read them without JavaScript. lt.js sends visitors to their own language.
      _build/site/descriptions.json: the long descriptions of the App Store texts
      _build/site/faq.json: questions and answers of the app pages (where a language has none, there is no section)
      _build/site/stores.json: App Store ids (apple_live = approved) and the versions for computers
Jekyll does not publish folders that start with "_", so this tooling stays private.
"""
import json, os, html, math, shutil, datetime, colorsys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
E = json.load(open(os.path.join(HERE, "en.json"), encoding="utf-8"))
SITE = "https://lewetech.info"
MAIL = "support@lewetech.info"
PLAY_DEV = "https://play.google.com/store/apps/developer?id=Lewe+Tech"
TIKTOK = "https://www.tiktok.com/@lewetechapps"
SOCIAL = [("TikTok", TIKTOK), ("YouTube", "https://www.youtube.com/@LeweTech"),
          ("Instagram", "https://www.instagram.com/lewetechapps/"),
          ("Facebook", "https://www.facebook.com/profile.php?id=61597720544072")]
TODAY = datetime.date.today().isoformat()
YEAR = datetime.date.today().year

def esc(s): return html.escape(s, quote=True)
LANG, CUR = "en", E          # the language that is being built
STORES = json.load(open(os.path.join(HERE, "stores.json"), encoding="utf-8"))
DESC = json.load(open(os.path.join(HERE, "descriptions.json"), encoding="utf-8"))
FAQ = json.load(open(os.path.join(HERE, "faq.json"), encoding="utf-8"))
RTL = {"ar", "he", "fa", "ur"}
def T(key):
    for v in (CUR, E):
        try:
            for k in key.split("."):
                v = v[int(k)] if isinstance(v, list) else v[k]
            return v
        except (KeyError, IndexError):
            pass
    raise KeyError(key)
def base(lang=None):
    """The start of the addresses in a language: "" or "/fi"."""
    lang = lang or LANG
    return "" if lang == "en" else "/" + lang

# ---------------------------------------------------------------- apps
APPS = [
    dict(k="happyhuman", name="HappyHuman", href="https://happyhuman.info/", icon="hh/icon.png",
         play="https://play.google.com/store/apps/details?id=info.lewetech.happyhuman",
         privacy="https://happyhuman.info/privacy.html", a1="#2E3A4F", a2="#C8A15A", group="g_focus",
         lake=(27, 30, 18, 16, 6.4, -1.2)),
    dict(k="detox", name="Detox", href="/detox/", icon="detox/icon.png",
         play="https://play.google.com/store/apps/details?id=info.lewetech.still",
         privacy="/still/privacy.html", a1="#1B1B1B", a2="#5C5C5C", group="g_focus",
         lake=(53, 20, 13, 10, 7.2, -3.1)),
    dict(k="inkbeam", name="Inkbeam", href="/apps/inkbeam/", icon="apps/inkbeam/icon.png",
         play="https://play.google.com/store/apps/details?id=info.lewetech.inkbeam",
         privacy="/apps/inkbeam/privacy.html", trailer="inkbeam", a1="#FF3D8B", a2="#7B3CFF", group="g_make",
         full="Inkbeam: AR Drawing & Trace", cat="DesignApplication", price="0",
         lake=(40, 52, 15, 13, 5.9, -2.2)),
    dict(k="sunleak", name="Sunleak", href="/apps/sunleak/", icon="apps/sunleak/icon.png",
         play="https://play.google.com/store/apps/details?id=info.lewetech.sunleak",
         privacy="/apps/sunleak/privacy.html", a1="#FF6A2B", a2="#FFB13B", group="g_make",
         full="Sunleak: Retro Film Camera", cat="MultimediaApplication", price="4.49",
         trailer="sunleak", lake=(67, 55, 17, 15, 6.8, -4.0)),
    dict(k="glowcut", name="Glowcut", href="https://glowcut.lewetech.info/", icon="assets/glowcut-icon.png",
         play=None, privacy="https://glowcut.lewetech.info/privacy.html", a1="#FFD83D", a2="#FF9F1C", group="g_make",
         lake=(60, 37, 13, 11, 6.3, -1.9)),
    # In Google Play this app was first called Tidyroll; the package name keeps the old word.
    dict(k="tidyroll", slug="rollibri", name="Rollibri", href="/apps/rollibri/", icon="apps/rollibri/icon.png",
         play="https://play.google.com/store/apps/details?id=info.lewetech.tidyroll",
         privacy="/apps/rollibri/privacy.html", a1="#12C98A", a2="#0A84FF", group="g_make",
         full="Rollibri: Swipe Photo Cleaner", cat="UtilitiesApplication", price="0",
         lake=(47, 79, 14, 12, 6.1, -0.6)),
    dict(k="tunebird", name="Tunebird", href="/apps/tunebird/", icon="apps/tunebird/icon.png",
         play="https://play.google.com/store/apps/details?id=info.lewetech.tunebird",
         privacy="/apps/tunebird/privacy.html", a1="#3D7BFF", a2="#00C2FF", group="g_make",
         full="Tunebird: Tuner & Metronome", cat="MultimediaApplication", price="2.39",
         trailer="tunebird", lake=(19, 66, 14, 12, 7.0, -5.2)),
    dict(k="elevon", name="Elevon", href="/elevon.html", icon="elevon/icon.png",
         play="https://play.google.com/store/apps/details?id=com.mycompany.Elevon2",
         privacy="/elevon.html#privacy", a1="#0B2A4A", a2="#1EC8FF", group="g_grow",
         lake=(78, 31, 16, 14, 6.6, -2.7)),
    dict(k="recallo", name="Recallo", href="/apps/recallo/", icon="apps/recallo/icon.png",
         play="https://play.google.com/store/apps/details?id=info.lewetech.recallo",
         privacy="/apps/recallo/privacy.html", trailer="recallo", a1="#5B4BFF", a2="#A24BFF", group="g_grow",
         full="Recallo: Flashcards & SRS", cat="EducationalApplication", price="8.99",
         lake=(79, 75, 15, 13, 5.7, -3.6)),
]
BY = {a["k"]: a for a in APPS}
GROUPS = ["g_focus", "g_make", "g_grow"]
PAGES = ["inkbeam", "tidyroll", "sunleak", "tunebird", "recallo"]
GUIDE = json.load(open(os.path.join(HERE, "guides.json"), encoding="utf-8"))   # English articles, one per app
GUIDE_DATE = "2027-01-02"   # when the prices of the other apps were looked up
GUIDES = {k: (g["slug"], g["link"]) for k, g in GUIDE.items()}

def lum(hexc):
    r, g, b = [int(hexc[i:i + 2], 16) / 255 for i in (1, 3, 5)]
    f = lambda c: c / 12.92 if c <= 0.03928 else ((c + 0.055) / 1.055) ** 2.4
    return 0.2126 * f(r) + 0.7152 * f(g) + 0.0722 * f(b)
def contrast(a, b):
    la, lb = sorted([lum(a), lum(b)], reverse=True)
    return (la + 0.05) / (lb + 0.05)
def button_colour(a):
    """The app's deeper colour, darkened until white text on it passes 4.6:1."""
    c = a["a2"] if lum(a["a2"]) < lum(a["a1"]) else a["a1"]
    r, g, b = [int(c[i:i + 2], 16) / 255 for i in (1, 3, 5)]
    h, l, s = colorsys.rgb_to_hls(r, g, b)
    while True:
        rr, gg, bb = colorsys.hls_to_rgb(h, l, s)
        out = "#%02X%02X%02X" % (round(rr * 255), round(gg * 255), round(bb * 255))
        if contrast(out, "#FFFFFF") >= 4.6 or l <= 0.05: return out
        l -= 0.01
for a in APPS: a["btn"] = button_colour(a)

# ---------------------------------------------------------------- shared pieces
def head(title_key, title, desc_key, desc, canonical, og_image, extra="", og_size=(1200, 630), path=None):
    """path: the address without the language, for pages that exist in every language."""
    if path is not None:
        canonical = SITE + base() + path
        extra = "\n".join(f'<link rel="alternate" hreflang="{c}" href="{SITE}{base(c)}{path}">' for c, _ in LANG_NAMES) \
            + f'\n<link rel="alternate" hreflang="x-default" href="{SITE}{path}">\n' + extra
    t = f'<title data-i="{title_key}">{esc(title)}</title>' if title_key else f"<title>{esc(title)}</title>"
    d = (f'<meta name="description" content="{esc(desc)}" data-ia="content={desc_key}">' if desc_key
         else f'<meta name="description" content="{esc(desc)}">')
    return f"""<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
{t}
{d}
<link rel="canonical" href="{canonical}">
<meta name="robots" content="index,follow,max-image-preview:large">
<meta name="theme-color" content="#FFFFFF">
<meta property="og:type" content="website">
<meta property="og:site_name" content="Lewe Tech">
<meta property="og:locale" content="{LANG.replace("-", "_")}">
<meta property="og:title" content="{esc(title)}">
<meta property="og:description" content="{esc(desc)}">
<meta property="og:url" content="{canonical}">
<meta property="og:image" content="{og_image}">
<meta property="og:image:width" content="{og_size[0]}">
<meta property="og:image:height" content="{og_size[1]}">
<meta name="twitter:card" content="summary_large_image">
<link rel="icon" href="/logo.png" type="image/png"><link rel="apple-touch-icon" href="/logo.png">
<link rel="alternate" type="text/plain" href="{SITE}/llms.txt" title="LLM summary">
<link rel="preload" href="/fonts/schibsted-latin.woff2" as="font" type="font/woff2" crossorigin>
<link rel="stylesheet" href="/assets/lt.css?v={VER}">
{extra}"""

LANG_NAMES = [("en", "English"), ("fi", "Suomi"), ("sv", "Svenska"), ("no", "Norsk"), ("da", "Dansk"),
    ("de", "Deutsch"), ("nl", "Nederlands"), ("fr", "Français"), ("es", "Español"), ("it", "Italiano"),
    ("pt", "Português"), ("pl", "Polski"), ("cs", "Čeština"), ("ro", "Română"), ("hu", "Magyar"),
    ("et", "Eesti"), ("el", "Ελληνικά"), ("ru", "Русский"), ("uk", "Українська"), ("tr", "Türkçe"),
    ("ar", "العربية"), ("he", "עברית"), ("fa", "فارسی"), ("ur", "اردو"), ("hi", "हिन्दी"),
    ("bn", "বাংলা"), ("id", "Bahasa Indonesia"), ("vi", "Tiếng Việt"), ("th", "ไทย"),
    ("zh", "简体中文"), ("zh-TW", "繁體中文"), ("ja", "日本語"), ("ko", "한국어")]
def lang_options():
    return "".join(f'<option value="{c}" lang="{c}"{" selected" if c == LANG else ""}>{n}</option>' for c, n in LANG_NAMES)

def topbar(links):
    nav = "".join(f'<a href="{h}" data-i="{k}">{esc(T(k))}</a>' for h, k in links)
    return f"""<a class="skip" href="#main" data-i="ui.skip">{esc(T("ui.skip"))}</a>
<header class="top"><div class="wrap">
<a class="brand" href="/"><img src="/logo.png" alt="" width="32" height="32">Lewe Tech</a>
<nav aria-label="Lewe Tech">{nav}</nav>
<select class="lang" aria-label="{esc(T("ui.lang"))}" data-ia="aria-label=ui.lang">{lang_options()}</select>
</div></header>"""

def footer():
    apps = "".join(f'<li><a href="{a["href"]}">{a["name"]}</a></li>' for a in APPS)
    priv = "".join(f'<li><a href="{a["privacy"]}">{a["name"]}</a></li>' for a in APPS)
    return f"""<footer class="foot"><div class="wrap">
<div class="cols">
<div>
<p class="co-name"><img src="/logo.png" alt="" width="28" height="28">Lewe Tech Oy</p>
<p data-i="home.foot_made">{esc(T("home.foot_made"))}</p>
<p>Papinkatu 8, 33200 Tampere</p>
<p><a href="mailto:{MAIL}">{MAIL}</a></p>
</div>
<div><h4 data-i="ui.nav_apps">{esc(T("ui.nav_apps"))}</h4><ul>{apps}</ul></div>
<div id="privacy-policies"><h4 data-i="home.foot_privacy">{esc(T("home.foot_privacy"))}</h4><ul>{priv}</ul></div>
<div><h4 data-i="home.foot_more">{esc(T("home.foot_more"))}</h4><ul>
<li><a href="/about.html" data-i="home.foot_about">{esc(T("home.foot_about"))}</a></li>
<li><a href="{PLAY_DEV}">Google Play</a></li>
{"".join(f'<li><a href="{u}">{n}</a></li>' for n, u in SOCIAL)}
</ul></div>
</div>
<div class="base"><span>© {YEAR} Lewe Tech Oy</span></div>
</div></footer>
<div class="launch" aria-hidden="true"></div>
<script src="/assets/lt.js?v={VER}" defer></script>"""

def icon(a, size):
    return f'<img src="/assets/icons/{a["k"]}.webp" alt="" width="{size}" height="{size}" loading="lazy" decoding="async">'

# ---------------------------------------------------------------- the lake (home hero)
LAKE = ("M96 132C146 58 262 40 352 66C428 88 470 60 530 92C590 124 596 204 566 262C540 312 574 360 556 414"
        "C534 482 444 512 362 494C300 480 258 512 190 500C110 486 46 436 40 362C36 304 66 272 50 222C38 184 62 160 96 132Z")
def wave(y, amp, step):
    d = f"M-80 {y}"
    x = -80
    first = True
    while x < 700:
        if first:
            d += f" q{step/2:.0f} {-amp} {step} 0"; first = False
        else:
            d += f" t{step} 0"
        x += step
    return d

def lake():
    waves = "".join(
        f'<path class="wave{c}" d="{wave(y, amp, st)}"/>'
        for y, amp, st, c in [(120, 7, 70, ""), (190, 6, 64, " w2"), (262, 8, 76, ""), (330, 6, 60, " w3"),
                              (400, 7, 72, " w2"), (466, 6, 66, "")])
    buoys = []
    for a in APPS:
        x, y, s, z, d, dl = a["lake"]
        buoys.append(
            f'<a class="buoy" href="{a["href"]}" data-k="{a["k"]}" data-name="{a["name"]}" '
            f'data-tag="{esc(T("apps." + a["k"] + ".tag"))}" aria-label="{a["name"]}" '
            f'data-launch="linear-gradient(140deg,{a["a1"]},{a["a2"]})" '
            f'style="--x:{x}%;--y:{y}%;--s:{s}%;--z:{z};--d:{d}s;--dl:{dl}s">'
            f'<span class="par"><span class="bob"><span class="ring"></span>'
            f'<img src="/assets/icons/{a["k"]}.webp" alt="" width="128" height="128" decoding="async"></span></span></a>')
    return f"""<div class="lake" role="group" aria-label="{esc(T("home.apps_h"))}" data-ia="aria-label=home.apps_h">
<svg class="water" viewBox="0 0 600 540" aria-hidden="true" focusable="false">
<defs>
<linearGradient id="lk-g" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#4B87E8"/><stop offset=".52" stop-color="#D8B46A"/><stop offset="1" stop-color="#FD5F5F"/></linearGradient>
<radialGradient id="lk-s" cx=".3" cy=".2" r=".6"><stop offset="0" stop-color="#fff" stop-opacity=".38"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></radialGradient>
<clipPath id="lk-c"><path d="{LAKE}"/></clipPath>
<filter id="lk-f" x="-20%" y="-20%" width="140%" height="150%"><feDropShadow dx="0" dy="22" stdDeviation="20" flood-color="#3B74E8" flood-opacity=".24"/></filter>
</defs>
<path class="contour" d="{LAKE}" transform="translate(300 276) scale(1.07) translate(-300 -276)"/>
<path class="contour" d="{LAKE}" transform="translate(300 276) scale(1.15) translate(-300 -276)" opacity=".55"/>
<path d="{LAKE}" fill="url(#lk-g)" filter="url(#lk-f)"/>
<g clip-path="url(#lk-c)"><rect width="600" height="540" fill="url(#lk-s)"/>{waves}</g>
<g class="isle"><path d="M509 292c6-12 28-13 36-2 6 9-1 19-17 20-14 1-24-8-19-18Z"/><path d="M522 286l5-14 5 14zM531 288l4-10 4 10z" fill="#2F6B4F" stroke="none"/></g><g class="isle"><path d="M168 452c4-8 19-9 23-1 4 7-3 12-12 12s-15-5-11-11Z"/><path d="M176 449l4-11 4 11z" fill="#2F6B4F" stroke="none"/></g>
</svg>
{"".join(buoys)}
</div>
<p class="lake-cap" aria-live="polite" data-hint="{esc(T("home.lake_hint"))}">{esc(T("home.lake_hint"))}</p>"""

# ---------------------------------------------------------------- home page
def row(a):
    k = a["k"]
    ext = a["href"].startswith("http")
    return f"""<article class="row" id="{k}" style="--a1:{a["a1"]}">
{icon(a, 64)}
<div class="nm"><a href="{a["href"]}">{a["name"]}</a><span class="kind" data-i="apps.{k}.kind">{esc(T("apps."+k+".kind"))}</span></div>
<p class="tag" data-i="apps.{k}.tag">{esc(T("apps."+k+".tag"))}</p>
<p class="meta"><span class="pr" data-i="apps.{k}.price">{esc(T("apps."+k+".price"))}</span><span data-i="apps.{k}.plat">{esc(T("apps."+k+".plat"))}</span><br><span class="go" data-i="home.about_app" data-app="{a["name"]}">{esc(T("home.about_app").replace("{app}", a["name"]))}</span></p>
</article>"""

def home_ld():
    apps = []
    for a in APPS:
        apps.append({"@type": "ListItem", "position": len(apps) + 1,
                     "url": a["href"] if a["href"].startswith("http") else SITE + a["href"], "name": a["name"]})
    g = [
        {"@type": "Organization", "@id": f"{SITE}/#org", "name": "Lewe Tech Oy", "alternateName": "Lewe Tech",
         "url": f"{SITE}/", "logo": {"@type": "ImageObject", "url": f"{SITE}/logo.png", "width": 512, "height": 512},
         "image": f"{SITE}/logo.png", "email": MAIL,
         "sameAs": [PLAY_DEV] + [u for _, u in SOCIAL] + ["https://happyhuman.info/"],
         "contactPoint": {"@type": "ContactPoint", "contactType": "customer support", "email": MAIL,
                          "availableLanguage": ["English", "Finnish"]},
         "description": "Independent software company from Tampere, Finland. It makes the apps HappyHuman, Detox, Elevon, Inkbeam, Sunleak, Rollibri, Tunebird, Recallo and Glowcut.",
         "foundingLocation": {"@type": "Place", "name": "Tampere, Finland"},
         "address": {"@type": "PostalAddress", "streetAddress": "Papinkatu 8", "postalCode": "33200",
                     "addressLocality": "Tampere", "addressCountry": "FI"},
         "areaServed": "Worldwide"},
        {"@type": "WebSite", "@id": f"{SITE}/#site", "url": f"{SITE}/", "name": "Lewe Tech",
         "publisher": {"@id": f"{SITE}/#org"}, "inLanguage": LANG},
        {"@type": "ItemList", "name": "Apps by Lewe Tech Oy", "itemListElement": apps},
    ]
    return json.dumps({"@context": "https://schema.org", "@graph": g}, ensure_ascii=False)

def build_home():
    groups = []
    for g in GROUPS:
        rows = "\n".join(row(a) for a in APPS if a["group"] == g)
        groups.append(f'<div class="group"><h3 data-i="home.{g}">{esc(T("home."+g))}</h3>\n{rows}\n</div>')
    how = "".join(f'<div><h3 data-i="home.how{i}_h">{esc(T(f"home.how{i}_h"))}</h3><p data-i="home.how{i}_p">{esc(T(f"home.how{i}_p"))}</p></div>' for i in (1, 2, 3))
    facts = [
        ("home.f_name", "Lewe Tech Oy", None),
        ("home.f_country", T("home.f_country_v"), "home.f_country_v"),
        ("home.f_addr", "Papinkatu 8, 33200 Tampere", None),
        ("home.f_email", f'<a href="mailto:{MAIL}">{MAIL}</a>', "raw"),
        ("home.f_play", f'<a href="{PLAY_DEV}" data-i="home.f_play_v">{esc(T("home.f_play_v"))}</a>', "raw"),
        ("home.f_lang", T("home.f_lang_v"), "home.f_lang_v"),
    ]
    dl = ""
    for k, v, vk in facts:
        dd = v if vk == "raw" else (f'<dd data-i="{vk}">{esc(v)}</dd>' if vk else f"<dd>{esc(v)}</dd>")
        if vk == "raw": dd = f"<dd>{v}</dd>"
        dl += f'<dt data-i="{k}">{esc(T(k))}</dt>{dd}'
    extra = f"""<meta name="google-site-verification" content="Dw12DBNq91JVKDseMEOPCMfAuehDESgVZvWZ-g19llQ">
<script>if(location.hash==='#privacy'){{location.replace('elevon.html#privacy')}}</script>
<link rel="preload" href="/assets/icons/happyhuman.webp" as="image">
<script type="application/ld+json">{home_ld()}</script>"""
    page = f"""<!DOCTYPE html>
<!-- Built by _build/site/build.py: edit _build/site/en.json and _build/site/i18n/*.json, then run python3 _build/site/build.py -->
<html lang="en" data-built-by="lewetech-site">
<head>
{head("home.title", T("home.title"), "home.lead", T("home.lead"), SITE + "/", SITE + "/assets/og/home.jpg", extra, path="/")}
</head>
<body>
{topbar([("#apps", "ui.nav_apps"), ("#about", "ui.nav_company"), ("#contact", "ui.nav_contact")])}
<main id="main">
<section class="hero"><div class="wrap">
<div>
<h1 data-i="home.h1">{esc(T("home.h1"))}</h1>
<p class="lead" data-i="home.lead">{esc(T("home.lead"))}</p>
<div class="ctas"><a class="btn btn-ink" href="#apps" data-i="home.cta_apps">{esc(T("home.cta_apps"))}</a><a class="btn btn-line" href="#contact" data-i="home.cta_contact">{esc(T("home.cta_contact"))}</a></div>
</div>
<div>
{lake()}
</div>
</div></section>

<section class="sec" id="apps"><div class="wrap">
<div class="sec-head"><h2 data-i="home.apps_h">{esc(T("home.apps_h"))}</h2><p class="note" data-i="home.apps_note">{esc(T("home.apps_note"))}</p></div>
{"".join(groups)}
</div></section>

<section class="sec" id="how" style="background:var(--ice)"><div class="wrap">
<h2 data-i="home.how_h">{esc(T("home.how_h"))}</h2>
<div class="how">{how}</div>
</div></section>

<section class="sec" id="about"><div class="wrap">
<h2 data-i="home.co_h">{esc(T("home.co_h"))}</h2>
<div class="co">
<div><p data-i="home.co_p">{esc(T("home.co_p"))}</p><dl class="facts">{dl}</dl></div>
<div class="contact" id="contact"><h3 data-i="home.contact_h">{esc(T("home.contact_h"))}</h3><p data-i="home.contact_p">{esc(T("home.contact_p"))}</p><a class="mail" href="mailto:{MAIL}">{MAIL}</a></div>
</div>
</div></section>
</main>
{footer()}
</body>
</html>
"""
    write("index.html", page)

# ---------------------------------------------------------------- app demos
def flower_parts():
    cx, cy = 100, 96
    parts = []
    for i in range(6):
        ang = math.radians(i * 60 - 90)
        def pt(r, da):
            a2 = ang + math.radians(da)
            return cx + r * math.cos(a2), cy + r * math.sin(a2)
        s = pt(15, 0); c1 = pt(44, -34); c2 = pt(60, -8); tip = pt(56, 0); c3 = pt(60, 8); c4 = pt(44, 34)
        parts.append("M%.1f %.1fC%.1f %.1f %.1f %.1f %.1f %.1fC%.1f %.1f %.1f %.1f %.1f %.1f" % (
            *s, *c1, *c2, *tip, *c3, *c4, *s))
    parts.append(f"M{cx+13} {cy}A13 13 0 1 1 {cx-13} {cy}A13 13 0 1 1 {cx+13} {cy}")
    parts.append(f"M{cx} {cy+58}C{cx-3} {cy+100} {cx+5} {cy+128} {cx} {cy+160}")
    parts.append(f"M{cx} {cy+122}C{cx-18} {cy+104} {cx-42} {cy+106} {cx-50} {cy+122}C{cx-30} {cy+134} {cx-12} {cy+132} {cx} {cy+122}")
    parts.append(f"M{cx+1} {cy+96}C{cx+20} {cy+80} {cx+44} {cy+84} {cx+50} {cy+100}C{cx+30} {cy+110} {cx+12} {cy+108} {cx+1} {cy+96}")
    return parts

def demo(k):
    if k == "inkbeam":
        parts = flower_parts()
        f = "".join(parts)
        inks = "".join(f'<path class="ink" d="{d}"/>' for d in parts)
        pen = ('<g class="pen" transform="translate(150 196)"><path d="M0 0l4-11 6 3z" fill="#2B2140"/>'
               '<path d="M4-11l19-42 7 3-20 42z" fill="#FFC53D"/><path d="M23-53l3-7 7 3-3 7z" fill="#FF6FA8"/></g>')
        return (f'<div class="demo demo-inkbeam"><div class="paper"><svg viewBox="0 0 200 270">'
                f'<path class="guide" d="{f}"/><g class="inkg">{inks}{pen}</g></svg></div></div>')
    if k == "tidyroll":
        mount = '<svg viewBox="0 0 120 150" preserveAspectRatio="xMidYMid slice"><rect width="120" height="150" fill="#BFE3FF"/><circle cx="88" cy="34" r="12" fill="#FFE08A"/><path d="M-5 112 38 52 62 86 78 66 125 112Z" fill="#4C7A9E"/><path d="M38 52 48 66 40 64 32 70Z" fill="#fff"/><path d="M-5 150V108Q60 96 125 110V150Z" fill="#5FB36B"/></svg>'
        beach = '<svg viewBox="0 0 120 150" preserveAspectRatio="xMidYMid slice"><rect width="120" height="150" fill="#FFD9A8"/><circle cx="60" cy="58" r="20" fill="#FFF2C9"/><rect y="78" width="120" height="34" fill="#3AA7C9"/><path d="M0 92h120M0 100h120" stroke="#8FD3E8" stroke-width="2"/><path d="M-5 150V114Q60 104 125 116V150Z" fill="#F5D9A0"/></svg>'
        lakep = '<svg viewBox="0 0 120 150" preserveAspectRatio="xMidYMid slice"><rect width="120" height="150" fill="#CFE8D8"/><path d="M-5 96h130v60H-5Z" fill="#7FB8D6"/><path d="M8 96 20 56 32 96ZM24 96 38 46 52 96ZM78 96 92 50 106 96ZM96 96 106 64 118 96Z" fill="#2F7D5B"/><path d="M20 112h30M62 122h40" stroke="#CFE8F2" stroke-width="2"/></svg>'
        keep, dele = esc(T("anim.keep")), esc(T("anim.delete"))
        return f"""<div class="demo demo-tidyroll"><div class="deck">
<div class="ph p3">{lakep}</div>
<div class="ph p2">{beach}<span class="chip del" data-i="anim.delete">{dele}</span></div>
<div class="ph p1">{mount}<span class="chip keep" data-i="anim.keep">{keep}</span></div>
</div></div>"""
    if k == "sunleak":
        scene = """<svg viewBox="0 0 300 200" preserveAspectRatio="xMidYMid slice"><defs><linearGradient id="sl-sky" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#3B2A5C"/><stop offset=".55" stop-color="#E0607E"/><stop offset="1" stop-color="#FFB36B"/></linearGradient><linearGradient id="sl-w" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#7A4A6E"/><stop offset="1" stop-color="#2B1D3A"/></linearGradient></defs>
<rect width="300" height="124" fill="url(#sl-sky)"/><circle cx="150" cy="114" r="26" fill="#FFE3A3"/><rect y="122" width="300" height="78" fill="url(#sl-w)"/>
<path d="M118 132h64M128 142h44M136 152h28M142 162h16" stroke="#FFD38A" stroke-width="3" stroke-linecap="round" opacity=".75"/>
<path d="M0 124V112q10-6 20-2t22-4 24 6 20-2 18 6 16 8H0Z" fill="#2A1B33"/><path d="M300 124V110q-14-4-26 0t-24 2-20 6-14 6Z" fill="#2A1B33"/>
<path d="M14 124 26 74 38 124ZM30 124 46 60 62 124ZM54 124 64 86 74 124ZM236 124 248 80 260 124ZM254 124 270 62 286 124ZM278 124 288 90 298 124Z" fill="#1B1024"/>
<path d="M196 124v-14l12-9 12 9v14Z" fill="#1B1024"/><path d="M204 124h40" stroke="#1B1024" stroke-width="3"/></svg>"""
        today = datetime.date.today()
        st = "'%s %02d %02d" % (str(today.year)[2:], today.month, today.day)
        return f"""<div class="demo demo-sunleak"><div class="print"><div class="scene">{scene}<div class="leak"></div><div class="grain"></div><div class="vig"></div><span class="stamp" data-stamp>{st}</span></div></div></div>"""
    if k == "tunebird":
        ticks = []
        for i in range(-6, 7):
            ang = math.radians(i * 10 - 90)
            r1, r2 = (70, 92) if i % 3 == 0 else (78, 90)
            x1, y1 = 120 + r1 * math.cos(ang), 128 + r1 * math.sin(ang)
            x2, y2 = 120 + r2 * math.cos(ang), 128 + r2 * math.sin(ang)
            col = "#12A574" if i == 0 else "#B9C7D3"
            w = 4 if i == 0 else (2.4 if i % 3 == 0 else 1.6)
            ticks.append(f'<line x1="{x1:.1f}" y1="{y1:.1f}" x2="{x2:.1f}" y2="{y2:.1f}" stroke="{col}" stroke-width="{w}" stroke-linecap="round"/>')
        gauge = f"""<svg viewBox="0 0 240 140" aria-hidden="true">{"".join(ticks)}<g class="needle"><line x1="120" y1="128" x2="120" y2="46" stroke="#0E2233" stroke-width="3.2" stroke-linecap="round"/><circle cx="120" cy="128" r="7" fill="#0E2233"/></g></svg>"""
        bird = """<svg class="bird" viewBox="0 0 100 100" aria-hidden="true"><path d="M70 30c4-10 10-12 14-10l-2 5c-3-1-6 0-8 4z" fill="#fff"/><circle cx="50" cy="56" r="34" fill="#FFD23F"/><ellipse cx="44" cy="66" rx="16" ry="11" fill="#F5B700"/><path d="M82 52l14 5-14 6z" fill="#FF8A1F"/><circle cx="64" cy="46" r="5" fill="#0E2233"/><circle cx="65.5" cy="44.5" r="1.6" fill="#fff"/><path class="smile" d="M62 60q6 5 12 0" stroke="#0E2233" stroke-width="2.6" fill="none" stroke-linecap="round"/></svg>"""
        return f"""<div class="demo demo-tunebird"><div class="tuner">{bird}{gauge}<div class="note">A</div><div class="hz">440 Hz</div><span class="ok" data-i="anim.in_tune">{esc(T("anim.in_tune"))}</span></div></div>"""
    if k == "recallo":
        btns = "".join(f'<span class="{"g" if b == "good" else ""}" data-i="anim.{b}">{esc(T("anim."+b))}</span>' for b in ("again", "hard", "good", "easy"))
        return f"""<div class="demo demo-recallo"><div class="slot"><div class="card"><div class="face" data-i="anim.front">{esc(T("anim.front"))}</div><div class="face back" data-i="anim.back">{esc(T("anim.back"))}</div></div></div><div class="grade">{btns}</div></div>"""
    return ""

PLAY_SVG = '<svg viewBox="0 0 24 24" aria-hidden="true"><path fill="currentColor" d="M6 3.8v16.4c0 .8.9 1.3 1.6.9l13-8.2c.6-.4.6-1.3 0-1.7l-13-8.2C6.9 2.5 6 3 6 3.8z"/></svg>'
CHECK = '<svg viewBox="0 0 24 24" aria-hidden="true"><path fill="none" stroke="currentColor" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round" d="M5 12.5l4.5 4.5L19 7.5"/></svg>'

APPLE_SVG = '<svg viewBox="0 0 24 24" aria-hidden="true"><path fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" d="M12 4v11m0 0l-4.5-4.5M12 15l4.5-4.5M5 20h14"/></svg>'

def files(k):
    """The files for computers: (name, address), or None."""
    d = STORES.get(k, {})
    if not d.get("version"): return None
    n = d["desktop"]; u = f"/apps/{n.lower()}/download/"
    return [(f, u + f) for f in (f"{n}-Setup.exe", f"{n}-linux-amd64.deb", f"{n}-linux-x64.tar.gz")]

def apple_url(k):
    d = STORES.get(k, {})
    return f'https://apps.apple.com/app/id{d["apple"]}' if d.get("apple_live") else None

def app_ld(a):
    k = a["k"]; url = f"{SITE}{base()}/apps/{a.get('slug', k)}/"
    main = f"{SITE}/apps/{a.get('slug', k)}/"
    systems, links = ["Android"], [a["play"]]
    offers = [{"@type": "Offer", "price": a["price"], "priceCurrency": "EUR", "category": "Android", "url": a["play"], "description": T(f"apps.{k}.price")}]
    if apple_url(k):
        systems += STORES[k]["apple_os"].split(", "); links.append(apple_url(k))
        offers.append(dict(offers[0], category="App Store", url=apple_url(k)))
    if files(k):
        systems += ["Windows 10", "Windows 11", "Linux"]; links += [SITE + u for _, u in files(k)]
        offers.append({"@type": "Offer", "price": "0", "priceCurrency": "EUR", "category": "Windows, Linux", "url": url + "#download", "description": T("page.dl_free")})
    g = [{"@type": "SoftwareApplication" if files(k) else "MobileApplication", "@id": main + "#app", "name": a["full"], "alternateName": a["name"],
          "url": url, "operatingSystem": ", ".join(systems), "applicationCategory": a["cat"], "inLanguage": LANG,
          "description": T(f"apps.{k}.tag"), "featureList": T(f"pages.{k}.f"), "installUrl": a["play"], "downloadUrl": links,
          "image": f"{SITE}/{a['icon']}", "screenshot": f"{SITE}/apps/{a.get('slug', k)}/feature.jpg",
          "offers": offers, "publisher": {"@id": f"{SITE}/#org"}},
         {"@type": "Organization", "@id": f"{SITE}/#org", "name": "Lewe Tech Oy", "url": f"{SITE}/"}]
    qa = FAQ.get(k, {}).get(LANG)
    if qa:
        g.append({"@type": "FAQPage", "@id": url + "#faq", "inLanguage": LANG, "mainEntity": [
            {"@type": "Question", "name": q, "acceptedAnswer": {"@type": "Answer", "text": t}} for q, t in qa]})
    return json.dumps({"@context": "https://schema.org", "@graph": g}, ensure_ascii=False)

def prose(text):
    """The long description: paragraphs, headings in capitals and lists."""
    out = []
    for block in text.split("\n\n"):
        ls = block.split("\n")
        if ls[0][:1] not in "•-" and len(ls) > 1 and len(ls[0]) < 60:
            out.append(f"<h3>{esc(ls.pop(0))}</h3>")
        items = [l for l in ls if l[:1] == "•" or l[:2] in ("1.", "2.", "3.", "4.")]
        if items and len(items) == len(ls):
            tag = "ul" if ls[0][0] == "•" else "ol"
            out.append(f"<{tag}>" + "".join(f"<li>{esc(l.lstrip('•1234. ').strip())}</li>" for l in ls) + f"</{tag}>")
        else:
            out += [f"<p>{esc(l)}</p>" for l in ls if l.strip()]
    return "".join(out)

def downloads(k):
    fs = files(k)
    if not fs: return ""
    (w, wu), (d, du), (t, tu) = fs
    note = lambda key: esc(T(key).replace("{app}", BY[k]["name"]))
    return f"""<section class="app-sec" id="download"><div class="wrap">
<h2>{esc(T("page.dl_h"))}</h2>
<p class="dl-free">{esc(T("page.dl_free"))}</p>
<div class="dls">
<div class="dl"><b>Windows</b><span>{esc(T("page.win_sub"))}</span><a class="btn btn-app" href="{wu}">{APPLE_SVG}<span dir="ltr">{w}</span></a><p>{note("page.win_note")}</p></div>
<div class="dl"><b>Linux</b><span>{esc(T("page.linux_sub"))}</span><a class="btn btn-app" href="{du}">{APPLE_SVG}<span dir="ltr">.deb</span></a> <a class="btn btn-line" href="{tu}"><span dir="ltr">.tar.gz</span></a><p>{note("page.linux_note")}</p></div>
</div>
</div></section>"""

def build_app(k):
    a = BY[k]
    sl = a.get("slug", k)
    feats = "".join(f'<li data-i="pages.{k}.f.{i}">{esc(f)}</li>' for i, f in enumerate(T(f"pages.{k}.f")))
    trailer = ""
    if a.get("trailer"):
        trailer = f"""<section class="app-sec trailer"><div class="wrap">
<h2 data-i="page.trailer_h">{esc(T("page.trailer_h"))}</h2>
<video controls playsinline preload="none" poster="/media/{a["trailer"]}-trailer.jpg" width="1920" height="1080"><source src="/media/{a["trailer"]}-trailer.mp4" type="video/mp4"></video>
</div></section>"""
    more = "".join(f'<a href="{b["href"]}">{icon(b, 64)}<span>{b["name"]}</span></a>' for b in APPS if b["k"] != k)
    chips = "".join(f'<span>{CHECK}<b data-i="page.good{i}">{esc(T(f"page.good{i}"))}</b></span>' for i in (1, 2, 3, 4))
    d = DESC.get(k, {}).get(LANG)
    title = f'{d["name"] if d else a["full"]} – Lewe Tech Oy'
    about = f"""<section class="app-sec"><div class="wrap narrow prose">
<h2>{esc(d["name"])}</h2>
{prose(d["text"])}
</div></section>""" if d else ""
    qa = FAQ.get(k, {}).get(LANG)
    faq = f"""<section class="app-sec" id="faq"><div class="wrap narrow">
<h2>{esc(T("about.faq_h"))}</h2>
<div class="qas">{"".join(f'<details class="qa" open><summary>{esc(q)}</summary><p>{esc(t)}</p></details>' for q, t in qa)}</div>
</div></section>""" if qa else ""
    guide = f"""<p class="guide"><a href="/guides/{GUIDES[k][0]}.html" hreflang="en">{esc(GUIDES[k][1])}</a></p>""" if k in GUIDES else ""
    apple = f'<a class="btn btn-app" href="{apple_url(k)}">{APPLE_SVG}<span>{esc(T("page.get_apple"))}</span></a>' if apple_url(k) else ""
    computer = f'<a class="btn btn-line" href="#download">Windows · Linux</a>' if files(k) else ""
    desc = T(f"apps.{k}.tag") + " " + T(f"apps.{k}.price")
    style = f'--a1:{a["a1"]};--a2:{a["a2"]};--btn:{a["btn"]}'
    note = "pro_note" if a["price"] == "0" else "once_note"
    extra = f'<script type="application/ld+json">{app_ld(a)}</script>'
    page = f"""<!DOCTYPE html>
<!-- Built by _build/site/build.py: edit _build/site/en.json and _build/site/i18n/*.json, then run python3 _build/site/build.py -->
<html lang="en" data-built-by="lewetech-site">
<head>
{head(None, title, None, desc, f"{SITE}/apps/{sl}/", f"{SITE}/apps/{sl}/feature.jpg", extra, og_size=(1024, 500), path=f"/apps/{sl}/")}
</head>
<body style="{style}">
{topbar([("/#apps", "ui.all_apps"), ("/#contact", "ui.nav_contact")])}
<main id="main">
<section class="app-hero"><div class="wrap">
<div>
<img class="icon" src="/{a["icon"]}" alt="" width="112" height="112">
<h1>{a["name"]}</h1>
<p class="sub" data-i="pages.{k}.sub">{esc(T(f"pages.{k}.sub"))}</p>
<p class="tagline" data-i="apps.{k}.tag">{esc(T(f"apps.{k}.tag"))}</p>
<div class="buy"><a class="btn btn-app" href="{a["play"]}">{PLAY_SVG}<span data-i="page.get_play">{esc(T("page.get_play"))}</span></a>{apple}{computer}<p class="pr" data-i="apps.{k}.price">{esc(T(f"apps.{k}.price"))}</p></div>
</div>
<div class="stage" aria-hidden="true">{demo(k)}</div>
</div></section>
{trailer}
{downloads(k)}
<section class="app-sec"><div class="wrap">
<h2 data-i="page.what_h">{esc(T("page.what_h"))}</h2>
<ul class="feats">{feats}</ul>
</div></section>
<section class="app-sec"><div class="wrap twocol">
<div><h2 data-i="page.price_h">{esc(T("page.price_h"))}</h2><p class="big-price" data-i="apps.{k}.price">{esc(T(f"apps.{k}.price"))}</p><p class="price-note" data-i="page.{note}">{esc(T("page." + note))}</p></div>
<div><h2 data-i="page.good_h">{esc(T("page.good_h"))}</h2><div class="chips">{chips}</div></div>
</div></section>
{about}
{faq}
<section class="app-sec"><div class="wrap twocol">
<div><h2 data-i="page.legal_h">{esc(T("page.legal_h"))}</h2><p class="links"><a href="/apps/{sl}/privacy.html" data-i="page.privacy">{esc(T("page.privacy"))}</a><a href="/apps/{sl}/terms.html" data-i="page.terms">{esc(T("page.terms"))}</a></p></div>
<div><h2 data-i="page.help_h">{esc(T("page.help_h"))}</h2><p data-i="page.help_p">{esc(T("page.help_p"))}</p><a class="mail" href="mailto:{MAIL}?subject={a["name"]}">{MAIL}</a></div>
</div></section>
<section class="app-sec"><div class="wrap">
<h2 data-i="page.more_h">{esc(T("page.more_h"))}</h2>
<div class="more">{more}</div>
{guide}
</div></section>
</main>
{footer()}
</body>
</html>
"""
    write(f"apps/{sl}/index.html", page)


# ---------------------------------------------------------------- guides
def build_guides():
    """/guides/: one article per app that answers the question people really have, with an honest comparison."""
    d = datetime.date.fromisoformat(GUIDE_DATE); day = f"{d.day} {d:%B %Y}"
    def page(rel, title, desc, body, ld, img):
        write(rel, f"""<!DOCTYPE html>
<!-- Built by _build/site/build.py from _build/site/guides.json -->
<html lang="en" data-built-by="lewetech-site" data-fixed="en">
<head>
{head(None, title + " – Lewe Tech", None, desc, f"{SITE}/{rel.replace('index.html', '')}", img, '<script type="application/ld+json">' + json.dumps({"@context": "https://schema.org", "@graph": ld}, ensure_ascii=False) + "</script>", og_size=(1024, 500))}
</head>
<body>
{topbar([("/#apps", "ui.all_apps"), ("/#contact", "ui.nav_contact")])}
<main id="main">
{body}
</main>
{footer()}
</body>
</html>
""")
    for k, g in GUIDE.items():
        a = BY[k]; sl = a.get("slug", k); rel = f'guides/{g["slug"]}.html'
        t = g["table"]
        table = ("<table><thead><tr>" + "".join(f'<th scope="col">{esc(c)}</th>' for c in t[0]) + "</tr></thead><tbody>"
                 + "".join("<tr>" + f'<th scope="row">{esc(r[0])}</th>' + "".join(f'<td data-app="{esc(t[0][i + 1])}">{esc(c)}</td>' for i, c in enumerate(r[1:])) + "</tr>" for r in t[1:]) + "</tbody></table>")
        secs = "".join(f"<h2>{esc(h)}</h2>" + "".join(f"<p>{esc(x)}</p>" for x in ps) for h, ps in g["sections"])
        choose = "".join(f"<li><strong>Choose {esc(n)}</strong> if {esc(x)}</li>" for n, x in g["choose"])
        how_h, steps = g["how"]
        names = ", ".join(t[0][2:-1]) + " and " + t[0][-1]
        body = f"""<section class="page-head"><div class="wrap narrow">
<h1>{esc(g["title"])}</h1>
<p class="lead">{esc(g["answer"])}</p>
<p class="byline">By <a href="/about.html">Lewe Tech Oy</a>, the maker of <a href="/apps/{sl}/">{a["name"]}</a>. Updated <time datetime="{GUIDE_DATE}">{day}</time>.</p>
</div></section>
<section class="sec tight"><div class="wrap narrow prose article">
{secs}
<h2>{esc(how_h)}</h2>
<ol>{"".join(f"<li>{esc(x)}</li>" for x in steps)}</ol>
<h2>The apps side by side</h2>
<div class="tbl">{table}</div>
<p class="fine">We make {a["name"]}, so read this with that in mind. The facts about {esc(names)} come from their own store pages and websites, checked on {day}. Prices change and differ by country.</p>
<h2>Which one should you choose?</h2>
<ul>{choose}</ul>
<p class="cta"><a class="btn btn-ink" href="/apps/{sl}/">{a["name"]}: price, pictures and downloads</a></p>
<h2>More guides</h2>
<ul>{"".join(f'<li><a href="/guides/{x["slug"]}.html">{esc(x["title"])}</a></li>' for j, x in GUIDE.items() if j != k)}</ul>
</div></section>"""
        url = f"{SITE}/{rel}"
        ld = [{"@type": "Article", "@id": url + "#article", "headline": g["title"], "description": g["desc"], "url": url, "inLanguage": "en",
               "datePublished": GUIDE_DATE, "dateModified": GUIDE_DATE, "image": f"{SITE}/apps/{sl}/feature.jpg",
               "author": {"@id": f"{SITE}/#org"}, "publisher": {"@id": f"{SITE}/#org"}, "about": {"@id": f"{SITE}/apps/{sl}/#app"}},
              {"@type": "HowTo", "name": how_h, "step": [{"@type": "HowToStep", "position": i + 1, "text": x} for i, x in enumerate(steps)]},
              {"@type": "Organization", "@id": f"{SITE}/#org", "name": "Lewe Tech Oy", "url": f"{SITE}/", "logo": f"{SITE}/logo.png"}]
        page(rel, g["title"], g["desc"], body, ld, f"{SITE}/apps/{sl}/feature.jpg")
    items = "".join(f'<li><a href="/guides/{g["slug"]}.html"><strong>{esc(g["title"])}</strong></a><br>{esc(g["desc"])}</li>' for g in GUIDE.values())
    page("guides/index.html", "Guides: study, music, photos and drawing", "Short, practical guides by Lewe Tech Oy: flashcards, tuning, cleaning up photos, tracing and film-look photos.",
         f"""<section class="page-head"><div class="wrap narrow"><h1>Guides</h1><p class="lead">Short, practical guides from the people who make the apps.</p></div></section>
<section class="sec tight"><div class="wrap narrow prose article"><ul class="guides">{items}</ul></div></section>""",
         [{"@type": "CollectionPage", "url": f"{SITE}/guides/", "name": "Guides", "publisher": {"@id": f"{SITE}/#org"}}], f"{SITE}/assets/og/home.jpg")

# ---------------------------------------------------------------- about page
def build_about():
    qa = "".join(
        f'<details class="qa"{" open" if i == 1 else ""}><summary data-i="about.q{i}">{esc(T(f"about.q{i}"))}</summary>'
        f'<p data-i="about.a{i}">{esc(T(f"about.a{i}"))}</p></details>' for i in range(1, 6))
    faq_ld = {"@context": "https://schema.org", "@graph": [
        {"@type": "AboutPage", "@id": f"{SITE}/about.html#page", "url": f"{SITE}/about.html", "name": T("about.title"),
         "about": {"@id": f"{SITE}/#org"}, "inLanguage": "en"},
        {"@type": "Organization", "@id": f"{SITE}/#org", "name": "Lewe Tech Oy", "alternateName": "Lewe Tech",
         "url": f"{SITE}/", "email": MAIL, "logo": f"{SITE}/logo.png",
         "address": {"@type": "PostalAddress", "streetAddress": "Papinkatu 8", "postalCode": "33200",
                     "addressLocality": "Tampere", "addressCountry": "FI"},
         "sameAs": [PLAY_DEV] + [u for _, u in SOCIAL] + ["https://happyhuman.info/"]},
        {"@type": "FAQPage", "mainEntity": [
            {"@type": "Question", "name": T(f"about.q{i}"),
             "acceptedAnswer": {"@type": "Answer", "text": T(f"about.a{i}")}} for i in range(1, 6)]}]}
    apps = ", ".join(f'<a href="{a["href"]}">{a["name"]}</a>' for a in APPS)
    rows = [
        ("home.f_name", "Lewe Tech Oy"),
        ("home.f_country", None),
        ("home.f_addr", "Papinkatu 8, 33200 Tampere"),
        ("home.f_email", f'<a href="mailto:{MAIL}">{MAIL}</a>'),
        ("about.f_apps", apps),
        ("home.f_play", f'<a href="{PLAY_DEV}" data-i="home.f_play_v">{esc(T("home.f_play_v"))}</a>'),
        ("about.f_web", '<a href="https://lewetech.info/">lewetech.info</a>, <a href="https://happyhuman.info/">happyhuman.info</a>'),
        ("about.f_social", ", ".join(f'<a href="{u}">{n}</a>' for n, u in SOCIAL)),
        ("home.f_lang", None),
    ]
    dl = ""
    for k, v in rows:
        if v is None:
            vk = k + "_v"
            dd = f'<dd data-i="{vk}">{esc(T(vk))}</dd>'
        else:
            dd = f"<dd>{v}</dd>"
        dl += f'<dt data-i="{k}">{esc(T(k))}</dt>{dd}'
    how = "".join(f'<div><h3 data-i="home.how{i}_h">{esc(T(f"home.how{i}_h"))}</h3><p data-i="home.how{i}_p">{esc(T(f"home.how{i}_p"))}</p></div>' for i in (1, 2, 3))
    extra = f'<script type="application/ld+json">{json.dumps(faq_ld, ensure_ascii=False)}</script>'
    page = f"""<!DOCTYPE html>
<!-- Built by _build/site/build.py: edit _build/site/en.json and _build/site/i18n/*.json, then run python3 _build/site/build.py -->
<html lang="en" data-built-by="lewetech-site">
<head>
{head("about.title", T("about.title"), "home.co_p", T("home.co_p"), SITE + "/about.html", SITE + "/assets/og/home.jpg", extra)}
</head>
<body>
{topbar([("/#apps", "ui.nav_apps"), ("/#contact", "ui.nav_contact")])}
<main id="main">
<section class="page-head"><div class="wrap">
<h1 data-i="about.h1">{esc(T("about.h1"))}</h1>
<p class="lead" data-i="home.co_p">{esc(T("home.co_p"))}</p>
</div></section>
<section class="sec tight"><div class="wrap co">
<div><dl class="facts">{dl}</dl></div>
<div class="contact" id="contact"><h3 data-i="home.contact_h">{esc(T("home.contact_h"))}</h3><p data-i="home.contact_p">{esc(T("home.contact_p"))}</p><a class="mail" href="mailto:{MAIL}">{MAIL}</a></div>
</div></section>
<section class="sec" style="background:var(--ice)"><div class="wrap">
<h2 data-i="home.how_h">{esc(T("home.how_h"))}</h2>
<div class="how">{how}</div>
</div></section>
<section class="sec"><div class="wrap narrow">
<h2 data-i="about.faq_h">{esc(T("about.faq_h"))}</h2>
<div class="qas">{qa}</div>
<p class="ai-note"><span data-i="about.ai_p">{esc(T("about.ai_p"))}</span> <a href="/llms.txt">llms.txt</a>, <a href="/llms-full.txt">llms-full.txt</a></p>
</div></section>
</main>
{footer()}
</body>
</html>
"""
    write("about.html", page)

# ---------------------------------------------------------------- 404
def build_404():
    icons_row = "".join(f'<a href="{a["href"]}">{icon(a, 64)}<span>{a["name"]}</span></a>' for a in APPS)
    page = f"""<!DOCTYPE html>
<!-- Built by _build/site/build.py: edit _build/site/en.json and _build/site/i18n/*.json, then run python3 _build/site/build.py -->
<html lang="en" data-built-by="lewetech-site">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title data-i="nf.title">{esc(T("nf.title"))}</title>
<meta name="robots" content="noindex">
<link rel="icon" href="/logo.png" type="image/png">
<link rel="stylesheet" href="/assets/lt.css?v={VER}">
</head>
<body>
{topbar([("/#apps", "ui.nav_apps"), ("/#contact", "ui.nav_contact")])}
<main id="main">
<section class="page-head"><div class="wrap">
<h1 data-i="nf.h1">{esc(T("nf.h1"))}</h1>
<p class="lead" data-i="nf.p">{esc(T("nf.p"))}</p>
<p style="margin-top:28px"><a class="btn btn-ink" href="/" data-i="nf.btn">{esc(T("nf.btn"))}</a></p>
</div></section>
<section class="sec tight"><div class="wrap"><div class="more">{icons_row}</div></div></section>
</main>
{footer()}
</body>
</html>
"""
    write("404.html", page)

# ---------------------------------------------------------------- helpers
def write(rel, text):
    if LANG != "en":
        rel = f"{LANG}/{rel}"
        text = text.replace('<html lang="en"', f'<html lang="{LANG}"{" dir=" + chr(34) + "rtl" + chr(34) if LANG in RTL else ""} data-fixed="{LANG}"', 1)
        for b in [""] + [f"apps/{BY[k].get('slug', k)}/" for k in PAGES]:   # links stay in the language
            for end in ('"', "#"):
                text = text.replace(f'href="/{b}{end}', f'href="/{LANG}/{b}{end}')
    p = os.path.join(ROOT, rel)
    os.makedirs(os.path.dirname(p), exist_ok=True)
    with open(p, "w", encoding="utf-8", newline="\n") as f:
        f.write(text)
    if LANG in ("en", "fi"): print("wrote", rel, len(text))

def icons():
    from PIL import Image
    out = os.path.join(ROOT, "assets", "icons"); os.makedirs(out, exist_ok=True)
    for a in APPS:
        im = Image.open(os.path.join(ROOT, a["icon"])).convert("RGBA").resize((256, 256), Image.LANCZOS)
        im.save(os.path.join(out, a["k"] + ".webp"), "WEBP", quality=90, method=6)

def sitemap():
    """sitemap-languages.xml: the pages that exist in every language. (sitemap.xml has the other pages and is edited by hand.)"""
    paths = ["/"] + [f"/apps/{BY[k].get('slug', k)}/" for k in PAGES]
    out = ['<?xml version="1.0" encoding="UTF-8"?>', '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" xmlns:xhtml="http://www.w3.org/1999/xhtml">']
    for p in paths:
        alt = "".join(f'<xhtml:link rel="alternate" hreflang="{c}" href="{SITE}{base(c)}{p}"/>' for c, _ in LANG_NAMES)
        out += [f"<url><loc>{SITE}{base(c)}{p}</loc><lastmod>{TODAY}</lastmod>{alt}</url>" for c, _ in LANG_NAMES]
    out += [f"<url><loc>{SITE}/guides/{x}</loc><lastmod>{GUIDE_DATE}</lastmod></url>" for x in [""] + [g["slug"] + ".html" for g in GUIDE.values()]]
    # Google never managed to read sitemap.xml, so the main pages are here too
    out += [f"<url><loc>{SITE}/{x}</loc><lastmod>{TODAY}</lastmod></url>" for x in ("about.html", "elevon.html", "detox/", "apps/", "llms.txt", "llms-full.txt")]
    write("sitemap-languages.xml", "\n".join(out + ["</urlset>", ""]))

def i18n():
    out = os.path.join(ROOT, "i18n"); os.makedirs(out, exist_ok=True)
    shutil.copyfile(os.path.join(HERE, "en.json"), os.path.join(out, "en.json"))
    src = os.path.join(HERE, "i18n")
    if os.path.isdir(src):
        for f in sorted(os.listdir(src)):
            if f.endswith(".json"):
                json.load(open(os.path.join(src, f), encoding="utf-8"))
                shutil.copyfile(os.path.join(src, f), os.path.join(out, f))

VER = "1"
if __name__ == "__main__":
    import hashlib
    h = hashlib.sha1()
    for f in ("assets/lt.css", "assets/lt.js"):
        h.update(open(os.path.join(ROOT, f), "rb").read())
    VER = h.hexdigest()[:8]
    icons(); i18n(); build_home(); build_about(); build_404()
    for k in PAGES: build_app(k)
    for LANG, _ in LANG_NAMES[1:]:
        CUR = json.load(open(os.path.join(HERE, "i18n", LANG + ".json"), encoding="utf-8"))
        build_home()
        for k in PAGES: build_app(k)
    LANG, CUR = "en", E
    build_guides(); sitemap()
