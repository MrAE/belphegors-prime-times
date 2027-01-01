# TODO

## Before publishing
- [ ] Replace the `YOUR-USER` placeholders in `docs/issues.json` (`repo_url`, `home_url`), then `make site` and commit `docs/`
- [ ] Turn on GitHub Pages (`main`, `/docs`) and GitHub Issues; link the site from the homepage
- [ ] Check the Masullo paragraph in issue −1 against the sources: the Vakil attribution, the "about 940 pages" figure (from Baez's post), and that it is GRH
- [ ] Optional: name the original source of the public-domain logo in the README

## Issues
- [ ] 002 (Vol. 2, No. −2, placeholder date 2027-01-01) and 003 (Vol. 3, No. −3, placeholder 2027-03-14) are in `issues/` and build, but are marked draft in `docs/issues.json`. Set the real dates (`make site` ignores drafts)
- [x] 002 main image: gold triangle with inscribed unit circle and the line x = 0, rendered with POV-Ray (`issues/002/triangle-fig.pov`; the silver version is `triangle-fig-silver.png`, swap the file name in the `.tex` to use it)
- [x] 002: EU avatarization placeholder dropped; replaced by the satellites figure (`issues/002/satellites-fig.R`, needs R package `maps`)
- [x] 002 has the "What's Real" box and QR row
- [ ] 003 needs the "What's Real" box, QR row, and proper sources (like issue −1), then a layout check
- [ ] 002: McCulloh credits the Atlantic Council for a claim but his reference list cites a Brookings report (Polyakova & Boyer, 2018); the issue repeats his attribution
- [ ] 003: replace the main-image placeholder with the Collatz tree figure (starter in `issues/003/collatz-tree.hs`; run `runghc collatz-tree.hs > collatz-tree.svg`, then `rsvg-convert -f pdf -o collatz-tree.pdf collatz-tree.svg`; add a Makefile rule once the design is settled); bring the Collatz gag back with the new day count; 003's "Day 84,500" is stale
- [ ] 002: no Collatz item (skipped on purpose)

## Numbering and naming
- [x] Volume = largest prime ≤ |issue| (Vol. 1, 2, 3, 3, 5, 5, 7, 7, 7, 7, 11, ...); computed automatically by `\BPTmasthead[date]{auto}{-N}{...}`
- [x] Tagline now rotates by issue number, not by date (issue −1 is unchanged)
- [ ] Mention the numbering rule in the README
- [x] File naming: `belphegors-prime-times-NNN` (matches the repo and title); the skill still uses the old `belphegor-prime-times-NNN` names and needs updating

## Tooling
- [ ] Update the `belphegor-prime-times-issue` skill: `issues/NNN/` layout, `make new-issue`, fact-check box, QR row, `\BPTlink`, negative issue numbers, `{auto}` volume
- [ ] Update `template/bpt-template.tex` if the numbering scheme changes

## Tagging
- [x] Truth swatches (`\BPTswatch`, `\BPTlegend`, `\BPTarticle[kind|Source]`) added to the style and used in 002: solid = real, vertical hatch = real core, horizontal hatch = real hook, empty = invented
- [ ] Use the swatches in issues −1 and 003 (−1 is live; rebuilding it picks up the new colons and swatches in its box)
- [ ] Add the swatches to the `belphegor-prime-times-issue` skill
