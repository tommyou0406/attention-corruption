* Each using file already passed its own key check in 01_clean.do.
use "$clean/panel_core.dta", clear

merge 1:1 citycode year using "$clean/yearbook_officials.dta"
assert _merge == 3
drop _merge

merge 1:1 citycode year using "$clean/attention.dta"
assert _merge == 3
drop _merge

merge m:1 citycode using "$clean/third_front.dta"
assert _merge == 3
drop _merge

merge 1:1 citycode year using "$clean/city_static.dta"
assert _merge == 3
drop _merge

merge m:1 citycode using "$raw/legacy_city_classifications.dta"
assert _merge == 3
drop _merge

* 11th, 12th and 13th FYP
generate fyp11 = inrange(year, 2007, 2010)
generate fyp12 = inrange(year, 2011, 2015)
generate fyp13 = inrange(year, 2016, 2018)
generate delta = X2 - X1
generate delta2 = X3 - X1

foreach x in X1 delta2 {
    generate `x'fyp11 = `x' * fyp11
    generate `x'fyp12 = `x' * fyp12
    generate `x'fyp13 = `x' * fyp13
}
generate rail1933fp11 = rail1933 * fyp11
generate rail1933fp12 = rail1933 * fyp12
generate rail1933fp13 = rail1933 * fyp13

foreach y of numlist 2007/2018 {
    generate year`y' = year == `y'
}

* Not on the list means not in the category, so the merge misses are 0
replace zaiqu1 = 0 if missing(zaiqu1)
replace zaiqu2 = 0 if missing(zaiqu2)
replace zaiqu3 = 0 if missing(zaiqu3)

label variable seseek "Downfall of Prefectural Party Secretary"
label variable mayorseek "Downfall of Mayor"
label variable ratiodp "Direct_attention"
label variable sqrratiodp "Direct_attention^2"
label variable ratioastp2 "Overall_attention2"
label variable sqrratioastp2 "Overall_attention2^2"
label variable ratiodirect "Direct_Attention2"
label variable sqrratiodirect "Direct_Attention2^2"
label variable ratioall "Overall_Attention"
label variable sqrratioall "Overall_Attention^2"
label variable ratioap2 "Overall_Attention3"
label variable sqrratioap2 "Overall_Attention3^2"

assert _N == 3528
isid citycode year
bysort citycode: assert _N == 12
quietly levelsof citycode
assert r(r) == 294
save "$clean/analysis_final.dta", replace
