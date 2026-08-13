* Tables 6-10. Same IV and sample as the baseline.
use "$clean/analysis_final.dta", clear
eststo clear

* Let centrally managed prefectures follow their own year path.
eststo t06_dp: ivprobit seseek $CONTROLS i.subprov_cap32#i.year i.citycode i.year ///
    (ratiodp sqrratiodp = $IVS), twostep first
eststo t06_astp2: ivprobit seseek $CONTROLS i.subprov_cap32#i.year i.citycode i.year ///
    (ratioastp2 sqrratioastp2 = $IVS), twostep first
foreach format in rtf tex {
    esttab t06_dp t06_astp2 using "$tables/table06_central_managed.`format'", replace ///
        b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) label ///
        keep(ratiodp sqrratiodp ratioastp2 sqrratioastp2 _cons) ///
        stats(N, fmt(0) labels("Observations")) ///
        title("Table 6. Controlling for Prefectures with Centrally-Managed Secretaries") compress
}

* Check the result is not specific to one attention measure.
eststo t07_direct: ivprobit seseek $CONTROLS i.citycode i.year ///
    (ratiodirect sqrratiodirect = $IVS), twostep first
eststo t07_all: ivprobit seseek $CONTROLS i.citycode i.year ///
    (ratioall sqrratioall = $IVS), twostep first
eststo t07_ap2: ivprobit seseek $CONTROLS i.citycode i.year ///
    (ratioap2 sqrratioap2 = $IVS), twostep first
foreach format in rtf tex {
    esttab t07_direct t07_all t07_ap2 using "$tables/table07_alternative_measures.`format'", ///
        replace b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) label ///
        keep(ratiodirect sqrratiodirect ratioall sqrratioall ratioap2 sqrratioap2 _cons) ///
        stats(N, fmt(0) labels("Observations")) ///
        title("Table 7. Alternative Attention Measures") compress
}

* preserve/restore so the winsorized controls do not leak into later tables.
preserve
    winsor2 $WINSOR_CONTROLS, cuts(1 99) replace
    eststo t08_dp: ivprobit seseek $CONTROLS i.citycode i.year ///
        (ratiodp sqrratiodp = $IVS), twostep first
    eststo t08_astp2: ivprobit seseek $CONTROLS i.citycode i.year ///
        (ratioastp2 sqrratioastp2 = $IVS), twostep first
    foreach format in rtf tex {
        esttab t08_dp t08_astp2 using "$tables/table08_winsorized.`format'", replace ///
            b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) label ///
            keep(ratiodp sqrratiodp ratioastp2 sqrratioastp2 _cons) ///
            stats(N, fmt(0) labels("Observations")) ///
            title("Table 8. Using Winsorized Variables") compress
    }
restore

* Hainan and Tibet, which don't follow a standard prefectural structure.
eststo t09_dp: ivprobit seseek $CONTROLS i.citycode i.year ///
    (ratiodp sqrratiodp = $IVS) if !inlist(provcode, 46, 54), twostep first
eststo t09_astp2: ivprobit seseek $CONTROLS i.citycode i.year ///
    (ratioastp2 sqrratioastp2 = $IVS) if !inlist(provcode, 46, 54), twostep first
foreach format in rtf tex {
    esttab t09_dp t09_astp2 using "$tables/table09_drop_hainan_tibet.`format'", replace ///
        b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) label ///
        keep(ratiodp sqrratiodp ratioastp2 sqrratioastp2 _cons) ///
        stats(N, fmt(0) labels("Observations")) ///
        title("Table 9. Dropping Provinces with Non-standard Prefectural Structures") compress
}

* Mayor outcome as a placebo.
eststo t10_dp: probit mayorseek ratiodp sqrratiodp $MAYOR_CONTROLS i.year i.citycode, ///
    vce(cluster mayorcode)
eststo t10_astp2: probit mayorseek ratioastp2 sqrratioastp2 $MAYOR_CONTROLS i.year i.citycode, ///
    vce(cluster mayorcode)
foreach format in rtf tex {
    esttab t10_dp t10_astp2 using "$tables/table10_mayor_placebo.`format'", replace ///
        b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) label ///
        keep(ratiodp sqrratiodp ratioastp2 sqrratioastp2 _cons) ///
        stats(N r2_p, fmt(0 4) labels("Observations" "Pseudo R-squared")) ///
        title("Table 10. Mayor’s Downfall") compress
}
