use "$clean/analysis_final.dta", clear
eststo clear

foreach attention in dp astp2 {
    if "`attention'" == "dp" {
        local x ratiodp
        local x2 sqrratiodp
    }
    else {
        local x ratioastp2
        local x2 sqrratioastp2
    }

    * Four-region split
    forvalues region = 1/4 {
        eststo t11_`attention'_r`region': quietly probit seseek `x' `x2' $CONTROLS i.year i.citycode if region == `region', vce(cluster secretarycode)
        eststo su11_`attention'_r`region': quietly probit seseek `x' `x2' $CONTROLS i.year ib1.citycode if region == `region'
    }
    quietly suest su11_`attention'_r1 su11_`attention'_r2 su11_`attention'_r3 su11_`attention'_r4, vce(cluster secretarycode)
    local m1 su11_`attention'_r1_seseek
    local m2 su11_`attention'_r2_seseek
    local m3 su11_`attention'_r3_seseek
    local m4 su11_`attention'_r4_seseek
    test ///
        ([`m1']_b[`x'] = [`m2']_b[`x']) ///
        ([`m1']_b[`x'] = [`m3']_b[`x']) ///
        ([`m1']_b[`x'] = [`m4']_b[`x']) ///
        ([`m2']_b[`x'] = [`m3']_b[`x']) ///
        ([`m2']_b[`x'] = [`m4']_b[`x']) ///
        ([`m3']_b[`x'] = [`m4']_b[`x']) ///
        ([`m1']_b[`x2'] = [`m2']_b[`x2']) ///
        ([`m1']_b[`x2'] = [`m3']_b[`x2']) ///
        ([`m1']_b[`x2'] = [`m4']_b[`x2']) ///
        ([`m2']_b[`x2'] = [`m3']_b[`x2']) ///
        ([`m2']_b[`x2'] = [`m4']_b[`x2']) ///
        ([`m3']_b[`x2'] = [`m4']_b[`x2'])
    display "Table 11 `attention' Wald p-value: " r(p)

    * 2012 break
    eststo t12_`attention'_pre_q: quietly probit seseek `x' `x2' $CONTROLS i.year i.citycode if year <= 2012, vce(cluster secretarycode)
    eststo t12_`attention'_pre_l: quietly probit seseek `x' $CONTROLS i.year i.citycode if year <= 2012, vce(cluster secretarycode)
    eststo t12_`attention'_post: quietly probit seseek `x' `x2' $CONTROLS i.year i.citycode if year > 2012, vce(cluster secretarycode)
    eststo su12_`attention'_pre: quietly probit seseek `x' `x2' $CONTROLS year2007 year2008 year2009 year2010 year2011 year2012 ib1.citycode if year <= 2012
    eststo su12_`attention'_post: quietly probit seseek `x' `x2' $CONTROLS year2013 year2014 year2015 year2016 year2017 year2018 ib1.citycode if year > 2012
    quietly suest su12_`attention'_pre su12_`attention'_post, vce(cluster secretarycode)
    local m1 su12_`attention'_pre_seseek
    local m2 su12_`attention'_post_seseek
    test ([`m1']_b[`x'] = [`m2']_b[`x']) ///
        ([`m1']_b[`x2'] = [`m2']_b[`x2'])
    display "Table 12 `attention' Wald p-value: " r(p)

    * GDP-growth cutoffs
    eststo t14_`attention'_q1: quietly probit seseek `x' `x2' $CONTROLS i.year i.citycode if gdpg2007 <= 13.2, vce(cluster secretarycode)
    eststo t14_`attention'_q2: quietly probit seseek `x' `x2' $CONTROLS i.year i.citycode if gdpg2007 > 13.2 & gdpg2007 <= 14.9, vce(cluster secretarycode)
    eststo t14_`attention'_q3: quietly probit seseek `x' `x2' $CONTROLS i.year i.citycode if gdpg2007 > 14.9 & gdpg2007 <= 16.2, vce(cluster secretarycode)
    eststo t14_`attention'_q4: quietly probit seseek `x' `x2' $CONTROLS i.year i.citycode if gdpg2007 > 16.2, vce(cluster secretarycode)

    * With / without national poverty county(s)
    eststo t15_`attention'_yes: quietly probit seseek `x' `x2' $CONTROLS i.year i.citycode if poor > 0, vce(cluster secretarycode)
    eststo t15_`attention'_no: quietly probit seseek `x' `x2' $CONTROLS i.year i.citycode if poor == 0, vce(cluster secretarycode)
    eststo su15_`attention'_yes: quietly probit seseek `x' `x2' $CONTROLS i.year ib1.citycode if poor > 0
    eststo su15_`attention'_no: quietly probit seseek `x' `x2' $CONTROLS i.year ib1.citycode if poor == 0
    quietly suest su15_`attention'_yes su15_`attention'_no, vce(cluster secretarycode)
    local m1 su15_`attention'_yes_seseek
    local m2 su15_`attention'_no_seseek
    test ([`m1']_b[`x'] = [`m2']_b[`x']) ///
        ([`m1']_b[`x2'] = [`m2']_b[`x2'])
    display "Table 15 `attention' Wald p-value: " r(p)
}

* High/low attention split
foreach group in 1 0 {
    eststo t13_g`group': quietly probit seseek ratiodp sqrratiodp $CONTROLS i.year i.citycode if bigmed == `group', vce(cluster secretarycode)
}
eststo su13_high: quietly probit seseek ratiodp sqrratiodp $CONTROLS i.year ib1.citycode if bigmed == 1
eststo su13_low: quietly probit seseek ratiodp sqrratiodp $CONTROLS i.year ib1.citycode if bigmed == 0
quietly suest su13_high su13_low, vce(cluster secretarycode)
local m1 su13_high_seseek
local m2 su13_low_seseek
test ([`m1']_b[ratiodp] = [`m2']_b[ratiodp]) ///
    ([`m1']_b[sqrratiodp] = [`m2']_b[sqrratiodp])
display "Table 13 Wald p-value: " r(p)

local table11 t11_dp_r1 t11_dp_r2 t11_dp_r3 t11_dp_r4 t11_astp2_r1 t11_astp2_r2 t11_astp2_r3 t11_astp2_r4
local table12 t12_dp_pre_q t12_dp_pre_l t12_dp_post t12_astp2_pre_q t12_astp2_pre_l t12_astp2_post
local table14 t14_dp_q1 t14_dp_q2 t14_dp_q3 t14_dp_q4 t14_astp2_q1 t14_astp2_q2 t14_astp2_q3 t14_astp2_q4

foreach format in rtf tex {
    esttab `table11' using "$tables/table11_regions.`format'", replace b(3) se(3) ///
        star(* 0.10 ** 0.05 *** 0.01) label keep(ratiodp sqrratiodp ratioastp2 sqrratioastp2) ///
        stats(N r2_p, fmt(0 4) labels("Observations" "Pseudo R-squared"))
    esttab `table12' using "$tables/table12_periods.`format'", replace b(3) se(3) ///
        star(* 0.10 ** 0.05 *** 0.01) label keep(ratiodp sqrratiodp ratioastp2 sqrratioastp2) ///
        stats(N r2_p, fmt(0 4) labels("Observations" "Pseudo R-squared"))
    esttab t13_g1 t13_g0 using "$tables/table13_attention_groups.`format'", ///
        replace b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) label keep(ratiodp sqrratiodp) ///
        stats(N r2_p, fmt(0 4) labels("Observations" "Pseudo R-squared"))
    esttab `table14' using "$tables/table14_initial_growth.`format'", replace ///
        b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) label keep(ratiodp sqrratiodp ratioastp2 sqrratioastp2) ///
        stats(N r2_p, fmt(0 4) labels("Observations" "Pseudo R-squared"))
    esttab t15_dp_yes t15_dp_no t15_astp2_yes t15_astp2_no ///
        using "$tables/table15_poverty_counties.`format'", replace b(3) se(3) ///
        star(* 0.10 ** 0.05 *** 0.01) label keep(ratiodp sqrratiodp ratioastp2 sqrratioastp2) ///
        stats(N r2_p, fmt(0 4) labels("Observations" "Pseudo R-squared"))
}
