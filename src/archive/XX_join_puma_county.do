clear all

/*

NOTE: some counties are attached to another for judicial / legislative purposes

Kalawao County, Hawaii (15005): part of Maui (15009) for statistical purposes. Wikipedia and https://www.oha.org/wp-content/uploads/RPT_Kalawao-County.pdf.
Washabaugh County, South Dakota (46131): from 1915 to 1983 was attached to Jackson County (46071) 'for judicial purposes'; merged into Jackson in 1983. https://publications.newberry.org/ahcb/documents/DAKs_Individual_County_Chronologies.htm#Individual_County_Chronologies


*/

/*  */

**# clean IPUMS county-puma-pumamini crosswalk
* read in the IPUMS county (group) to (mini-)PUMA crosswalk
* from its web location
import excel "https://usa.ipums.org/usa/resources/volii/1960_puma_minipuma_components.xlsx", clear firstrow case(lower)

// TODO: confirm ok to drop Hawaii and Alaska
drop if inlist(state, "Hawaii", "Alaska")

quiet gunique statefip puma pumamini
local N = r(N)
local J = r(J)

/* NOTE: not 100% sure what cotrgisjoin is; assuming it's a form of tract ID */

drop cotrgisjoin 

gcontract _all, freq(cotrgisjoin_nlevels)

// note that gcontract leaves the data sorted by default

/* FIXME: cotrgisjoin == G1600875 has state == " " and county == " ". Its
 FIPS code corresponds to Washington [county] in Idaho whose component type 
is "whole county". For reference, all other rows that are "whole county" 
have cotrgisjoin ending in "0", with the exception of Alaska localities,
whose cotrgisjoin all end in "5" (presumably having to do with the fact 
that Alaska calls them "boroughs"). */

drop if state == " " | county == " "

* per Issue #1 item 2., for each county, keep the mini PUMA with most tracts 
bysort statefip countyfip (cotrgisjoin_nlevels): keep if _n == _N

quiet gunique statefip puma pumamini
di "`r(J)' levels of pumamini remaining, `r(N)' obs; started with `J' levels, `N' obs"

rename county county_name
// keep statefip countyfip puma pumamini county_name

save "${College}/data/clean/county_puma_crosswalk.dta", replace

**# make crosswalks to 1970 county group (cntygp97)
**## PUMA/mini-PUMA to cntygp97
import excel "https://usa.ipums.org/usa/resources/volii/ipums_usa_1970_county_group_composition.xls", clear firstrow case(lower)
drop the1970fipscodefordadecou // empty var; note about Dade County
drop countyicpsrcodecountyicp nhgisgisjoin // unused

// TODO: confirm ok to drop Hawaii and Alaska
drop if inlist(state, "Hawaii", "Alaska")

rename (countygroupcntygp70 countyname state statefipscodestatefip countyfipscodecountyfip) (cntygp97 county_name_70 state_70 statefip countyfip_70)

replace county_name_70 = stritrim(county_name_70) // squish excess blanks

// hashsort statefip countyfip_70

// /* Honolulu is the only county split across two county groups; Honolulu city
// is its own county group. Combine it with the adjacent group so that this 
// sheet is unique at the statefip-countyfip level */

// drop if cntygp97 == 14901
// replace county_name_70 = "Honolulu" if statefip == "15" & countyfip_70 == "003"

save "${College}/data/temp/cntygp97.dta", replace

* load 1960 PUMA/mini-PUMA components
import excel "https://usa.ipums.org/usa/resources/volii/1960_puma_minipuma_components.xlsx", clear firstrow case(lower)

// TODO: confirm ok to drop Hawaii and Alaska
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

join cntygp97 county_name_70 state_70, from("${College}/data/temp/cntygp97.dta") by(statefip countyfip_70)

order county_name_70, after(county_name_60)
order countyfip_70, after(countyfip_60)
order cntygp97, after(pumamini)
if c(mode) == "" {
    * sort if in interactive session; for easier data inspection
    hashsort _merge statefip countyfip_60
}

/*
NOTE: Menominee is being dropped for now

NOTE: Currently excluding processing Hawaii and Alaska. From what I could gather, they each only have one medical school/program. The WWAMI program (https://www.uwmedicine.org/school-of-medicine/md-program/wwami) is the only program in Alaska and started in 1971. The only program in Hawaii is the John A. Burns school of Medicine at the University of Hawaii; it was established in 1965, and became an accredited four-year program in 1973 (https://jabsom.hawaii.edu/about/history/index.html). Furthermore, Hawaii and Alaska became states in 1959. - SL

docs for unmatched in master (1960 names):

Ormsby, Nevada became Carson City in 1969/1970; countyfip: 025 -> 510

Norfolk, Virginia became Chesapeake City in 1963; countfip: 129 -> 550
Princess Anne, Virginia merged into Virginia Beach City in 1963; countyfip: 151 -> 810

Yellowstone National Park, Wyoming cannot be identified

docs for unmatched in using (1970 names):
https://www.vdh.virginia.gov/content/uploads/sites/23/2016/05/TR-63-FIPS-Code-Chart-12-28-18.pdf

Fairfax City, Virginia was part of Fairfax [county]; countyfip = "059"
Lexington City, Virginia was part of Rockbridge; countyfip = "163"
Bedford City, Virginia was part of Bedford; countyfip = "019"; https://web.archive.org/web/20170801044750/http://www.newsadvance.com/news/local/article_5dcbc886-e1e9-11e2-a412-001a4bcf6878.html it was an independent city from 1968 - 2013
Salem City, Virginia was part of Roanoke; countyfip = "161" 
Emporia City, Virginia was part of Greensville; countyfip = "081"
Chesapeake City, Virginia was part of Norfolk; countyfip = "129"
Franklin City, Virginia was part of Southampton; countyfip = "175"

Menominee, Wisconsin was created when the reservation was stripped of its protected status (https://www.mpm.edu/index.php/educators/wirp/nations/menominee/history). Wikipedia states it "was created from the northeastern portion of 7 townships of Shawano County and the Western 3 townships of Oconto County on July 3, 1959", but I could not identify a source.

https://usa.ipums.org/usa-action/variables/COUNTYICP#codes_section
Carson City, Nevada was Ormsby; countyfip = "025"

*/
list state county_name_60 if _merge == 1
list state_70 county_name_70 if _merge == 2

drop if _merge != 3
drop _merge state_70

bysort statefip puma: egen n_cntygp97_in_puma = nvals(cntygp97)
bysort statefip pumamini: egen n_cntygp97_in_pumamini = nvals(cntygp97)

summ n_cntygp97_in_puma n_cntygp97_in_pumamini
gunique statefip puma if n_cntygp97_in_puma > 1
gunique statefip puma
gunique statefip pumamini if n_cntygp97_in_pumamini > 1
gunique statefip pumamini
// br if n_cntygp97_in_puma > 1
// br if n_cntygp97_in_pumamini > 1
drop n_cntygp97_in_puma n_cntygp97_in_pumamini

// FIXME: decide how to handle duplicates / what structure to have
save "${College}/data/clean/puma_cntygp97_crosswalk.dta", replace

**# 1980 county group components
import excel "https://usa.ipums.org/usa/resources/volii/cg98stat.xls", clear firstrow case(lower) 

drop mcd place smsa
// drop Hawaii, Alaska, state groups, Puerto Rico
drop if statefip > 60 | inlist(statefip,2,15)

rename (statefipscode countyfipscode countygroup countyname countygrouppopulation countypopulation) (statefip countyfip_80 cntygp98 place_name_80 cntygp98_pop place_pop_80)

* make statefip and countyfip_80 2- and 3-digits, left-pad with 0
tostring statefip, replace format("%02.0f")
replace countyfip_80 = strofreal(real(countyfip_80),"%03.0f")

/* ad-hoc corrections: 

Poquoson City, Virginia (51735) was part of York County (51199)
Manassas City and Manassas Park City, Virginia (51683, 51685) were part of Prince William County (51153)
*/

gen countyfip_70 = countyfip_80, before(countyfip_80)

replace countyfip_70 = "199" if statefip == "51" & countyfip_80 == "735"
replace countyfip_70 = "153" if statefip == "51" & countyfip_80 == "683"
replace countyfip_70 = "153" if statefip == "51" & countyfip_80 == "685"

join state_70 cntygp97, from("${College}/data/temp/cntygp97.dta") by(statefip countyfip_70)

if c(mode) == "" {
    hashsort _merge statefip cntygp98 cntygp97
}

drop if _merge != 3
drop _merge countyfip_70 countyfip_80
rename state_70 state

hashsort statefip cntygp98 cntygp97
by statefip cntygp98: egen n_cntygp97_in_cntygp98 = nvals(cntygp97)

summ n_cntygp97_in_cntygp98 
gunique statefip cntygp98 if n_cntygp97_in_cntygp98 > 1
gunique statefip cntygp98
// br if n_cntygp97_in_cntygp98 > 1
drop n_cntygp97_in_cntygp98

**# join PUMAs into IPUMS dataset
use "${College}/data/raw/${latest_extract}", clear
count // 24,368,668 obs, 2025-05-09, Sam L's extract #16

* 1970 samples use flat weights, and we are combining two extracts, so we must modify the weights to have them sum back to the same
tab perwt if year == 1970
tab hhwt if year == 1970

replace perwt = perwt / 2 if year == 1970
replace hhwt = hhwt / 2 if year == 1970

* per IPUMS https://usa.ipums.org/usa-action/variables/COUNTYFIP#codes_section, the historical Dade County in Florida is given countyfip 086 (present-day code for Miami-Dade county); the crosswalk uses the historical 025 code, so we correct it here. Miami-Dade County was formed in 1997, so it falls outside our analysis window

/* 
count if statefip == 12 & countyfip == 86
count if statefip == 12 & countyfip == 25
*/

replace countyfip = 25 if statefip == 12 & countyfip == 86

* codes for "Overseas Military Installations" and for "State not identified"
replace statefip = . if statefip >= 97
* code for missing county info
replace countyfip = . if countyfip == 0

preserve
    keep statefip countyfip
    gduplicates drop

    decode statefip, gen(state_name)
    tostring statefip, gen(statefip_str) format("%02.0f")
    tostring countyfip, gen(countyfip_str) format("%03.0f")

    compress
    tempfile fip_str
    save `fip_str'
restore

join state_name statefip_str countyfip_str, from(`fip_str') by(statefip countyfip) assert(matched) nogen nolabel

order state_name statefip_str countyfip_str, before(statefip)
drop statefip countyfip
rename (statefip_str countyfip_str) (statefip countyfip)

* join in PUMA and mini-PUMA for 1970 and 1980 samples
tempname tmp_frame
frame put if year != 1960, into(`tmp_frame')
frame `tmp_frame' {
    drop puma pumamini
    * recall crosswalk is unique at state-county level
    join puma pumamini county_name, from("${College}/data/clean/county_puma_crosswalk.dta") by(statefip countyfip)
    order puma pumamini county_name, after(countyfip)
    tempname tmp_1970_1980
    save `tmp_1970_1980', replace
}

drop if year != 1960

* for user reference, use the crosswalk to merge in county names
join county_name, from("${College}/data/clean/county_puma_crosswalk.dta") by(statefip countyfip)

order county_name, after(pumamini)

append using `tmp_1970_1980', nolabel // would be same labels as master

drop if _merge == 2 // okay to drop unmatched from crosswalk

hashsort year sample serial pernum

by year: tab _merge
