cap log close puma_1960_cntygp97
log using "1960_puma_to_cntygp97.log", replace name(puma_1960_cntygp97)

import excel "https://usa.ipums.org/usa/resources/volii/ipums_usa_1970_county_group_composition.xls", clear firstrow case(lower)
drop the1970fipscodefordadecou // empty var; just note about Dade County
drop countyicpsrcodecountyicp nhgisgisjoin // unused

drop if inlist(state, "Hawaii", "Alaska")

rename (countygroupcntygp70 countyname state statefipscodestatefip countyfipscodecountyfip) (cntygp97 county_name_70 state_70 statefip countyfip_70)

replace county_name_70 = stritrim(county_name_70) // squish excess blanks

tempfile cntygp97
save `cntygp97'

* load 1960 PUMA/mini-PUMA components
import excel "https://usa.ipums.org/usa/resources/volii/1960_puma_minipuma_components.xlsx", clear firstrow case(lower)

drop if inlist(state, "Hawaii", "Alaska")
drop if state == " " | county == " "
drop countygeoid cotrgisjoin

rename countyfip (=_60)
rename county county_name_60

* add 1970 version of countyfip; see comment for ad-hoc corrections
gen countyfip_70 = countyfip_60, before(countyfip_60)
replace countyfip_70 = "510" if state == "Nevada" & county_name_60 == "Ormsby"
replace countyfip_70 = "550" if state == "Virginia" & county_name_60 == "Norfolk"
replace countyfip_70 = "810" if state == "Virginia" & county_name_60 == "Princess Anne"

expand 2 if state == "Virginia" & county_name_60 == "Fairfax"
replace countyfip_70 = "600" in `=_N'
expand 2 if state == "Virginia" & county_name_60 == "Rockbridge"
replace countyfip_70 = "678" in `=_N'
expand 2 if state == "Virginia" & county_name_60 == "Bedford"
replace countyfip_70 = "515" in `=_N'
expand 2 if state == "Virginia" & county_name_60 == "Roanoke"
replace countyfip_70 = "775" in `=_N'
expand 2 if state == "Virginia" & county_name_60 == "Greensville"
replace countyfip_70 = "595" in `=_N'
expand 2 if state == "Virginia" & county_name_60 == "Southampton"
replace countyfip_70 = "620" in `=_N'

drop if state == "Wyoming" & county_name_60 == "Yellowstone National Park"

join cntygp97 county_name_70 state_70, from(`cntygp97') by(statefip countyfip_70)

levelsof county_name_60 if state == "Alabama" & puma == 8, clean
levelsof cntygp97 if state == "Alabama" & puma == 8, clean
foreach group in `r(levels)' {
	quietly levelsof county_name_60 if cntygp97 == `group', clean
	di "cntygp97 == `group' contains `r(r)' counties: `r(levels)'"
}
log close puma_1960_cntygp97
