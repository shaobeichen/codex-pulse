"""Generate the static GitHub Pages site with python3 scripts/build-site.py."""
import json
from pathlib import Path
from html import escape
import shutil

ROOT = Path(__file__).resolve().parents[1]
DOCS = ROOT / "docs"
BASE = "https://shaobeichen.github.io/codex-pulse/"
REPO = "https://github.com/shaobeichen/codex-pulse"
REPORT = "https://github.com/Ikaleio/dubias/blob/fec1f13a4a747eddbe6b787dd07d4d70a6eb5c08/holdout/report/latest.md"
LANG = {"en": ("en", "English", "README.md"), "zh": ("zh-Hans", "简体中文", "README.zh-CN.md"),
        "ja": ("ja", "日本語", "README.ja.md")}
PATHS = {"en": "", "zh": "zh/", "ja": "ja/"}
URLS = {LANG[k][0]: BASE + path for k, path in PATHS.items()}
ALT = {**URLS, "x-default": BASE}


def page(k):
    lang, _, readme = LANG[k]
    p = json.loads((ROOT / f"scripts/site/{k}.json").read_text(encoding="utf8"))
    prefix = "../" if k != "en" else "./"
    url = URLS[lang]
    image = f"pulse-{k}.png"
    nav = "".join(f'<a lang="{code}" href="{prefix}{PATHS[key]}"' +
                  (' aria-current="page"' if key == k else '') + f'>{name}</a>'
                  for key, (code, name, _) in LANG.items())
    alternates = "\n".join(f'<link rel="alternate" hreflang="{tag}" href="{link}">' for tag, link in ALT.items())
    tags = "".join(f'<a href="#{section}">{escape(label)}</a>'
                   for section, label in zip(("check", "test", "fingerprint"), p["tags"]))
    schema = {"@context": "https://schema.org", "@graph": [
        {"@type": "SoftwareApplication", "@id": BASE + "#app", "name": "Codex Pulse", "url": url,
         "description": p["intro"], "keywords": p["tags"], "inLanguage": lang, "applicationCategory": "DeveloperApplication",
         "operatingSystem": ["macOS 13+", "Windows 10/11 x64 (preview)"],
         "screenshot": BASE + image, "license": REPO + "/blob/main/LICENSE",
         "downloadUrl": REPO + "/releases/latest", "sameAs": REPO},
        {"@type": "FAQPage", "inLanguage": lang, "url": url + "#faq", "mainEntity": [
            {"@type": "Question", "name": q, "acceptedAnswer": {"@type": "Answer", "text": a}}
            for q, a in p["questions"]]},
        {"@type": "TechArticle", "headline": p["example"], "url": url + "#test",
         "inLanguage": lang, "keywords": p["tags"], "about": {"@id": BASE + "#app"},
         "articleBody": " ".join([p["exampleIntro"], p["prompt"], p["expected"],
                                  "[273, 159, 105, 51]", p["interpret"]]),
         "citation": REPO + "/blob/main/plugins/codex-pulse/pulse.py"}]}
    cases = "".join(f'<article><b>0{i}</b><h3>{title}</h3><p>{body}</p></article>'
                    for i, (title, body) in enumerate(p["cases"], 1))
    faq = "".join(f'<details><summary>{q}</summary><p>{a}</p></details>' for q, a in p["questions"])
    return f'''<!doctype html>
<!-- Generated from scripts/site/{k}.json by scripts/build-site.py -->
<html lang="{lang}">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>{escape(p["title"])}</title>
<meta name="description" content="{escape(p['intro'])}">
<link rel="canonical" href="{url}">
{alternates}
<meta property="og:type" content="website">
<meta property="og:site_name" content="Codex Pulse">
<meta property="og:title" content="{escape(p['title'])}">
<meta property="og:description" content="{escape(p['intro'])}">
<meta property="og:url" content="{url}">
<meta property="og:image" content="{BASE}{image}">
<meta property="og:image:alt" content="{p["alt"]}">
<meta name="twitter:card" content="summary_large_image">
<link rel="icon" href="{prefix}pulse.png">
<link rel="stylesheet" href="{prefix}site.css">
<link rel="sitemap" type="application/xml" href="{BASE}sitemap.xml">
<script type="application/ld+json">{json.dumps(schema, ensure_ascii=False, indent=2)}</script>
</head>
<body>
<header><a class="brand" href="{prefix}{PATHS[k]}"><img src="{prefix}pulse.png" width="36" height="36" alt="">Codex Pulse</a>
<nav>{nav}</nav><a href="{REPO}">GitHub ↗</a></header>
<main>
<section class="hero">
<div><small>macOS 13+　/　Windows 10 &amp; 11 x64</small>
<h1>{p["heading"]}</h1><p>{p["intro"]}</p>
<div class="links"><a class="primary" href="#install">{p["start"]} ↓</a><a href="#check">{p["guide"]} →</a></div></div>
<figure><img src="{prefix}{image}" width="708" height="536" alt="{p["alt"]}"><figcaption>{p["caption"]}</figcaption></figure>
</section>
<section id="check"><div class="topics">{tags}</div><h2>{p["check"]}</h2><div class="cases">{cases}</div></section>
<section id="test"><h2>{p["example"]}</h2><p>{p["exampleIntro"]}</p>
<div class="copy"><code>{escape(p["prompt"])}</code><button type="button" aria-live="polite" hidden>{p["copyPrompt"]}</button></div>
<strong>{p["expected"]}</strong> <code>[273, 159, 105, 51]</code>
<p>{p["interpret"]}</p><a href="{REPO}/blob/main/plugins/codex-pulse/pulse.py">{p["ref"]} ↗</a></section>
<section id="fingerprint"><h2>{p["evidence"]}</h2><p>{p["answer"]}</p><p>{p["study"]}</p>
<div class="links"><a href="{REPORT}">{p["report"]} ↗</a><a href="{REPO}/blob/main/scripts/check-holdout.py">{p["reproduce"]} ↗</a><a href="{REPO}/blob/main/docs/fingerprint.md">{p["method"]} ↗</a></div></section>
<section id="install"><h2>{p["install"]}</h2><ol><li>{p["steps"][0]}
<div class="copy"><code>{REPO}.git</code><button type="button" aria-live="polite" hidden>{p["copy"]}</button></div></li>
<li>{p["steps"][1]}</li></ol>
<div class="links"><a href="{REPO}/blob/main/{readme}#installer">{p["tutorial"]} ↗</a><a href="{REPO}/releases/latest">{p["direct"]} ↗</a></div></section>
<section id="faq"><h2>{p["faq"]}</h2>{faq}<div class="links"><a href="https://status.openai.com/">{p["status"]} ↗</a></div></section>
</main>
<footer><span>{p["note"]}</span><a href="{REPO}/blob/main/LICENSE">GPL-2.0-only</a></footer>
<script>
for (const button of document.querySelectorAll(".copy button")) {{
  if (!navigator.clipboard) break;
  const code = button.previousElementSibling, label = button.textContent;
  button.hidden = false;
  button.onclick = async () => {{
    try {{
      await navigator.clipboard.writeText(code.textContent);
      button.textContent = "{p['done']}";
      setTimeout(() => button.textContent = label, 1800);
    }} catch {{
      window.getSelection().selectAllChildren(code);
    }}
  }};
}}
</script></body></html>
'''


if __name__ == "__main__":
    shutil.copyfile(ROOT / "plugins/codex-pulse/assets/pulse.png", DOCS / "pulse.png")
    (DOCS / ".nojekyll").touch()
    entries = []
    for key, path in PATHS.items():
        dest = DOCS / path
        dest.mkdir(exist_ok=True)
        (dest / "index.html").write_text(page(key), encoding="utf8")
        entries.append(f"  <url><loc>{BASE}{path}</loc></url>")
    (DOCS / "sitemap.xml").write_text(
        '<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n'
        + "\n".join(entries) + "\n</urlset>\n", encoding="utf8")
