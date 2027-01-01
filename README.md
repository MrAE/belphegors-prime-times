# Belphegor's Prime Times

*"The idea was free. The labour is yours."*

A satirical mathematics newspaper, written in the voice of Belphegor, the demon of
sloth and invention, who takes credit for every good idea and leaves the labour to
mathematicians.

Each issue is a two-page, three-column broadsheet typeset in XeLaTeX. The lead story is
built on a **real paper or result**, presented earnestly and correctly. Almost everything
else (commentary, op-eds, "In Brief" items, classifieds, bylines) is **invented**.

## What's real and what isn't

Treat anything not clearly tied to a cited source as fiction.

Every issue ends with a **"What's Real in This Issue?"** box. Each item is tagged
*real*, *part real* or *fake*, and a row of QR codes links to the real sources
(clickable in the PDF). If you're still unsure about something, ask the editor: **MrÆ**.

## Issues

| No. | Date | Lead story |
|---|---|---|
| −1 (`issues/001`) | 26 December 2026 | Alpöge's Lean proof of the Riemann hypothesis |

Each issue comes in two versions: the full edition with the paper background, and a
`-print` edition with a plain white page and a light logo, for printing without using
up the ink.

## Repository layout

| Path | Contents |
|---|---|
| `issues/NNN/` | One folder per issue: the `.tex`, its figure scripts (`*.R`), figure PDFs, and the built PDFs |
| `style/` | `bpt-style.sty` and shared assets (logos, background tiles) |
| `template/` | `bpt-template.tex`, a blank issue |
| `docs/` | The website: landing page, disclaimer and issue archive |
| `build-site.py` | Generates `docs/index.html` from `docs/issues.json` |
| `Makefile` | Build rules |

## Building

Requires XeLaTeX with TikZ and `qrcode`, plus R (base graphics only) for regenerating figures.

```
make                 # every issue
make newest          # highest-numbered issue only
make issue-001       # one issue
make print           # no-background versions
make figures         # re-run the R figure scripts
make new-issue N=002 # scaffold issues/002/ from the template
make site            # build published issues and regenerate docs/
```

The newest issue is chosen by folder number, not file timestamp.

## Numbering

Issues are numbered −1, −2, −3, … (the folder is `issues/001`, `issues/002`, …). The
volume changes whenever the absolute value of the issue number is prime, and the volume
label is the largest prime not exceeding it (1 for issue −1). So the volumes run
1, 2, 3, 5, 7, 11, 13, …:

| Issues | −1 | −2 | −3, −4 | −5, −6 | −7 … −10 | −11, −12 | −13 … −16 |
|---|---|---|---|---|---|---|---|
| Volume | 1 | 2 | 3 | 5 | 7 | 11 | 13 |

In the `.tex`, write `\BPTmasthead[date]{auto}{-N}{display date}{price}` and the volume is
worked out for you. The tagline under the title rotates with the issue number.

## Anatomy of an issue

Issues use the macros in `style/bpt-style.sty`:

- **Masthead** with a date-driven tagline that rotates weekly through six slogans
- **Banner headline**, **lead article** with drop cap and pull quote, and a **figure**
- **Analysis and Commentary** (satire), **In Brief**, and **Classifieds**
- The **fact-check box** with QR codes

Style options: `greypaper` (aged paper with coffee stains), `newsiefonts`, and
`nobackground` (used by the print builds).

## Figures

Figure scripts live beside the issue they illustrate and are plain base R. For issue −1:

- `riemann-fig.R` plots Hardy's Z-function along the critical line, with zeros of the zeta function marked.
- `a117966-fig.R` plots OEIS A117966, included for reasons the caption declines to explain.

## Licensing

This repository has two licenses, depending on what a file is.

| What | License | File |
|---|---|---|
| **The newsletter**: issue text, bylines, jokes, classifieds, figures and built PDFs (`issues/`), and the website text (`docs/`) | [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/) | `LICENSE` |
| **The code**: `Makefile`, `style/bpt-style.sty`, `template/`, `build-site.py`, the figure scripts (`issues/*/*.R`), `docs/style.css` | [MIT](https://opensource.org/license/mit) | `LICENSE-CODE` |

In short: you may share and remix the newsletter with credit, **not for commercial
purposes**, and under the same license. You may use the code for anything, including
commercially, as long as the copyright notice stays.

The logo (`style/bpt-logo-*.png`) is derived from a public-domain image. The coloured
backgrounds added to it are decoration and are offered under the same terms as the rest of
the newsletter, but the underlying image remains in the public domain.

Facts, theorems and sources cited in the issues belong to their original authors and are
not covered by either license. If you reuse an issue, keep the "What's Real in This Issue?"
box, since it is what tells readers which parts are fiction.

## Editor

Questions, corrections and confusion: **MrÆ**.

## Reading the swatches

Each piece carries a small square at the right end of its byline, after the source. Ink density tracks truth: solid means real, vertical hatch means a real core under satirical framing, horizontal hatch means invented news on a real hook, and empty means invented. The "What's Real in This Issue?" box repeats the legend and lists the sources.
