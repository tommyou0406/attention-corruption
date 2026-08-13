* My assembled city-year sheet. The 282 blank rows at the bottom are not observations.
import excel "$raw/panel_core.xlsx", sheet("Sheet1") firstrow clear
drop if missing(citycode) | missing(year)
assert _N == 3528
isid citycode year
bysort citycode: assert _N == 12

preserve
    keep citycode city provcode region
    bysort citycode: keep if _n == 1
    isid citycode
    save "$clean/city_crosswalk.dta", replace
restore

* Dropped here, rebuilt below from their own source files.
drop dir all sqrd sqra ratiodirect-ratioastp2 sqrratiodirect-sqrratioastp2
drop X1-X6 G1-G6
drop rail1933
drop secretary secretarycode sesex sebirth seage seedu sestartwork ///
    seexperience seseek mayor mayorcode mayorsex mayorbirth mayorage ///
    mayoredu mayorstartwork mayorexperience BE
* Empty spacer columns
drop AU BF FB FR GH GJ GW GZ HJ HX
save "$clean/panel_core.dta", replace

* Official characteristics and outcomes come from the officials workbook, coded sheet.
import excel "$raw/yearbook_officials.xlsx", sheet("编码版本 (2)") ///
    cellrange(A3:DL3531) firstrow clear
rename AU mayorseek
keep citycode year secretary secretarycode sesex sebirth seage seedu ///
    sestartwork seexperience seseek mayor mayorcode mayorsex mayorbirth ///
    mayorage mayoredu mayorstartwork mayorexperience mayorseek
assert _N == 3528
isid citycode year
save "$clean/yearbook_officials.dta", replace

* Counts sit in five-column blocks, one block per year, 2007-2018.
import excel "$raw/attention_coding.xlsx", sheet("Sheet1") ///
    cellrange(A2:BI363) clear
rename A city
rename (B G L Q V AA AF AK AP AU AZ BE) ///
    (dir2007 dir2008 dir2009 dir2010 dir2011 dir2012 ///
     dir2013 dir2014 dir2015 dir2016 dir2017 dir2018)
rename (D I N S X AC AH AM AR AW BB BG) ///
    (all2007 all2008 all2009 all2010 all2011 all2012 ///
     all2013 all2014 all2015 all2016 all2017 all2018)
rename (E J O T Y AD AI AN AS AX BC BH) ///
    (ratiodirect2007 ratiodirect2008 ratiodirect2009 ratiodirect2010 ///
     ratiodirect2011 ratiodirect2012 ratiodirect2013 ratiodirect2014 ///
     ratiodirect2015 ratiodirect2016 ratiodirect2017 ratiodirect2018)
rename (F K P U Z AE AJ AO AT AY BD BI) ///
    (ratioall2007 ratioall2008 ratioall2009 ratioall2010 ///
     ratioall2011 ratioall2012 ratioall2013 ratioall2014 ///
     ratioall2015 ratioall2016 ratioall2017 ratioall2018)
keep city dir* all* ratiodirect* ratioall*
drop if city == "【合计】" | missing(city)
reshape long dir all ratiodirect ratioall, i(city) j(year)
replace city = "山南地区" if city == "山南市"
replace city = "那曲地区" if city == "那曲市"
merge m:1 city using "$clean/city_crosswalk.dta", keep(match) nogen
assert _N == 3528
isid citycode year
rename ratiodirect ratiodirect_text
rename ratioall ratioall_text
save "$clean/attention_text.dta", replace

* The regression sheet has the later corrections. Compare it with the text-coded version.
import excel "$data/raw/panel_core.xlsx", sheet("Sheet1") firstrow clear
drop if missing(citycode) | missing(year)
keep citycode year ratiodirect ratioall ratiodp ratioap2 ratioastp2 ///
    sqrratiodirect sqrratioall sqrratiodp sqrratioap2 sqrratioastp2
isid citycode year
merge 1:1 citycode year using "$clean/attention_text.dta"
assert _merge == 3
drop _merge
assert missing(ratiodirect) == missing(ratiodirect_text)
assert missing(ratioall) == missing(ratioall_text)
* Zhenjiang 2007 and 2015 were corrected after the first round of coding.
assert abs(ratiodirect - ratiodirect_text) < 1e-7 if !missing(ratiodirect) & ///
    !(citycode == 3211 & inlist(year, 2007, 2015))
assert ratiodirect != ratiodirect_text if citycode == 3211 & inlist(year, 2007, 2015)
assert abs(ratioall - ratioall_text) < 1e-7 if !missing(ratioall)
drop dir ratiodirect_text ratioall_text
assert _N == 3528
isid citycode year
save "$clean/attention.dta", replace

* X : narrow list, G : broad list
import excel "$raw/third_front_narrow.xlsx", sheet("Sheet1") ///
    cellrange(A2:O1731) clear
keep E N
rename (E N) (start_year city)
destring start_year, replace force
keep if inrange(start_year, 1964, 1984)
generate X1 = inrange(start_year, 1964, 1971)
generate X2 = inrange(start_year, 1964, 1972)
generate X3 = inrange(start_year, 1964, 1978)
generate X4 = inrange(start_year, 1964, 1980)
generate X5 = inrange(start_year, 1964, 1983)
generate X6 = inrange(start_year, 1964, 1984)
collapse (sum) X1-X6, by(city)
isid city
save "$clean/third_front_narrow.dta", replace

import excel "$raw/third_front_broad.xlsx", sheet("Sheet1") ///
    cellrange(A2:O1994) clear
keep E N
rename (E N) (start_year city)
destring start_year, replace force
keep if inrange(start_year, 1964, 1984)
generate G1 = inrange(start_year, 1964, 1971)
generate G2 = inrange(start_year, 1964, 1972)
generate G3 = inrange(start_year, 1964, 1978)
generate G4 = inrange(start_year, 1964, 1980)
generate G5 = inrange(start_year, 1964, 1983)
generate G6 = inrange(start_year, 1964, 1984)
collapse (sum) G1-G6, by(city)
isid city
save "$clean/third_front_broad.dta", replace

use "$clean/city_crosswalk.dta", clear
merge 1:1 city using "$clean/third_front_narrow.dta"
* The catalogue covers prefectures outside the 294-city sample.
drop if _merge == 2
foreach x of varlist X1-X6 {
    replace `x' = 0 if _merge == 1
}
drop _merge
merge 1:1 city using "$clean/third_front_broad.dta"
drop if _merge == 2
foreach x of varlist G1-G6 {
    replace `x' = 0 if _merge == 1
}
drop _merge
isid citycode
save "$clean/third_front.dta", replace

* Independent count sheet, only used to check the collapse above.
import excel "$raw/third_front_counts_reference.xlsx", sheet("Sheet1") ///
    cellrange(A2:N295) clear
rename (A C D E F G H I J K L M N) ///
    (citycode X1_ref X2_ref X3_ref X4_ref X5_ref X6_ref ///
     G1_ref G2_ref G3_ref G4_ref G5_ref G6_ref)
keep citycode X1_ref-X6_ref G1_ref-G6_ref
foreach x of varlist X1_ref-X6_ref G1_ref-G6_ref {
    replace `x' = 0 if missing(`x')
}
isid citycode
save "$clean/third_front_reference.dta", replace

use "$clean/third_front.dta", clear
merge 1:1 citycode using "$clean/third_front_reference.dta"
assert _merge == 3
drop _merge
foreach x in X1 X2 X3 X4 X5 X6 G1 G2 G3 G4 G5 G6 {
    assert `x' == `x'_ref
    drop `x'_ref
}
isid citycode
save "$clean/third_front.dta", replace

* One city per row, matched on the reviewed city names.
import excel "$raw/river_slope_rail_source.xlsx", sheet("Sheet1") ///
    cellrange(A2:J299) clear
keep E J
rename (E J) (city rail1933_source)
replace city = "鄂尔多斯" if city == "鄂尔多斯市"
replace city = "山南地区" if city == "山南市"
replace city = "那曲地区" if city == "那曲市"
merge 1:1 city using "$clean/city_crosswalk.dta", keep(match) nogen
assert _N == 294
isid citycode
save "$clean/city_static_source.dta", replace

* Four cases where my panel and the railway workbook are not the same.
import excel "$raw/panel_core.xlsx", sheet("Sheet1") firstrow clear
drop if missing(citycode) | missing(year)
keep citycode year rail1933
merge m:1 citycode using "$clean/city_static_source.dta"
assert _merge == 3
drop _merge
assert rail1933 == rail1933_source if !inlist(citycode, 2108, 4603, 4604) & ///
    !(citycode == 5304 & year == 2007)
assert rail1933 == 1 & rail1933_source == 0 if citycode == 2108
assert rail1933 == 0 & missing(rail1933_source) if inlist(citycode, 4603, 4604)
assert rail1933 == 0 & rail1933_source == 1 if citycode == 5304 & year == 2007
drop rail1933_source
isid citycode year
save "$clean/city_static.dta", replace
