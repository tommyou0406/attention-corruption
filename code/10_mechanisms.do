* Tables 16-17
use "$clean/analysis_final.dta", clear
eststo clear

* Promotion measured by the secretary's tenure outcome.
eststo t16_dp: probit setenure2 ratiodp sesex seage seedu seexperience ///
    pgdp2 edupop govingdp i.year i.citycode, vce(cluster secretarycode)
eststo t16_astp2: probit setenure2 ratioastp2 sesex seage seedu seexperience ///
    pgdp2 edupop govingdp i.year i.citycode, vce(cluster secretarycode)

foreach format in rtf tex {
    esttab t16_dp t16_astp2 using "$tables/table16_promotion.`format'", ///
        replace b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) label ///
        keep(ratiodp ratioastp2 _cons) ///
        stats(N r2_p, fmt(0 4) labels("Observations" "Pseudo R-squared")) ///
        title("Table 16. Promotion Incentives")
}

* Transfers and FDI, two-way FE
eststo t17_transfer_dp: reghdfe transferspecific ratiodp pgdp2 govincome ///
    ntaxincome ts teastu employerdensity fisgap cityemploye fdigdp, ///
    absorb(citycode year) vce(cluster citycode)
eststo t17_transfer_astp2: reghdfe transferspecific ratioastp2 pgdp2 ///
    govincome ntaxincome ts teastu employerdensity fisgap cityemploye fdigdp, ///
    absorb(citycode year) vce(cluster citycode)
eststo t17_fdi_dp: reghdfe fdiused ratiodp pgdp2 govincome ntaxincome ts ///
    teastu employerdensity fisgap cityemploye, ///
    absorb(citycode year) vce(cluster citycode)
eststo t17_fdi_astp2: reghdfe fdiused ratioastp2 pgdp2 govincome ///
    ntaxincome ts teastu employerdensity fisgap cityemploye, ///
    absorb(citycode year) vce(cluster citycode)

foreach format in rtf tex {
    esttab t17_transfer_dp t17_transfer_astp2 t17_fdi_dp t17_fdi_astp2 ///
        using "$tables/table17_policy_resources.`format'", replace ///
        b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) label ///
        keep(ratiodp ratioastp2 _cons) ///
        stats(N r2_a, fmt(0 4) labels("Observations" "Adjusted R-squared")) ///
        title("Table 17. Policy Resources")
}
