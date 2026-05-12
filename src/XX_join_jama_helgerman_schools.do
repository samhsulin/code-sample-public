clear all
set more off

cd "${College}/"

**# 1960
import delimited "${College}/data/raw/jama_tables/jama_174_11_013-table.csv", clear

gen id = _n

tempfile table1960
save `table1960'

use medicalschool rank if medicalschool != "Total" using "${College}/data/temp/med_school_county_CZ.dta", clear

matchit rank medicalschool using `table1960', idusing(id) txtusing(institution) sim(ngram_circ, 2) threshold(0) gen(match_score)

drop rank id

bysort medicalschool (match_score): keep if (match_score[_N] != 1) | match_score == 1

* manually tweak scores for name changes, imperfect match, new schools, etc.
* if the pair with the highest match score is less than 1 but is accurate, don't need to do anything
// br if match_score != 1

/* California College of Medicine granted its first MD degree in 1962 and should have no matches in 1960; 
https://www.lib.uci.edu/sites/all/themerger/birth-of-uci-college-of-medicine.php */
replace match_score = 0 if medicalschool == "California College of Medicine"
/* Loma Linda's med school was called College of Medical Evangelists until 1961 */
replace match_score = 1 if medicalschool == "Loma Linda University"
replace institution = "College of Medical Evangelists" if medicalschool == "Loma Linda University"
/* Rutgers medical school didn't exist in 1960; https://njms.rutgers.edu/about_njms/timeline.php */
replace match_score = 0 if medicalschool == "Rutgers State University"
/* SUNY Buffalo was University of Buffalo, but the 1960 table has neither */
replace match_score = 0 if medicalschool == "State University of New York at Buffalo"
replace match_score = 1 if medicalschool == "Tufts University School of Medicine" & institution == "Tufts College Medical School"
/* UK College of Medicine established only in 1960; https://lextoday.6amcity.com/university-kentucky-healthcare-lexington-ukhealthcare */
replace match_score = 0 if medicalschool == "University of Kentucky"
/* UNM med school started in 1964 */
replace match_score = 0 if medicalschool == "University of New Mexico"

bysort medicalschool (match_score): keep if _n == _N & match_score != 0

* we dropped 5 schools that don't have matches
assert _N == 84
drop match_score
save "${College}/data/temp/med_school_names_1960_crosswalk.dta", replace

**# 1969
import delimited "${College}/data/raw/jama_tables/jama_210_8_025-table.csv", clear

tempfile table1969
save `table1969'

use medicalschool rank if medicalschool != "Total" using "${College}/data/temp/med_school_county_CZ.dta", clear

matchit rank medicalschool using `table1969', idusing(no) txtusing(medical_school) sim(ngram_circ, 2) threshold(0) gen(match_score)

drop rank no

bysort medicalschool (match_score): keep if (match_score[_N] != 1) | match_score == 1

* manually tweak scores for name changes, imperfect match, new schools, etc.
* if the pair with the highest match score is less than 1 but is accurate, don't need to do anything
// br if match_score != 1

/* California College of Medicine became part of UC Irvine in the late 1960s; 
https://www.lib.uci.edu/sites/all/themerger/birth-of-uci-college-of-medicine.php 
(this is the highest score match, but only by coincidence) */
replace match_score = 1 if medicalschool == "California College of Medicine" & medical_school == "University of California Irvine"
/* UChicago's med school is Pritzker; Chicago Medical is a different institution */
replace match_score = 1 if medicalschool == "University of Chicago" & medical_school == "University of Chicago Pritzker School of Medicine"

bysort medicalschool (match_score): keep if _n == _N & match_score != 0

* no schools were dropped
assert _N == 89
drop match_score
save "${College}/data/temp/med_school_names_1969_crosswalk.dta", replace

**# 1980
import delimited "${College}/data/raw/jama_tables/jama_244_25_009-table.csv", clear
// drop these basic science schools; orig. note is "Two-year program--basic medical sciences."
drop if school_name == "Morehouse" | school_name == "Minnesota Duluth"

gen id = _n

tempfile table1980
save `table1980'

use medicalschool rank if medicalschool != "Total" using "${College}/data/temp/med_school_county_CZ.dta", clear

* the 1980 table severely truncates school names --> ignore stopwords and use weights
matchit rank medicalschool using `table1980', idusing(id) txtusing(school_name) sim(ngram_circ, 2) threshold(0) gen(match_score) stopwordsauto weight(log)

drop rank id

* manually tweak scores for name changes, imperfect match, new schools, etc.
* if the pair with the highest match score is less than 1 but is accurate, don't need to do anything
// br if match_score != 1

/* "Washington University" (in St. Louis, MO) incorrectly matches perfectly to
 "Washington University of" due to removal of stopwords; correct this before filtering */
replace match_score = 1 if medicalschool == "Washington University" & school_name == "Washington St Louis"
replace match_score = 0 if medicalschool == "Washington University" & school_name == "Washington University of"

bysort medicalschool (match_score): keep if (match_score[_N] != 1) | match_score == 1


/* California College of Medicine became part of UC Irvine in the late 1960s; 
https://www.lib.uci.edu/sites/all/themerger/birth-of-uci-college-of-medicine.php */
replace match_score = 1 if medicalschool == "California College of Medicine" & school_name == "California Irvine"
/* NOTE: JAMA table incorrectly lists "Indiana, Univ of"; the state university in
Indiana is called Indiana University */
/* LSU med school was first/primarily in New Orleans; https://www.medschool.lsuhsc.edu/alumni_affairs/history.aspx#early*/
replace match_score = 1 if medicalschool == "Louisiana State University" & school_name == "Louisiana New Orleans"
/* Marquette's  med school became Medical College of Wisconsin in 1970;
https://www.mcw.edu/about-mcw/history-of-mcw/history-timeline*/
replace match_score = 1 if medicalschool == "Marquette University"
replace school_name = "Wisconsin Med Coll of" if medicalschool == "Marquette University"
/* Seton Hall became NJCMD in 1965; https://njms.rutgers.edu/about_njms/timeline.php */
replace match_score = 1 if medicalschool == "New Jersey College of Medicine, Seton Hall University" & school_name == "CMDNJ-New Jersey"
/* UChicago's med school is Pritzker; Chicago Medical is a different institution */
replace match_score = 1 if medicalschool == "University of Chicago" & school_name == "Chicago Pritzker"
/* https://medicine.missouri.edu/150; https://www.muhealth.org/about-us/history; in Columbia, MO 
(this is the highest score match, but only by coincidence) */
replace match_score = 1 if medicalschool == "University of Missouri" & school_name == "Missouri Columbia"
/* UT "medical branch" is in Galveston;https://www.utmb.edu/som/home/history-past-deans */
replace match_score = 1 if medicalschool == "University of Texas, medical branch" & school_name == "Texas Galveston"
/* Woman's Medical College [of Pennsylvania] became the co-ed Pennsylvania Medical College in/after 1970;
 https://philadelphiaencyclopedia.org/essays/womans-medical-college-of-pennsylvania/  */
replace match_score = 1 if medicalschool == "Woman's Medical College" & school_name == "Pennsylvania Med Coll of"
 
// NOTE: numerous "College"'s became "University"'s, and the 
// 	fuzzy matching has no false positives with our lists of schools


bysort medicalschool (match_score): keep if _n == _N & match_score != 0

* no schools were dropped
assert _N == 89
drop match_score
save "${College}/data/temp/med_school_names_1980_crosswalk.dta", replace

**# join enrollment numbers to med school CZ dataset
import delimited "${College}/data/raw/jama_tables/jama_174_11_013-table.csv", clear
drop if institution == "Totals"
* correct some formatting/Claude mistakes
replace students_men = . if institution == "Woman's Medical College of Pennsylvania"
replace students_women = 185 if institution == "Woman's Medical College of Pennsylvania"
replace graduates_men = . if institution == "Woman's Medical College of Pennsylvania" 
replace graduates_women = 40 if institution == "Woman's Medical College of Pennsylvania"

replace graduates_women = . if institution == "University of Utah" 
replace graduates_women = 2 if institution == "University of Vermont"

fmerge 1:1 institution using "${College}/data/temp/med_school_names_1960_crosswalk.dta", nogen assert(matched)
tempfile table1960
save `table1960'

import delimited "${College}/data/raw/jama_tables/jama_210_8_025-table.csv", clear
drop if state == "Totals"
drop state no
fmerge 1:1 medical_school using "${College}/data/temp/med_school_names_1969_crosswalk.dta", nogen assert(master matched) keep(matched)
tempfile table1969
save `table1969'

import delimited "${College}/data/raw/jama_tables/jama_244_25_009-table.csv", clear
// drop these basic science schools; orig. note is "Two-year program--basic medical sciences."
drop if school_name == "Morehouse" | school_name == "Minnesota Duluth"
drop state total_enrollment
fmerge 1:1 school_name using "${College}/data/temp/med_school_names_1980_crosswalk.dta", nogen assert(master matched) keep(matched)
tempfile table1980
save `table1980'

use if medicalschool != "Total" using "${College}/data/temp/med_school_county_CZ.dta", clear
drop men numberwomen percentwomen

fmerge 1:1 medicalschool using `table1960', nogen
rename (students_men students_women graduates_men graduates_women) (=_60)

fmerge 1:1 medicalschool using `table1969', nogen
rename (students_men students_women graduates_men graduates_women) (=_69)

fmerge 1:1 medicalschool using `table1980', nogen
gen students_men = first_year_men + intermediate_men
gen students_women = first_year_women + intermediate_women
drop first_year_* intermediate_*
rename (students_men students_women graduates_men graduates_women) (=_80)

rename (medicalschool institution medical_school school_name) (school_name_helgerman school_name_60 school_name_69 school_name_80)

order school_name_helgerman school_name_60 school_name_69 school_name_80

foreach year in 60 69 80 {
	replace students_men_`year' = 0 if missing(students_men_`year')
	replace students_women_`year' = 0 if missing(students_women_`year')
	replace graduates_men_`year' = 0 if missing(graduates_men_`year')
	replace graduates_women_`year' = 0 if missing(graduates_women_`year')

	/* gen enrollment_men_`year' = students_men_`year' + graduates_men_`year'
	gen enrollment_women_`year' = students_women_`year' + graduates_women_`year' */
}

reshape long school_name_ students_men_ students_women_ graduates_men_ graduates_women_ /* enrollment_men_ enrollment_women_ */, ///
	i(school_name_helgerman) ///
	j(year)
	
rename (*_) (*)
replace year = year + 1900

compress
save "${College}/data/clean/med_school_enrollment_panel.dta", replace

