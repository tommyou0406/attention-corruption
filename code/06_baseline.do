* Table 3
use "$clean/analysis_final.dta", clear
eststo clear

eststo t03_m1: probit seseek ratiodp sqrratiodp i.year i.citycode, ///
    vce(cluster secretarycode)
eststo t03_m2: probit seseek ratiodp sqrratiodp $CONTROLS i.year i.citycode, ///
    vce(cluster secretarycode)
eststo t03_m3: probit seseek ratioastp2 sqrratioastp2 i.year i.citycode, ///
    vce(cluster secretarycode)
eststo t03_m4: probit seseek ratioastp2 sqrratioastp2 $CONTROLS i.year i.citycode, ///
    vce(cluster secretarycode)

foreach format in rtf tex {
    esttab t03_m1 t03_m2 t03_m3 t03_m4 using "$tables/table03_baseline.`format'", ///
        replace b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) label ///
        keep(ratiodp sqrratiodp ratioastp2 sqrratioastp2 $CONTROLS _cons) ///
        order(ratiodp sqrratiodp ratioastp2 sqrratioastp2) ///
        stats(N r2_p, fmt(0 4) labels("Observations" "Pseudo R-squared")) ///
        title("Table 3. Baseline Regressions") compress
}
