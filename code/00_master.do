* Only line to change when the folder moves.
version 16.0
clear all
set more off
set varabbrev off
global root "/path-to-project"
global code "$root/code"
global data "$root/data"
global raw "$data/raw"
global clean "$data/clean"
global tables "$root/output/tables"
global figures "$root/output/figures"
global logs "$root/logs"
capture mkdir "$root/output"
capture mkdir "$clean"
capture mkdir "$tables"
capture mkdir "$figures"
capture mkdir "$logs"
foreach p in ftools reghdfe winsor2 estout ranktest ivreg2 {
    capture which `p'
    if _rc ssc install `p', replace
}
capture log close _all
log using "$logs/master.log", text replace
do "$code/01_clean.do"
do "$code/02_merge.do"
do "$code/03_setup.do"
do "$code/04_validate.do"
do "$code/05_descriptives.do"
do "$code/06_baseline.do"
do "$code/07_exogeneity_iv.do"
do "$code/08_robustness_placebo.do"
do "$code/09_heterogeneity.do"
do "$code/10_mechanisms.do"
do "$code/11_figures.do"
display "Done. Tables in $tables, figures in $figures."
log close
