#!/usr/bin/env python3
"""Checks that every _build/site/i18n/<lang>.json has exactly the keys of en.json."""
import json, os, sys, re
HERE = os.path.dirname(os.path.abspath(__file__))
EN = json.load(open(os.path.join(HERE, "en.json"), encoding="utf-8"))
LANGS = "fi sv no da de nl fr es it pt pl cs ro hu et el ru uk tr ar he fa ur hi bn id vi th zh zh-TW ja ko".split()
SAME_OK = {"home.f_play", "anim.front", "nf.title"}

def walk(e, t, path, probs):
    if isinstance(e, dict):
        if not isinstance(t, dict): probs.append(f"{path}: not an object"); return
        for k in e:
            if k not in t: probs.append(f"{path}.{k}: missing")
            else: walk(e[k], t[k], f"{path}.{k}".strip("."), probs)
        for k in t:
            if k not in e: probs.append(f"{path}.{k}: extra")
    elif isinstance(e, list):
        if not isinstance(t, list) or len(t) != len(e): probs.append(f"{path}: list length"); return
        for i, (a, b) in enumerate(zip(e, t)): walk(a, b, f"{path}.{i}", probs)
    else:
        if not isinstance(t, str) or not t.strip(): probs.append(f"{path}: empty"); return
        if "{app}" in e and "{app}" not in t: probs.append(f"{path}: lost {{app}}")
        for m in [x.rstrip(".") for x in re.findall(r"[\w.]+@[\w.]+", e)]:
            if m not in t: probs.append(f"{path}: lost {m}")
        for num in re.findall(r"\d+", e):
            if num not in re.sub(r"[٠-٩۰-۹]", "", t) and num not in t: probs.append(f"{path}: number {num}?")
        if t == e and path not in SAME_OK and len(e) > 12: probs.append(f"{path}: same as English")

bad = 0
only = sys.argv[1:] or LANGS
for l in only:
    p = os.path.join(HERE, "i18n", l + ".json")
    if not os.path.exists(p): print(l, "MISSING FILE"); bad += 1; continue
    try: t = json.load(open(p, encoding="utf-8"))
    except Exception as ex: print(l, "JSON ERROR", ex); bad += 1; continue
    probs = []; walk(EN, t, "", probs)
    if probs: bad += 1
    print(l, "ok" if not probs else "\n  " + "\n  ".join(probs))
sys.exit(1 if bad else 0)
