# Cornucopia website

Static site (plain HTML and CSS, no build step), styled like the shared Promethean Works sites (Libre Baskerville headings, Greek meander dividers).

| File | Purpose |
| --- | --- |
| `index.html` | Landing page: features, build steps, stack, FAQ |
| `docs.html` | Documentation: user guide, architecture, data model, receipt scanning, formats, development |
| `style.css` | Shared styles, including the docs layout |
| `copy.js` | Adds copy buttons to code blocks |
| `assets/` | Fonts, icon and app screenshots |

Preview it with `python3 -m http.server 8423` in this folder, then open <http://localhost:8423>.

`docs.html` mirrors the Markdown pages in [`../docs/`](../docs/README.md). When you change one, update the other.
The site is published to GitHub Pages by `.github/workflows/pages.yml` when `site/**` changes on `main`.
