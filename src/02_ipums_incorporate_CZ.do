clear all
set more off

cd "${College}/"

**# 1970 county groups
* load 1970 subset; use David Dorn's crosswalk
use if year == 1970 using "${College}/data/raw/${latest_extract}", clear
gen cty_grp70 = cntygp97, after(cntygp97)
joinby cty_grp70 using "${College}/data/raw/cw_ctygrp1970_czone/cw_ctygrp1970_czone_corr.dta", unmatched(both)

tab _merge
tab cty_grp70 if _merge == 2
gdistinct cty_grp70 if _merge == 2
gdistinct czone if _merge == 2
/* 3 unmatched county groups: one is Alaska, rest in Hawaii; 19 CZs */ 

drop if _merge == 2
drop _merge cty_grp70
rename afact afactor // typo in Dorn's crosswalk
order czone afactor, after(cntygp97)

compress
save "${College}/data/temp/ipums_usa_1970_cz.dta", replace

**# 1980 county groups
* load 1980 subset; use David Dorn's crosswalk
use if year == 1980 & statefip < 99 using "${College}/data/raw/${latest_extract}", clear
gen ctygrp1980 = 1000 * statefip + cntygp98
joinby ctygrp1980 using "${College}/data/raw/cw_ctygrp1980_czone/cw_ctygrp1980_czone_corr.dta", unmatched(both)

tab _merge
tab ctygrp1980 if _merge == 2
/* 6 unmatched county groups: "2*" are in Alaska, "15*" are in Hawaii */ 
drop if _merge == 2
drop _merge ctygrp1980
order czone afactor, after(cntygp98)

compress
save "${College}/data/temp/ipums_usa_1980_cz.dta", replace

**# 1960 PUMAs
* load 1960 subset; use Evan Rose's crosswalk
use if year == 1960 & statefip < 99 using "${College}/data/raw/${latest_extract}", clear
gen puma1960 = puma
joinby puma1960 using "${College}/data/raw/cz_puma1960_cw_direct.dta", unmatched(both) 

tab _merge
tab puma1960 if _merge == 2
/* 3004, 4001, and 4005 unmatched in crosswalk; 3004 covers all of Alaska minus Anchorage (3003); 4001 and 4005 cover parts of Hawaii */
drop if _merge == 2
drop _merge puma1960

order pumamini czone afactor, after(puma) 

compress
save "${College}/data/temp/ipums_usa_1960_cz.dta", replace


**# append the three years together
* 1960 data should already be loaded; load if not
cap confirm c(filename) == "${College}/data/temp/ipums_usa_1960_cz.dta"
if _rc {
    use "${College}/data/temp/ipums_usa_1960_cz.dta", clear
}

append using "${College}/data/temp/ipums_usa_1970_cz.dta" "${College}/data/temp/ipums_usa_1980_cz.dta", nolabel

* clean up
erase "${College}/data/temp/ipums_usa_1960_cz.dta"
erase "${College}/data/temp/ipums_usa_1970_cz.dta"
erase "${College}/data/temp/ipums_usa_1980_cz.dta"

/* 
https://usa.ipums.org/usa-action/variables/PERWT#description_section
https://usa.ipums.org/usa-action/variables/HHWT#description_section

The 1960, 1970, and 1980 samples are all flat, so we could normally get away without weighting our analysis. However, since we're incorporating CZs and assigning partial persons to CZs, we'll need to use weights. 1970 weights need to be adjusted (dividing existing weights, 100, by two) because we're combining two 1-in-100 samples.
*/

// bysort year: summ perwt hhwt

replace perwt = perwt / 2 if year == 1970
replace hhwt = hhwt / 2 if year == 1970

gen perwt_adj = perwt * afactor, after(perwt)

lab var czone "Commuting zone (CZ)"
lab var afactor "probability of living in CZ"
lab var perwt_adj "person weight (CZ probability adjusted)"

compress
save "${College}/data/temp/ipums_usa_cz.dta", replace

