# Superior Attention and Local Government Officials' Behavior

Stata code for the paper (with Hanzhi Deng, draft under revision). It builds a
294-city prefecture-year panel for 2007–2018 from six raw sources and produces
every table and figure.

The data isn't here. Most of it is hand-coded — the attention measure comes from
reading 339 provincial government work reports — and the paper isn't out yet, so
I'd rather not put it up until then. That means you can't run this as it stands. 
It's here to show how the pipeline is put together.

## How it fits together

Everything runs from `00_master.do`, which sets one path and then calls the rest
in order.

| File | What it does |
|---|---|
| `01_clean.do` | Cleans my assembled panel, the officials workbook, the report counts, the Third-Front lists, and the railway source |
| `02_merge.do` | Merges everything and builds the analysis variables |
| `03_setup.do` | Sets the four variable lists used by every table |
| `04_validate.do` | Checks the key, the dimensions, the squared terms, and the interactions |
| `05_descriptives.do` – `11_figures.do` | Tables 1 and 3–17, and Figure 1 |

## The cleaning code is the part worth looking at

`01_clean.do` is where most of the work is. Six sources go in — my assembled
panel, the officials database, the hand-coded report counts, two Third-Front
enterprise lists, and a city-level railway file — and a 294-city panel comes out.

The personnel fields and both rent-seeking outcomes come from the coded sheet of
`yearbook_officials.xlsx`.

`attention_coding.xlsx` has the hand-coded counts from provincial government work
reports; the code reshapes them from wide to long. I keep the 339 source
documents so the coding can be checked by hand. Worth saying clearly: the code
starts from the coded workbook and never reads the Word files, so the counts
themselves aren't reproducible by running this.

The two Third-Front files are enterprise lists. The code collapses them to city
level and then checks the resulting `X1–X6` and `G1–G6` counts against a separate
summary sheet before anything gets merged. The 1933 railway indicator gets the
same treatment — cleaned on its own, checked against my panel, then merged.

Every source gets a key check before it's merged, and the final file has to come
out at 3,528 observations, 294 cities, 12 years.

Where a rebuilt variable disagrees with what my panel already had, the code
asserts the disagreement rather than quietly picking a side. There are four such
cases in the railway data — Yingkou, Sansha, Danzhou, and Yuxi in 2007 — and one
of them (Yuxi) is a typo on my side that I've left in because this version has to
match what was submitted. Same for attention: the counts agree everywhere except
Zhenjiang in 2007 and 2015, where I'd revised the numbers by hand and never went
back to the coding sheet.

City names are their own problem. Shannan and Nagqu were renamed partway through
the sample, Ordos is missing a character in one source, and half the sheets carry
trailing spaces you can't see. Everything is matched on `citycode`, never on
names.

My assembled panel is still doing real work here. The economic variables, the
derived codings, and a few controls only exist there, because their original
source sheets aren't in the archive. Attention, the Third-Front counts, the
personnel fields, and the railway variable are rebuilt from their own sources.

## Sample sizes

The panel is balanced at 3,528 rows, but the regressions are much smaller.
Complete controls cover 2,469 rows because `investgdp2` is missing in 2007–2008.
City fixed effects in a Probit then drop cities with no variation in the outcome,
which brings the full model down to 1,489. A linear probability version would
keep most of those and should probably go in the appendix.

## Tables and figures

`esttab` writes to `output/tables/` in both `.rtf` and `.tex`, with `b(3) se(3)`.

The tables in the paper are these outputs with the formatting done by hand —
column grouping, headers, notes. All the numbers come from the code.

## What I couldn't rebuild

The original city list I used to code poverty counties and the 32 centrally
managed prefectures isn't in the archive. Those two fields survive in
`legacy_city_classifications.dta`, which the code reads as a given input rather
than rebuilding.

Two corrections also stay as they are, since this version has to match what was
submitted. The indexed attention sheet corrects Zhenjiang in 2007 and 2015, and
the railway workbook disagrees with my panel on Yingkou, Sansha, and Danzhou
throughout, plus Yuxi in 2007. Rather than quietly picking a side, the cleaning
code asserts each of these, so anyone re-running it sees them.

## Software

Stata/SE 16.0, with `ftools`, `reghdfe`, `winsor2`, `estout`, `ranktest`, and
`ivreg2`. The master file installs whatever's missing from SSC. SSC has no
lockfile, so if a package update ever changes a number, check the log against the
paper before changing anything.

## Citing

Ou, Shenghua and Hanzhi Deng (2026). "Help or Grab? Superior Attention and Local
Officials' Trade-off." Draft available upon request.
