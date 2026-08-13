* Full sample here. The regression samples are smaller.
use "$clean/analysis_final.dta", clear
local variables seseek mayorseek ratiodp ratioastp2 sesex seage seedu seexperience ///
    mayorsex mayorage mayoredu mayorexperience pgdp2 ts govingdp govexgdp ///
    investgdp2 employerdensity sgdpgdp tgdpgdp fisgap ntaxincome

eststo clear
eststo sumstat: estpost tabstat `variables', stat(n mean sd min p50 max) col(stat)
foreach format in rtf tex {
    esttab sumstat using "$tables/table01_descriptives.`format'", replace ///
        cells("count mean(fmt(3)) sd(fmt(3)) min(fmt(3)) p50(fmt(3)) max(fmt(3))") ///
        label nonumber nomtitle title("Table 1. Descriptive Statistics")
}
