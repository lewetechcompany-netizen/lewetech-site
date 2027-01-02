/* Lewe Tech – language switching and the small bits of motion on lewetech.info. */
(function () {
  "use strict";
  var LANGS = [
    ["en", "English"], ["fi", "Suomi"], ["sv", "Svenska"], ["no", "Norsk"], ["da", "Dansk"],
    ["de", "Deutsch"], ["nl", "Nederlands"], ["fr", "Français"], ["es", "Español"], ["it", "Italiano"],
    ["pt", "Português"], ["pl", "Polski"], ["cs", "Čeština"], ["ro", "Română"], ["hu", "Magyar"],
    ["et", "Eesti"], ["el", "Ελληνικά"], ["ru", "Русский"], ["uk", "Українська"], ["tr", "Türkçe"],
    ["ar", "العربية"], ["he", "עברית"], ["fa", "فارسی"], ["ur", "اردو"], ["hi", "हिन्दी"],
    ["bn", "বাংলা"], ["id", "Bahasa Indonesia"], ["vi", "Tiếng Việt"], ["th", "ไทย"],
    ["zh", "简体中文"], ["zh-TW", "繁體中文"], ["ja", "日本語"], ["ko", "한국어"]
  ];
  var HAS = {}; LANGS.forEach(function (l) { HAS[l[0]] = 1; });
  var RTL = { ar: 1, he: 1, fa: 1, ur: 1 };
  var root = document.documentElement;
  var reduce = window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  var T = null; // current dictionary (null = the English text already in the page)

  function store(k, v) { try { if (v == null) localStorage.removeItem(k); else localStorage.setItem(k, v); } catch (e) {} }
  function read(k) { try { return localStorage.getItem(k); } catch (e) { return null; } }

  function pick() {
    var q = null;
    try { q = new URLSearchParams(location.search).get("lang"); } catch (e) {}
    if (q && HAS[q]) return q;
    var s = read("lt-lang"); if (s && HAS[s]) return s;
    var list = navigator.languages || [navigator.language || "en"];
    for (var i = 0; i < list.length; i++) {
      var l = String(list[i] || "").toLowerCase();
      if (/^zh-(tw|hk|mo)|^zh-hant/.test(l)) return "zh-TW";
      var b = l.split("-")[0];
      if (b === "nb" || b === "nn") b = "no";
      if (b === "iw") b = "he";
      if (HAS[b]) return b;
    }
    return "en";
  }

  // Pages that exist ready-made in every language (/fi/apps/recallo/): the address of the same page in a language.
  var fixed = root.getAttribute("data-fixed");
  function other(lang) {
    var l = document.querySelector('link[rel="alternate"][hreflang="' + lang + '"]');
    if (!l) return null;
    try {
      var q = new URLSearchParams(location.search); q.delete("lang"); q = q.toString();
      return new URL(l.href).pathname + (q ? "?" + q : "") + location.hash;
    } catch (e) { return null; }
  }

  function get(d, key) {
    return key.split(".").reduce(function (o, k) { return o == null ? o : o[k]; }, d);
  }
  function fill(el, v) {
    var app = el.getAttribute("data-app");
    return app ? v.replace("{app}", app) : v;
  }
  function apply(d, lang) {
    T = d;
    document.querySelectorAll("[data-i]").forEach(function (el) {
      var v = get(d, el.getAttribute("data-i"));
      if (typeof v === "string") el.textContent = fill(el, v);
    });
    document.querySelectorAll("[data-ia]").forEach(function (el) {
      el.getAttribute("data-ia").split(";").forEach(function (pair) {
        var p = pair.split("="), v = get(d, p[1]);
        if (typeof v === "string") el.setAttribute(p[0], fill(el, v));
      });
    });
    root.lang = lang;
    root.dir = RTL[lang] ? "rtl" : "ltr";
    document.querySelectorAll("select.lang").forEach(function (s) { s.value = lang; });
    caption(null);
  }
  function load(lang) {
    if (lang === "en" && !T) { apply({}, "en"); return; }
    fetch("/i18n/" + lang + ".json", { cache: "force-cache" })
      .then(function (r) { if (!r.ok) throw new Error(r.status); return r.json(); })
      .then(function (d) { apply(d, lang); })
      .catch(function () { /* keep the current text */ });
  }

  // language menus
  document.querySelectorAll("select.lang").forEach(function (s) {
    if (!s.options.length) LANGS.forEach(function (l) {
      var o = document.createElement("option");
      o.value = l[0]; o.textContent = l[1]; o.lang = l[0];
      s.appendChild(o);
    });
    s.addEventListener("change", function () {
      var v = s.value;
      store("lt-lang", v);
      if (other(v)) { location.href = other(v); return; }
      try {
        var u = new URL(location.href);
        if (v === "en") u.searchParams.delete("lang"); else u.searchParams.set("lang", v);
        history.replaceState(null, "", u.pathname + u.search + u.hash);
      } catch (e) {}
      load(v);
    });
  });
  var first = fixed || pick();
  if (!fixed && first !== "en" && other(first)) { location.replace(other(first)); return; }
  document.querySelectorAll("select.lang").forEach(function (s) { s.value = first; });
  if (first !== "en" && !fixed) load(first);

  // header line once the page scrolls
  var top = document.querySelector(".top");
  if (top) {
    var onScroll = function () { top.classList.toggle("scrolled", window.scrollY > 8); };
    window.addEventListener("scroll", onScroll, { passive: true }); onScroll();
  }

  // the lake: captions, parallax and the opening wipe
  var lake = document.querySelector(".lake");
  var cap = document.querySelector(".lake-cap");
  function caption(a) {
    if (!cap) return;
    cap.textContent = "";
    if (!a) {
      var hint = T && get(T, "home.lake_hint");
      cap.textContent = typeof hint === "string" ? hint : cap.getAttribute("data-hint");
      return;
    }
    var k = a.getAttribute("data-k");
    var tag = (T && get(T, "apps." + k + ".tag")) || a.getAttribute("data-tag");
    var b = document.createElement("b"); b.textContent = a.getAttribute("data-name");
    cap.appendChild(b); cap.appendChild(document.createElement("br"));
    cap.appendChild(document.createTextNode(tag));
  }
  if (lake) {
    lake.querySelectorAll(".buoy").forEach(function (a) {
      a.addEventListener("pointerenter", function () { caption(a); });
      a.addEventListener("focus", function () { caption(a); });
      a.addEventListener("pointerleave", function () { caption(null); });
      a.addEventListener("blur", function () { caption(null); });
    });
    if (!reduce && window.matchMedia("(pointer:fine)").matches) {
      var hero = lake.closest(".hero") || lake;
      var raf = 0, mx = 0, my = 0;
      hero.addEventListener("pointermove", function (e) {
        var r = lake.getBoundingClientRect();
        mx = Math.max(-1, Math.min(1, (e.clientX - (r.left + r.width / 2)) / (r.width / 2)));
        my = Math.max(-1, Math.min(1, (e.clientY - (r.top + r.height / 2)) / (r.height / 2)));
        if (!raf) raf = requestAnimationFrame(function () {
          raf = 0;
          lake.style.setProperty("--mx", mx.toFixed(3));
          lake.style.setProperty("--my", my.toFixed(3));
        });
      });
      hero.addEventListener("pointerleave", function () {
        lake.style.setProperty("--mx", 0); lake.style.setProperty("--my", 0);
      });
    }
  }
  var wipe = document.querySelector(".launch");
  if (wipe && !reduce) {
    document.addEventListener("click", function (e) {
      var a = e.target.closest && e.target.closest("a[data-launch]");
      if (!a || e.defaultPrevented || e.button !== 0 || e.metaKey || e.ctrlKey || e.shiftKey || e.altKey) return;
      e.preventDefault();
      var x = e.clientX, y = e.clientY;
      if (!e.detail) { var r = a.getBoundingClientRect(); x = r.left + r.width / 2; y = r.top + r.height / 2; }
      wipe.style.setProperty("--c", a.getAttribute("data-launch"));
      wipe.style.setProperty("--lx", x + "px");
      wipe.style.setProperty("--ly", y + "px");
      wipe.getBoundingClientRect();
      wipe.classList.add("go");
      setTimeout(function () { location.href = a.href; }, 430);
    });
    window.addEventListener("pageshow", function () { wipe.classList.remove("go"); });
  }

  // Inkbeam: the pencil traces the picture stroke by stroke
  var ink = document.querySelector(".demo-inkbeam");
  if (ink && !reduce && ink.querySelector(".ink").getTotalLength) {
    var strokes = [].slice.call(ink.querySelectorAll(".ink"));
    var lens = strokes.map(function (p) { return p.getTotalLength(); });
    var total = lens.reduce(function (x, y) { return x + y; }, 0);
    var pen = ink.querySelector(".pen"), grp = ink.querySelector(".inkg");
    strokes.forEach(function (p, i) { p.style.strokeDasharray = lens[i] + " " + lens[i]; p.style.strokeDashoffset = lens[i]; });
    var DUR = 7000, t0 = performance.now(), running = false;
    var frame = function (now) {
      var f = ((now - t0) % DUR) / DUR;
      var s = (f < 0.08 ? 0 : f > 0.7 ? 1 : (f - 0.08) / 0.62) * total, acc = 0, pt = null;
      for (var i = 0; i < strokes.length; i++) {
        var d = Math.max(0, Math.min(lens[i], s - acc));
        strokes[i].style.strokeDashoffset = lens[i] - d;
        if (!pt && s - acc <= lens[i]) pt = strokes[i].getPointAtLength(Math.max(0, s - acc));
        acc += lens[i];
      }
      if (!pt) pt = strokes[strokes.length - 1].getPointAtLength(lens[lens.length - 1]);
      pen.setAttribute("transform", "translate(" + pt.x.toFixed(1) + " " + pt.y.toFixed(1) + ")");
      grp.style.opacity = f > 0.97 ? 0 : f > 0.88 ? 1 - (f - 0.88) / 0.09 : 1;
      if (running) requestAnimationFrame(frame);
    };
    var start = function () { if (!running) { running = true; requestAnimationFrame(frame); } };
    if ("IntersectionObserver" in window) {
      new IntersectionObserver(function (es) { if (es[0].isIntersecting) start(); else running = false; }).observe(ink);
    } else start();
  }

  // Sunleak's date stamp shows today's date, like a real film camera
  var stamp = document.querySelector("[data-stamp]");
  if (stamp) {
    var d = new Date(), p = function (n) { return (n < 10 ? "0" : "") + n; };
    stamp.textContent = "'" + String(d.getFullYear()).slice(2) + " " + p(d.getMonth() + 1) + " " + p(d.getDate());
  }
})();
