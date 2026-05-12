clear all
set more off

cd "${College}/"

import delimited "${College}/data/raw/dhew_report/dhew_funding_report.csv", clear

drop if state == ""

cap drop school_name_dhew_lower
gen school_name_dhew_lower =  strlower(school)
replace school_name_dhew_lower = regexr(school_name_dhew_lower, "med sch", "medical school")
replace school_name_dhew_lower = regexr(school_name_dhew_lower, "(\s|^)sch ", regexs(1) + "school ") if regexm(school_name_dhew_lower, "(\s|^)sch ")
replace school_name_dhew_lower = regexr(school_name_dhew_lower, "\bmed +coll?\b", "medical college")
replace school_name_dhew_lower = regexr(school_name_dhew_lower, "\bschool med\b", "school of medicine")
replace school_name_dhew_lower = regexr(school_name_dhew_lower, "\b(college +of +med)|(col +med)\b", "college of medicine")
replace school_name_dhew_lower = regexr(school_name_dhew_lower, " u "," university ")
replace school_name_dhew_lower = regexr(school_name_dhew_lower, "^u ","university of ")
replace school_name_dhew_lower = strtrim(stritrim(school_name_dhew_lower))

keep school school_name_dhew_lower
gduplicates drop

gen id = _n

tempfile dhew_names
save `dhew_names'

use medicalschool rank if medicalschool != "Total" using "${College}/data/temp/med_school_county_CZ.dta", clear

gen school_name_helgerman_lower = strlower(medicalschool)

tempfile helgerman_names_dict
save `helgerman_names_dict'

matchit rank school_name_helgerman_lower using `dhew_names', idusing(id) txtusing(school_name_dhew_lower) sim(ngram_circ, 3) weights(log) threshold(0) gen(match_score) override stopwordsauto

drop rank id

bysort school_name_helgerman_lower (match_score): keep if (match_score[_N] != 1) | match_score == 1

* manually tweak scores for name changes, imperfect match, new schools, etc.

replace match_score = 1 if school_name_helgerman_lower == "california college of medicine" & school_name_dhew_lower == "university of cal college of medicine irvine"
replace match_score = 1 if school_name_helgerman_lower == "george washington university" & school_name_dhew_lower == "geo wash university school of medicine"
replace match_score = 1 if school_name_helgerman_lower == "louisiana state university" & school_name_dhew_lower == "la st university school of medicine"
replace match_score = 1 if school_name_helgerman_lower == "medical college of south carolina" & school_name_dhew_lower == "medical college s carolina"
/* https://medschool.vcu.edu/about/history/ */
replace match_score = 1 if school_name_helgerman_lower == "medical college of virginia" & school_name_dhew_lower == "va commonwealth medical college va"
replace match_score = 1 if school_name_helgerman_lower == "new jersey college of medicine, seton hall university" & school_name_dhew_lower == "nj college of medicine & dent"
replace match_score = 1 if school_name_helgerman_lower == "university of michigan" & school_name_dhew_lower == "university of mich medical school"
replace match_score = 1 if school_name_helgerman_lower == "university of southern california" & school_name_dhew_lower == "university of sthrn cal school of medicine"
replace match_score = 1 if school_name_helgerman_lower == "university of texas, medical branch" & school_name_dhew_lower == "university of texas med br galveston"
replace match_score = 1 if school_name_helgerman_lower == "university of texas, southwestern" & school_name_dhew_lower == "university of texas sthwetn medical school"

bysort school_name_helgerman_lower (match_score): keep if _n == _N & match_score != 0
drop match_score
assert _N == 89

save "${College}/data/temp/dhew_helgerman_schools.dta", replace

merge 1:1 school_name_helgerman_lower using `helgerman_names_dict', assert(matched) nogen

joinby school_name_dhew_lower using `dhew_names', unmatched(both)

assert _merge > 1
drop _merge

/* keep medicalschool school

lab var medicalschool "Helgerman med school name"
lab var school "DHEW med school name"

 */

** match to AMA names to use the geographical information already collected there
tempfile dhew_names
save `dhew_names'

use "${College}/data/temp/ama_helgerman_schools_crosswalk.dta", clear
merge m:1 medicalschool using "${College}/data/temp/med_school_county_CZ.dta", keep(match) nogen
append using "${College}/data/temp/ama_med_school_county_CZ.dta"
keep medschoolname state_abb

replace medschoolname = "UNIV OF CA, IRVINE, CA COLL OF MED, IRVINE CA 9269" if medschoolname == "UNIV OF CA, IRVINE, CA COLL OF MED, IRVINE CA 9271"

gduplicates drop

preserve
    import delimited "https://www2.census.gov/geo/docs/reference/codes2020/national_state2020.txt", clear
    keep state state_name
    tempfile state_name
    save `state_name'
restore

join, by(state_abb=state) from(`state_name') keep(matched) nogen

cap drop school_name_ama_lower
gen school_name_ama_lower = regexr(medschoolname,state_abb+"\s+\d+","")
replace school_name_ama_lower = regexreplaceall(school_name_ama_lower,"\b"+state_abb+"\b",state_name)
replace school_name_ama_lower = strlower(school_name_ama_lower)
replace school_name_ama_lower = regexr(school_name_ama_lower, "(\s|^)sch ", regexs(1) + "school ") if regexm(school_name_ama_lower, "(\s|^)sch ")
replace school_name_ama_lower = regexr(school_name_ama_lower, "\bmed +coll\b", "medical college")
replace school_name_ama_lower = regexr(school_name_ama_lower, "(\s|^)coll +of", regexs(1) + "college of ") if regexm(school_name_ama_lower, "(\s|^)coll +of ")
replace school_name_ama_lower = regexr(school_name_ama_lower, "\bschool +of +med\b", "school of medicine")
replace school_name_ama_lower = regexr(school_name_ama_lower, "\b(college +of +med)|(col +med)\b", "college of medicine")
replace school_name_ama_lower = regexr(school_name_ama_lower, "(\s|^)univ(\s|,)", regexs(1)+"university"+regexs(2)) if regexm(school_name_ama_lower, "(\s|^)univ(\s|,)")
replace school_name_ama_lower = strtrim(stritrim(school_name_ama_lower))

gen rank = _n

tempfile ama_names_dict
save `ama_names_dict'

use school_name_dhew_lower id using `dhew_names', clear

matchit id school_name_dhew_lower using `ama_names_dict', idusing(rank) txtusing(school_name_ama_lower) sim(ngram_circ, 3) weights(log) threshold(0) gen(match_score) override stopwordsauto

drop rank id

bysort school_name_dhew_lower (match_score): keep if (match_score[_N] != 1) | match_score == 1

replace match_score = 1 if school_name_dhew_lower == "chicago medical school" &school_name_ama_lower == "chicago m s at r franklin u of med & sci, north ch"
replace match_score = 1 if school_name_dhew_lower == "geo wash university school of medicine" &school_name_ama_lower == "g washington university school med & hlth sci, washington d"
replace school_name_ama_lower = "lsu school of medicine in new orleans, new orleans" if school_name_dhew_lower == "la st university school of medicine"
/* https://www.mcw.edu/about-mcw/history-of-mcw/history-timeline */
replace match_score = 1 if school_name_dhew_lower == "marquette university school of medicine" & school_name_ama_lower == "medical college of wisconsin, milwaukee"
replace match_score = 1 if school_name_dhew_lower == "new york medical college" & school_name_ama_lower == "new york medical college, valhalla"
replace school_name_ama_lower = "umdnj-new jersey med sch, newark" if school_name_dhew_lower == "nj college of medicine & dent"
replace match_score = 1 if school_name_dhew_lower == "northwestern university medical school" & school_name_ama_lower == "nwu, feinberg school of medicine, chicago"
replace school_name_ama_lower = "umdnj-robt w johnson med sch, new brunswick" if school_name_dhew_lower == "rutgers st medical school"
replace match_score = 1 if school_name_dhew_lower == "university of cal school of medicine los angeles" & school_name_ama_lower == "d geffen school of medicine-ucla, los angeles"
replace match_score = 1 if school_name_dhew_lower == "university of chicago school of medicine" & school_name_ama_lower == "u of chgo div of bio sci pritzker school of medicine, chic"
/* https://www.muhealth.org/about-us/history */
replace match_score = 1 if school_name_dhew_lower == "university of missouri school of medicine" & school_name_ama_lower == "university of missouri, columbia school of medicine, columbia"
replace school_name_ama_lower = "keck school of medicine of the usc, los angeles" if school_name_dhew_lower == "university of sthrn cal school of medicine"
replace match_score = 1 if school_name_dhew_lower == "university of washington school of medicine" & school_name_ama_lower == "university of washington school of medicine, seattle"
replace match_score = 1 if school_name_dhew_lower == "va commonwealth medical college va" & school_name_ama_lower == "virginia commonwealth university, school of medicine, richmond"
replace match_score = 1 if school_name_dhew_lower == "woman's medical college" & school_name_ama_lower == "medical college of pennsylvania, philadelphia"

bysort school_name_dhew_lower (match_score): keep if _n == _N & match_score != 0
drop match_score

assert _N == 102

joinby school_name_ama_lower using `ama_names_dict', unmatched(both) 

assert _merge > 1
drop _merge

joinby school_name_dhew_lower using `dhew_names', unmatched(both)

assert _merge != 2
drop rank _merge id

drop if school_name_dhew_lower == ""

join cty_fips county_name czone, by(medicalschool) from("${College}/data/temp/med_school_county_CZ.dta") 

rename (cty_fips county_name czone) (=_helgerman)
drop _merge

join cty_fips county_name czone, from("${College}/data/temp/ama_med_school_county_CZ.dta") by(medschoolname)

replace cty_fips = cty_fips_helgerman if cty_fips == .
replace county_name = county_name_helgerman if county_name == ""
replace czone = czone_helgerman if czone == .

keep school school_name_dhew_lower medschoolname school_name_ama_lower state_abb state_name cty_fips county_name czone
drop if school_name_dhew_lower == ""

gduplicates drop

* save table of med schools, now with county and CZ info
save "${College}/data/temp/dhew_med_school_county_CZ.dta", replace

