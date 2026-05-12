clear all

**# check population
// Source: https://www.ers.usda.gov/data-products/commuting-zones-and-labor-market-areas, https://ers.usda.gov/sites/default/files/_laserfiche/DataFiles/48457/czlma903.xls; accessed July-August 2025
import excel "${College}/data/raw/czlma903.xls", clear firstrow sheet("CZLMA903") case(lower)

rename nameoflargestplaceincommuti largest_place_in_cz
drop if strpos(largest_place_in_cz, ", AK") | strpos(largest_place_in_cz, ", HI")

destring cz90, replace
collapse (sum) pop1990=population1990, by(cz90 largest_place_in_cz) fast

compress
tempfile cz_pop
save `cz_pop'

use pop physician_any inc* czone year using "${College}/data/clean/collapsed_sample-year_CZ.dta", clear
rename (inc*_1999*) (inc**)

* pivot to wide format to join in 1990 population
reshape wide pop physician_any inc*, i(czone) j(year)

join, from(`cz_pop') by(czone=cz90) nogen assert(3)

reshape long pop physician_any incwage incwage_physician incbusfm incbusfm_physician inctot inctot_physician, i(czone) j(year)

cap drop labels
hashsort -year -pop
gen labels = largest_place_in_cz if _n <= 3

hashsort czone year

#delimit ;
twoway 
    (scatter pop year if year >= 1980, 
        connect(ascending) mcolor(stc2) msize(tiny) lcolor(stc2%30) lwidth(vthin) lpattern(shortdash) mlabel(labels) mlabcolor(stc2) mlabpos(11))
    (scatter pop year if year < 1990, 
        connect(ascending) mcolor(stc1) msize(tiny) lcolor(stc1%30) lwidth(vthin)) 
    ,
    title("Commuting zone population estimates")
    ytitle("population")
    legend(
        order(
            2 "IPUMS, 1960-1980"
            1 "USDA ERS, 1980"
        )
    )
    note("Note: Each line corresponds to a CZ. Label reflects the largest place in the CZ.")
    ;
#delimit cr
graph export "${College}/output/graphs/CZ_population_trend.pdf", replace

twoway hist pop, frequency by(year, rescale note("Note: 1960-1980 statistics computed from IPUMS Census data; 1990 statistics from the USDA ERS")) xmtick(#10) xlabel(0 "0", add format(%3.0e)) xtitle("CZ population") 
graph export "${College}/output/graphs/CZ_population_histogram.pdf", replace

gen log10_pop = log10(pop)
forval year = 1960(10)1990 {
    // local year 1970
    hist log10_pop if year == `year', normal frequency subtitle("`year'") name(cz_pop_`year', replace) xtitle("log{sub:10} CZ population")
    graph close
}
grc1leg2 cz_pop_1960 cz_pop_1970 cz_pop_1980 cz_pop_1990, loff note("Note: normal distribution overlay. 1960-1980 statistics computed from IPUMS Census data; 1990 statistics from the USDA ERS.") xtob1title ytol1title
graph export "${College}/output/graphs/CZ_population_log_histogram.pdf", replace

drop if year == 1990

cap drop labels
hashsort -year -physician_any
gen labels = largest_place_in_cz if _n <= 3

hashsort czone year
#delimit ;
twoway 
    (scatter physician_any year, 
        connect(ascending) mcolor(stc1) msize(tiny) lcolor(stc1%30) lwidth(vthin) mlabel(labels) mlabcolor(stc1) mlabpos(11)) 
    ,
    xlabel(1960(10)1980)
    ytitle("number of physicians")
    note("Note: Each line corresponds to a CZ. Label reflects the largest place in the CZ.")
    ;
#delimit cr
graph export "${College}/output/graphs/CZ_physician_population_trend.pdf", replace

cap drop pct_physician_any
gen pct_physician_any = physician_any / pop

cap drop labels
hashsort -year -pct_physician_any
gen labels = largest_place_in_cz if _n <= 3

hashsort czone year
#delimit ;
twoway 
    (scatter pct_physician_any year, 
        connect(ascending) mcolor(stc1) msize(tiny) lcolor(stc1%30) lwidth(vthin) mlabel(labels) mlabcolor(stc1) mlabpos(11)) 
    ,
    xlabel(1960(10)1980)
    ytitle("physician as share of population")
    note("Note: Each line corresponds to a CZ. Label reflects the largest place in the CZ.")
    ;
#delimit cr
graph export "${College}/output/graphs/CZ_pct_physician_population_trend.pdf", replace

twoway hist physician_any, frequency by(year, rescale note("")) xmtick(#10) xlabel(0 "0", add) xtitle("CZ physician count") 
graph export "${College}/output/graphs/CZ_physician_histogram.pdf", replace

bys year: egen median_pop = median(pop)
bys year: gen pop_below_median = (pop < median_pop)
twoway hist physician_any if pop_below_median, frequency width(10) by(year, rescale note("")) xlabel(0 "0", add) xmtick(#5) xtitle("CZ physician count") 
graph export "${College}/output/graphs/CZ_physician_histogram-small_CZs.pdf", replace

gen log_physician_any = log10(physician_any)
twoway hist log_physician_any, frequency by(year, rescale note("")) xlabel(0 "0", add) xtitle("log{sub:10} CZ physician count") 
graph export "${College}/output/graphs/CZ_log_physician_histogram.pdf", replace

**# check earnings growths
lab var incwage "mean wage income, 1990 US$"
lab var incwage_physician "mean wage income (physicians), 1990 US$"
lab var incbusfm "mean business and farm income, 1990 US$"
lab var incbusfm_physician "mean business and farm income (physicians), 1990 US$"
lab var inctot "mean total income, 1990 US$"
lab var inctot_physician "mean total income (physician), 1990 US$"

foreach var in incwage incwage_physician incbusfm incbusfm_physician inctot inctot_physician {
    cap drop labels
    hashsort -year -`var'
    gen labels = largest_place_in_cz if _n <= 3

    hashsort czone year
    #delimit ;
    twoway 
        (scatter `var' year, 
            connect(ascending) mcolor(stc1) msize(tiny) lcolor(stc1%30) lwidth(vthin) mlabel(labels) mlabcolor(stc1) mlabpos(11)) 
        ,
        xlabel(1960(10)1980)
        ytitle("`: variable label `var''")
        legend(
            order(
                1 "IPUMS, 1960-1980"
            )
        )
        note("Note: Each line corresponds to a CZ. Label reflects the largest place in the CZ.")
        ;
    #delimit cr
    graph export "${College}/output/graphs/CZ_`var'_trend.pdf", replace
    /* pause */
}

**# medical school enrollment, manually collected from JAMA articles, 1960, 1969, 1980
use "${College}/data/clean/med_school_enrollment_panel.dta" if !missing(czone), clear

join, from("${College}/data/clean/CZ_med_school_freqs.dta") by(czone) assert(matched) nogen

**# populations of CZs with high young physician share
cap log close cz_pop_young_physicians
log using "${College}/output/tables/CZ_pop_young_physicians.log", replace text name(cz_pop_young_physicians)

use czone year pop using "${College}/data/clean/collapsed_sample-year_CZ.dta", clear
rename pop cz_pop
tempfile pops
save `pops'

use physician_any physician_any_young year female czone pop has_med_school using "${College}/data/clean/collapsed_sample-year_CZ_sex.dta", clear

fmerge m:1 czone year using `pops', assert(3) nogen nolabel

gen young_physician_share = (physician_any_young / physician_any)
replace young_physician_share = 0 if (physician_any == 0)
// note: some CZ-sex-year's have no physicians

forval f = 0/1 {
    forval yr = 1960(10)1980 {
        _pctile young_physician_share if female == `f' & year == `yr', percentiles(90)
        // di "90th percentile of young_physician_share for `: label (female) `f'' in year `yr': `r(r1)'"
        di _n(1) " `: label (female) `f'' population in year `yr' for CZs, above 90th percentile young_physician_share"
        summ pop if young_physician_share >= r(r1) & female == `f' & year == `yr', d
        di _n(1) " `: label (female) `f'' population in year `yr' for CZs, any young_physician_share"
        summ pop if female == `f' & year == `yr', d
    }
}
log close cz_pop_young_physicians

gen log_pop = log(pop)
gen pop_100k = pop/100000
lab var log_pop "Log(population)"
lab var pop_100k "Population (100,000)"
lab var young_physician_share "Share of physicians who are young, at the CZ-sex-year level"

_eststo reg_1: reg young_physician_share log_pop, r
// rvfplot, yline(0) msize(tiny)
_eststo reg_2: reg young_physician_share c.log_pop##female, r
// rvfplot, yline(0) msize(tiny)
_eststo reg_3: reg young_physician_share c.log_pop##year, r
// rvfplot, yline(0) msize(tiny)
_eststo reg_4: reg young_physician_share c.log_pop##year##female, r
// rvfplot, yline(0) msize(tiny)

esttab reg_* using "${College}/output/tables/young_phys_log_pop_regs.csv", replace se lab noomitted nobaselevels nomtitles star(* 0.10 ** 0.05 *** 0.01) interaction("×") addnote("Outcome is share of physicians who are young, at the CZ-sex-year level.")

_eststo reg_1: reg young_physician_share pop_100k, r
// rvfplot, yline(0) msize(tiny)
_eststo reg_2: reg young_physician_share c.pop_100k##female, r
// rvfplot, yline(0) msize(tiny)
_eststo reg_3: reg young_physician_share c.pop_100k##year, r
// rvfplot, yline(0) msize(tiny)
_eststo reg_4: reg young_physician_share c.pop_100k##year##female, r
// rvfplot, yline(0) msize(tiny)

esttab reg_* using "${College}/output/tables/young_phys_pop_regs.csv", replace se lab noomitted nobaselevels nomtitles star(* 0.10 ** 0.05 *** 0.01) interaction("×") addnote("Outcome is share of physicians who are young, at the CZ-sex-year level.")

forval yr = 1960(10)1980 {
    binscatter young_physician_share pop_100k if year == `yr', by(female) xtitle("Population (100,000)") name(phys_pop_`yr', replace) legend(order(1 "Male" 2 "Female") row(1)) subtitle("`yr'")

    binscatter young_physician_share log_pop if year == `yr', by(female) xtitle("Log(population)") name(phys_log_pop_`yr', replace) legend(order(1 "Male" 2 "Female") row(1)) subtitle("`yr'") 

    graph close
}

grc1leg2 phys_pop_1960 phys_pop_1970 phys_pop_1980, cols(1) xsize(4in) ysize(8in)
graph export "${College}/output/graphs/binscat-young_phys_share_pop-by_sex_year.pdf", replace
grc1leg2 phys_log_pop_1960 phys_log_pop_1970 phys_log_pop_1980, cols(1) xsize(4in) ysize(8in)
graph export "${College}/output/graphs/binscat-young_phys_share_log_pop-by_sex_year.pdf", replace

twoway scatter young_physician_share pop_100k, by(year female, cols(2) note("") rescale) msize(tiny) mcolor(stc1%50) xtitle("Population (100,000)") legend(order(1 "Male" 2 "Female")) xsize(7in) ysize(11in)
graph export "${College}/output/graphs/scat-young_phys_share_pop-by_sex_year.pdf", replace

twoway scatter young_physician_share log_pop, by(year female, cols(2) note("") rescale) msize(tiny) mcolor(stc1%50) xtitle("Log(population)") legend(order(1 "Male" 2 "Female")) xsize(7in) ysize(11in)
graph export "${College}/output/graphs/scat-young_phys_share_log_pop-by_sex_year.pdf", replace
