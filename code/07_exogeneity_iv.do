* Tables 4-5
use "$clean/analysis_final.dta", clear
eststo clear

* Table 4 is a correlation (and hence exclusion restriction) check
local outcomes setenure2 ts stateown2 seexperience mayorseek
local instruments X1 delta2 rail1933
foreach outcome of local outcomes {
    foreach instrument of local instruments {
        eststo t04_`outcome'_`instrument': quietly reghdfe `outcome' `instrument', ///
            vce(cluster citycode)
    }
}
foreach format in rtf tex {
    esttab t04_* using "$tables/table04_exogeneity.`format'", replace ///
        b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) label ///
        keep(X1 delta2 rail1933) stats(N r2_a, fmt(0 4) ///
        labels("Observations" "Adjusted R-squared")) ///
        title("Table 4. Exogeneity Test") compress
}

* Both the level and the square are endogenous.
eststo t05_dp: ivprobit seseek $CONTROLS i.citycode i.year ///
    (ratiodp sqrratiodp = $IVS), twostep first
generate byte sample_t05_dp = e(sample)

eststo t05_astp2: ivprobit seseek $CONTROLS i.citycode i.year ///
    (ratioastp2 sqrratioastp2 = $IVS), twostep first
generate byte sample_t05_astp2 = e(sample)

foreach format in rtf tex {
    esttab t05_dp t05_astp2 using "$tables/table05_second_stage.`format'", replace ///
        b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) label ///
        keep(ratiodp sqrratiodp ratioastp2 sqrratioastp2 _cons) ///
        stats(N, fmt(0) labels("Observations")) ///
        title("Table 5. IV-Probit Second Stage") compress
}

* ib5304 matches the city ivprobit drops, so both stages use the same base. Fitted values are unchanged.
eststo t05_fs1: quietly regress ratiodp $IVS $CONTROLS ib5304.citycode i.year if sample_t05_dp
eststo t05_fs2: quietly regress sqrratiodp $IVS $CONTROLS ib5304.citycode i.year if sample_t05_dp
eststo t05_fs3: quietly regress ratioastp2 $IVS $CONTROLS ib5304.citycode i.year if sample_t05_astp2
eststo t05_fs4: quietly regress sqrratioastp2 $IVS $CONTROLS ib5304.citycode i.year if sample_t05_astp2

foreach format in rtf tex {
    esttab t05_fs1 t05_fs2 t05_fs3 t05_fs4 using "$tables/table05_first_stage.`format'", ///
        replace b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) label ///
        keep($IVS) stats(N r2_a F, fmt(0 4 2) ///
        labels("Observations" "Adjusted R-squared" "Overall F")) ///
        title("Table 5. First-Stage Regressions") compress
}

* ivprobit gives no Hansen J, so run the linear IV for diagnostics.
ivreg2 seseek $CONTROLS i.citycode i.year ///
    (ratiodp sqrratiodp = $IVS), gmm2s robust partial(i.citycode i.year)
ivreg2 seseek $CONTROLS i.citycode i.year ///
    (ratioastp2 sqrratioastp2 = $IVS), gmm2s robust partial(i.citycode i.year)
