# Maintaining the Codex Pulse guides

Edit the three JSON translations together. The template is in `scripts/build-site.py` and the shared stylesheet is in `docs/site.css`. From the repository root, run the following with Python 3.

```sh
python3 scripts/build-site.py
python3 -m unittest discover -s tests -p 'test_site.py'
```

Commit the generated HTML, logo and sitemap with the source changes. GitHub Pages serves the `docs` directory on `main`. Check all three canonical links after the deployment. Keep the short summary in `docs/llms.txt` in sync when features change.

The hexadecimal text file in `docs` is a public [IndexNow verification file](https://www.indexnow.org/documentation). For changed guide URLs only, use its full URL as `keyLocation` under the project path. Do not submit sibling sites or resubmit unchanged pages.
