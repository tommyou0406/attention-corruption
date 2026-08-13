* Figure 1: Raw attention-IV scatters with fitted lines.
use "$clean/analysis_final.dta", clear
set scheme s2color
capture graph set window fontface "Times New Roman"

local panel = 0
foreach attention in ratiodp ratioastp2 {
    if "`attention'" == "ratiodp" {
        local ytitle "{stSerif:Direct_Attention}"
        local ylabel `"0 "{stSerif:0.0}" .5 "{stSerif:0.5}" 1 "{stSerif:1.0}" 1.5 "{stSerif:1.5}""'
    }
    else {
        local ytitle "{stSerif:Overall_Attention2}"
        local ylabel `"0 "{stSerif:0}" 5 "{stSerif:5}" 10 "{stSerif:10}" 15 "{stSerif:15}" 20 "{stSerif:20}""'
    }

    foreach instrument in X1 delta2 rail1933 {
        local ++panel
        if "`instrument'" == "X1" {
            local xtitle "{stSerif:Third-Front Firms (1964–1971)}"
            local xlabel `"0 "{stSerif:0}" 5 "{stSerif:5}" 10 "{stSerif:10}" 15 "{stSerif:15}" 20 "{stSerif:20}" 25 "{stSerif:25}""'
        }
        else if "`instrument'" == "delta2" {
            local xtitle "{stSerif:Third-Front Firms (1972–1978)}"
            local xlabel `"0 "{stSerif:0}" 2 "{stSerif:2}" 4 "{stSerif:4}" 6 "{stSerif:6}" 8 "{stSerif:8}" 10 "{stSerif:10}""'
        }
        else {
            local xtitle "{stSerif:Connection to Railway in 1933}"
            local xlabel `"0 "{stSerif:0}" 1 "{stSerif:1}""'
        }

        quietly twoway ///
            (scatter `attention' `instrument', ///
                mcolor(blue) msymbol(oh) msize(medsmall)) ///
            (lfit `attention' `instrument', lcolor(red)), ///
            ytitle("`ytitle'", size(medlarge)) ///
            xtitle("`xtitle'", size(medlarge)) ///
            xscale(titlegap(small)) ///
            ylabel(`ylabel', angle(vertical) labsize(medlarge)) ///
            xlabel(`xlabel', labsize(medlarge)) ///
            legend(off) graphregion(color(white)) ///
            name(iv_panel_`panel', replace)

        graph export "$figures/figure01_panel`panel'.pdf", replace
        graph export "$figures/figure01_panel`panel'.png", replace
    }
}

graph combine iv_panel_1 iv_panel_2 iv_panel_3 iv_panel_4 iv_panel_5 iv_panel_6, ///
    cols(3) imargin(small) graphregion(color(white) margin(small)) ///
    xsize(12) ysize(6) name(figure01_iv_scatter, replace)
graph export "$figures/figure01_iv_scatter.pdf", replace
graph export "$figures/figure01_iv_scatter.png", ///
    width(1600) replace
graph drop _all
