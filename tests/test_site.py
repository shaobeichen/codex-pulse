"""Check the published guide sources without network access or third-party packages."""
import json
from pathlib import Path
import runpy
import unittest
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
DOCS = ROOT / 'docs'
site = runpy.run_path(str(ROOT / 'scripts/build-site.py'))


class SiteTest(unittest.TestCase):
    def test_generated_guides(self):
        for key, path in site['PATHS'].items():
            with self.subTest(key=key):
                page = (DOCS / path / 'index.html').read_text(encoding='utf8')
                self.assertEqual(page, site['page'](key))
                url = site['BASE'] + path
                self.assertIn(f'<link rel="canonical" href="{url}">', page)
                for lang, target in site['ALT'].items():
                    self.assertIn(f'hreflang="{lang}" href="{target}"', page)
                data = json.loads(page.split('<script type="application/ld+json">')[1].split('</script>')[0])
                self.assertEqual(data['@graph'][0]['url'], url)
                for q in data['@graph'][1]['mainEntity']:
                    self.assertIn('<summary>' + q['name'] + '</summary>', page)
                    self.assertIn('<p>' + q['acceptedAnswer']['text'] + '</p>', page)
                self.assertTrue((DOCS / f'pulse-{key}.png').is_file())
                readme = ROOT / site['LANG'][key][2]
                self.assertIn(url + '#check', readme.read_text(encoding='utf8'))

    def test_examples_use_real_pulse_rules(self):
        rules = runpy.run_path(str(ROOT / "plugins/codex-pulse/pulse.py"))
        for key in site["LANG"]:
            with self.subTest(language=key):
                content = json.loads((ROOT / f"scripts/site/{key}.json").read_text("utf8"))
                page = site["page"](key)
                example = page.split('<section id="test">')[1].split('</section>')[0]
                answer = example.split('<code>')[-1].split('</code>')[0]
                self.assertIn(content['prompt'], example)
                checks = rules["rules_for"](content["prompt"])
                self.assertIn("probe", checks)
                self.assertFalse(rules["violations"](checks, answer))
                self.assertTrue(rules["violations"](checks, "[]"))
                for tag in content["tags"]:
                    self.assertIn(f">{tag}</a>", page)
                self.assertIn('<code>' + site["REPO"] + '.git</code>', page)
                self.assertIn('id="test"', page)

    def test_discovery(self):
        locations = ET.parse(DOCS / 'sitemap.xml').findall('.//{*}loc')
        self.assertCountEqual([loc.text for loc in locations], site['URLS'].values())
        summary = (DOCS / 'llms.txt').read_text(encoding='utf8')
        for url in site['URLS'].values():
            self.assertIn(f'({url})', summary)
        self.assertEqual((DOCS / 'pulse.png').read_bytes(),
                         (ROOT / 'plugins/codex-pulse/assets/pulse.png').read_bytes())
