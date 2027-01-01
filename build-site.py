#!/usr/bin/env python3
"""build-site.py -- regenerate docs/index.html for Belphegor's Prime Times.

Reads docs/issues.json, copies each issue's PDFs into docs/issues/<id>/,
renders a cover thumbnail (page 1) if missing or out of date, and writes a
static, JavaScript-free docs/index.html with the newest issue first.
Standard library only.  Covers are rendered with the first of these that is
installed: poppler's `pdftoppm`, PyMuPDF (`pip install pymupdf`), MuPDF's
`mutool`, Ghostscript (`gs`), or ImageMagick (`magick`).  If none is found the
existing cover.jpg is kept, or the issue is listed without a cover image.

Usage:  python3 build-site.py            (run from the repo root)
Issues marked  "draft": true  are skipped.
"""
import html, json, shutil, subprocess, sys
from shutil import which
from pathlib import Path

ROOT = Path(__file__).resolve().parent
DOCS = ROOT / "docs"
cfg = json.loads((DOCS / "issues.json").read_text(encoding="utf-8"))
site = cfg["site"]
issues = [i for i in cfg["issues"] if not i.get("draft")]
issues.sort(key=lambda i: (i["date"], i["id"]), reverse=True)      # newest first

esc = html.escape


def cover(issue):
    out = DOCS / "issues" / issue["id"]
    out.mkdir(parents=True, exist_ok=True)
    for key in ("pdf", "print"):
        if issue.get(key):
            src = ROOT / issue[key]
            if not src.exists():
                sys.exit(f"missing {src} -- run `make site` first")
            shutil.copy2(src, out / src.name)
    pdf = out / Path(issue["pdf"]).name
    jpg = out / "cover.jpg"
    if not jpg.exists() or jpg.stat().st_mtime < pdf.stat().st_mtime:
        if not render_cover(pdf, jpg):
            print(f"warning: no PDF renderer found; cover for issue {issue['id']} "
                  "not (re)made. Install poppler (pdftoppm) or `pip install pymupdf`.",
                  file=sys.stderr)
    return f"issues/{issue['id']}/cover.jpg" if jpg.exists() else None


def render_cover(pdf, jpg):
    """Render page 1 of pdf to jpg (about 90 dpi).  Returns True on success."""
    if which("pdftoppm"):
        subprocess.run(["pdftoppm", "-jpeg", "-jpegopt", "quality=82", "-r", "90",
                        "-f", "1", "-l", "1", "-singlefile", str(pdf),
                        str(jpg.with_suffix(""))], check=True)
        return True
    try:
        import fitz                                    # PyMuPDF
        with fitz.open(pdf) as doc:
            doc[0].get_pixmap(dpi=90).save(str(jpg), jpg_quality=82)
        return True
    except ImportError:
        pass
    if which("mutool"):
        subprocess.run(["mutool", "draw", "-r", "90", "-o", str(jpg), str(pdf), "1"], check=True)
        return True
    if which("gs"):
        subprocess.run(["gs", "-q", "-dNOPAUSE", "-dBATCH", "-dFirstPage=1", "-dLastPage=1",
                        "-sDEVICE=jpeg", "-dJPEGQ=82", "-r90", f"-sOutputFile={jpg}", str(pdf)],
                       check=True)
        return True
    if which("magick"):
        subprocess.run(["magick", "-density", "90", f"{pdf}[0]", "-quality", "82", str(jpg)],
                       check=True)
        return True
    return False


def card(issue, n):
    c = cover(issue)
    iid = issue["id"]
    img = (f'''<img src="{c}" width="360" height="466" loading="lazy"
             alt="First page of {esc(issue["label"])}, dated {esc(issue["display_date"])}">'''
           if c else "")
    links = [f'<a class="btn" href="issues/{iid}/{esc(Path(issue["pdf"]).name)}">Read the issue (PDF)</a>']
    if issue.get("print"):
        links.append(f'<a class="btn ghost" href="issues/{iid}/{esc(Path(issue["print"]).name)}">'
                     "Print version (no background)</a>")
    srcs = "".join(f'<li><a href="{esc(s["url"])}">{esc(s["title"])}</a></li>'
                   for s in issue.get("sources", []))
    srcs = f'<details><summary>Real sources</summary><ul>{srcs}</ul></details>' if srcs else ""
    latest = '<span class="flag">Latest</span>' if n == 0 else ""
    return f"""
    <article class="issue">
      <a class="cover" href="issues/{iid}/{esc(Path(issue["pdf"]).name)}">
        {img}
      </a>
      <div class="meta">
        <p class="kicker">{latest}{esc(issue["label"])} &middot; {esc(issue["display_date"])}</p>
        <h3>{esc(issue["headline"])}</h3>
        <p>{esc(issue["blurb"])}</p>
        <p class="actions">{"".join(links)}</p>
        {srcs}
      </div>
    </article>"""


cards = "\n".join(card(i, n) for n, i in enumerate(issues)) or \
    "<p>No issues yet. Belphegor is thinking about it.</p>"

page = f"""<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{esc(site["title"])}</title>
<meta name="description" content="A satirical mathematics newspaper. Lead stories rest on real papers; nearly everything else is invented.">
<link rel="preconnect" href="https://fonts.googleapis.com">
<link href="https://fonts.googleapis.com/css2?family=EB+Garamond:ital,wght@0,400;0,600;1,400&family=UnifrakturMaguntia&display=swap" rel="stylesheet">
<link rel="stylesheet" href="style.css">
</head>
<body>
<header class="masthead">
  <p class="home"><a href="{esc(site["home_url"])}">&larr; Back to the homepage</a></p>
  <h1>{esc(site["title"])}</h1>
  <p class="tagline">{esc(site["tagline"])}</p>
  <p class="price">Price: $6.66 if unread</p>
</header>

<main>
  <section class="disclaimer" aria-labelledby="disc">
    <h2 id="disc">A Word from Belphegor, Patron of Ingenious Inventions</h2>
    <p><em>{esc(site["title"])}</em> is a newspaper of mathematical satire. I have,
    in my customary way, arranged for someone else to write it.</p>
    <p>Each issue is built around a real paper or result, and the lead story is
    meant to be told straight. The mathematics is stated as accurately as we can
    manage, and the source is credited. Nearly everything else is invented: the
    columnists, the correspondents, the institutions, the op-eds, the In Brief
    items, the classifieds, and a good share of the pull quotes. Most of the
    bylines belong to nobody.</p>
    <p>I know this is hard to tell from the outside. So here is the rule:
    <strong>if it is not clearly tied to a cited source, assume it is
    fiction.</strong> Every issue ends with a <em>What&rsquo;s Real in This
    Issue?</em> box that says which parts are real, which are real but spun, and
    which are mine, with QR codes to the real sources. Each piece also wears a
    small square by its byline: the more ink, the more real.</p>
    <p>This is not peer-reviewed and not a news source. Do not cite it, and do not
    repeat anything from it without checking the original. Confused about what is
    real, found a mistake, or think a made-up name describes you? Ask the editor,
    <strong>{esc(site["editor"])}</strong>, by
    <a href="{esc(site["repo_url"])}/issues/new">opening an issue</a> on this
    project&rsquo;s GitHub page.</p>
    <p class="sig">Reading is free, as are the mathematics. The labour, as ever, is yours.</p>
  </section>

  <section aria-labelledby="issues">
    <h2 id="issues">The Issues <span class="sub">(newest first)</span></h2>
{cards}
  </section>
</main>

<footer>
  <p>Satire. Lead stories rest on real, credited sources; nearly everything else,
  including most names and quotes, is invented. Not peer-reviewed.
  Belphegor accepts no liability and has already left.</p>
  <p><a href="{esc(site["repo_url"])}">Source on GitHub</a></p>
</footer>
</body>
</html>
"""
(DOCS / "index.html").write_text(page, encoding="utf-8")
print(f"wrote docs/index.html with {len(issues)} issue(s)")
