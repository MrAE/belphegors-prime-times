# TODO

## Before publishing
- [ ] Replace the `YOUR-USER` placeholders in `docs/issues.json` (`repo_url`, `home_url`), then `make site` and commit `docs/`
- [ ] Turn on GitHub Pages (`main`, `/docs`) and GitHub Issues; link the site from the homepage
- [ ] Check the Masullo paragraph in issue −1 against the sources: the Vakil attribution, the "about 940 pages" figure (from Baez's post), and that it is GRH
- [ ] Optional: name the original source of the public-domain logo in the README

## Issues
- [ ] Issues 002 and 003: re-date (both are currently earlier than issue −1), fix 003's masthead number, move into `issues/002/` and `issues/003/`, add to `docs/issues.json` as drafts
- [ ] Collatz gag: day count must advance consistently between issues (−1 says 84,000; old 003 says 84,500). May be replaced next issue

## Numbering and naming
- [ ] Volumes: decided that a new volume starts at each prime (Vol. 1 = No. −1 alone; Vol. 2 starts at −2, Vol. 3 at −3, Vol. 4 at −5, Vol. 5 at −7, Vol. 6 at −11, ...). Still to do: have the template work out Vol. from the issue number, and note the rule in the README
- [ ] Decide on file naming (`issue-001.tex` vs the current `belphegor-prime-times-001.tex`); the Makefile and `build-site.py` need a small change if it moves

## Tooling
- [ ] Update the `belphegor-prime-times-issue` skill: `issues/NNN/` layout, `make new-issue`, fact-check box, QR row, `\BPTlink`, negative issue numbers
- [ ] Update `template/bpt-template.tex` if the numbering scheme changes
