clear all

use "${College}/data/temp/ipums_usa_cz.dta", clear

drop puma* cntygp* // geographic variables currently not needed

* edit and generate variables for -collapse- later
* occupation indicators
gen byte in_school = (school == 2) if inrange(school, 1, 2)

// require worker to be in the labor force to count as a physician/nurse
gen byte physician_any = (occ1950 == 75) & inlist(empstat,1,2)
gen byte physician_any_ns = (physician_any == 1) & (in_school == 0)

tab ind1950 if physician_any, sort
/* 869 is "Hospital", 868 is "Medical and other health services, except hospitals". The two explicit categories for hospitalist and non-hospitalist account for about 94% of the obs; currently lumping all non-hospital industries in the indicator */

gen byte physician_hospitalist = (physician_any == 1) & (ind1950 == 869) & inlist(empstat,1,2)
gen byte physician_nonhospitalist = (physician_any == 1) & (ind1950 != 869) & inlist(empstat,1,2)

gen byte physician_hospitalist_ns = (physician_hospitalist == 1) & (in_school == 0) & inlist(empstat,1,2)
gen byte physician_nonhospitalist_ns = (physician_nonhospitalist == 1) & (in_school == 0) & inlist(empstat,1,2)

* NOTE: 781: "Practical nurses" is under "Service Workers (not household)"; 58 and 59 are under "Professional, Technical"
* NOTE: 059 is "Nurses, student professional"
gen byte nurse = inlist(occ1950, 58, 781) & inlist(empstat,1,2)
gen byte nurse_ns = (nurse == 1) & (in_school == 0) & inlist(empstat,1,2)

* codes for missing and N/A -> properly assign .
foreach wage_var in incwage incbus incfarm {
    replace `wage_var' = . if incwage >= 999998
}
replace inctot = . if inctot >= 9999998 
replace incbusfm = . if incbusfm >= 99998

// bysort year: summ incbusfm incbus incfarm inctot

* odd bottom codes
replace incbus = -9900 if incbus == -9995 & year == 1980 // IPUMS docs says 1970 but most likely a typo; 1970 has min incbus 9900
replace incfarm = -9990 if incfarm == -9995 & year == 1980
replace inctot = -9900 if inctot == -9995 & year == 1980

* NOTE: 1960 lumps business and farm income, where as 1970-1990 has two separate variables. make a comparable variable by summing the two
replace incbusfm = incbus + incfarm if year != 1960
drop incbus incfarm

/*
NOTE: 

incwage topcodes:

year	topcode	cpi99	1999 $
1960	$25000 	5.725	$143125
1970	$50000 	4.540	$227000
1980	$75000 	2.295	$172125

incbusfm bottom- and topcodes:

year	bottom- and topcode	cpi99 	1999 $
1960	{-$9900, $25000}  	5.725 	{-$56677.5, $143125}

incbus bottom- and topcodes:

year 	bottom- and topcode	cpi99	1999 $
1970 	{-$9900, $50000}	4.540	{-$44946, $227000}
1980 	{-$9900, $75000}	2.295	{-$22720.5, $172125}

incfarm bottom- and topcodes:

year 	bottom- and topcode	cpi99	1999 $
1970 	{-$9900, $50000}	4.540	{-$44946, $227000}
1980 	{-$9900, $75000}	2.295	{-$22720.5, $172125}

FIXME: probably want common top-code, or truncate/winsorize
*/

foreach wage_var in incwage incbusfm inctot {
    gen `wage_var'_1999 = `wage_var' * cpi99
    gen `wage_var'_1999_physician = `wage_var'_1999 if (physician_any == 1)
}

* employment indicators
gen byte employed = (empstat == 1)
gen byte unemployed = (empstat == 2) 
gen byte nilf = (empstat == 3)

gen byte prime_age = inrange(age, 18, 65)
gen byte under_40 = (age <= 40)
gen byte female = (sex == 2)
drop sex

* birthplace indicator
// codes < 100 are US states, 100-120 are territories
// NOTE: this definition is not sufficient for citizenship; e.g., edge cases like American Somoa
// it also doesn't account for physicians born abroad but completed medical education in the U.S.
gen byte us_born = (bpl <= 120)

* "med school cohort" proxy variable
* NOTE: 
gen int cohort = (year - age) + 25 if physician_any
gen int cohort_piecewise = (year - age) + 25 if physician_any & inrange(age, 25, 34)

// define a "young" physician as one who likely graduated in the last 10 years (specifically, since we can only proxy for this, one who is aged between 25 and 34 years old) 
gen byte physician_any_young = physician_any & inrange(age, 25, 34)

* label new vars
lab var physician_any "Physician or surgeon (occ1950 == 75)"
lab var physician_hospitalist "Physician or surgeon (occ1950 == 75); works in hospital (ind1950 == 869)"
lab var physician_nonhospitalist "Physician or surgeon (occ1950 == 75); does not work in hospital (ind1950 != 869)"

lab var physician_any_young "Physician or surgeon (occ1950 == 75); age in [25, 34]"

lab var nurse "Professional/student nurse, or practical nurse (occ1950 in {58, 781})"
lab var in_school "currently/recently attended school"

lab var incwage_1999 "Wage and salary income, 1999 US\$"
lab var incwage_1999_physician "Physician's wage and salary income, 1999 US\$"
lab var incbusfm_1999 "Business and farm income, 1999 US\$"
lab var incbusfm_1999_physician "Physician's business and farm income, 1999 US\$"
lab var inctot_1999 "Total personal income, 1999 US\$"
lab var inctot_1999_physician "Physician's total personal income, 1999 US\$"

lab var employed "Employed"
lab var unemployed "Unemployed"
lab var nilf "Not in labor force"

lab var prime_age "Age in [18, 65]"
lab var under_40 "Age <= 40"

lab def FEMALE 0 "Male" 1 "Female"
lab val female FEMALE
lab var female "Female"

lab var us_born "Born in the U.S. or its territory"

lab var cohort "Proxied graduation cohort: birth year + 25; any age"
lab var cohort_piecewise "Proxied graduation cohort: birth year + 25; age between [25,34]"

foreach occ in physician_any physician_hospitalist physician_nonhospitalist nurse {
    quiet tab in_school `occ', matcell(tmp)
    di "`occ': `=tmp[2,2]'/`=tmp[1,2]+tmp[2,2]' in school (`=round(tmp[2,2]/(tmp[1,2]+tmp[2,2]),0.0001)*100'%)"
    tab `occ' under_40 if missing(in_school)
    tab `occ' sample if missing(in_school)
}

save "${College}/data/clean/ipums_usa_cz-constructed_vars.dta", replace

if c(stata_version) < 17 | c(edition_real) != "MP" {
    * in Stata 17+, MP, the native collapse might be faster;
    * but in other versions, gcollapse might be faster -> use gcollapse
    local g g
}
preserve 
    #delimit ;
    `g'collapse
        (sum) physician_* nurse* 
        (mean) inc*1999* 
        (median) inctot_1999_median=inctot_1999
            incwage_1999_median=incwage_1999
            incbusfm_1999_median=incbusfm_1999
            inctot_1999_physician_median=inctot_1999_physician
            incwage_1999_physician_median=incwage_1999_physician
            incbusfm_1999_physician_median=incbusfm_1999_physician
        (count) pop=sample 
        (sum) pop_prime_age=prime_age 
            pop_employed=employed 
            pop_unemployed=unemployed 
            pop_nilf=nilf 
        /* (semean) inctot_1999_se=inctot_1999
            incwage_1999_se=incwage_1999
            incbusfm_1999_se=incbusfm_1999
            inctot_1999_physician_se=inctot_1999_physician
            incwage_1999_physician_se=incwage_1999_physician
            incbusfm_1999_physician_se=incbusfm_1999_physician */
        [pweight=perwt_adj], by(year czone) fast;
    #delimit cr
    * incorporate med school info by CZ
    fmerge m:1 czone using "${College}/data/clean/CZ_med_school_freqs.dta", assert(1 3) nogen

    replace n_med_schools = 0 if n_med_schools == .
    gen byte has_med_school = (n_med_schools > 0)

    lab var n_med_schools "Number of medical schools in CZ"
    lab var has_med_school "CZ has at least one medical school"

    save "${College}/data/clean/collapsed_sample-year_CZ.dta", replace
restore
preserve
    #delimit ;
    `g'collapse
        (sum) physician_* nurse* 
        (mean) inc*1999* 
        (median) inctot_1999_median=inctot_1999
            incwage_1999_median=incwage_1999
            incbusfm_1999_median=incbusfm_1999
            inctot_1999_physician_median=inctot_1999_physician
            incwage_1999_physician_median=incwage_1999_physician
            incbusfm_1999_physician_median=incbusfm_1999_physician
        (count) pop=sample 
        (sum) pop_prime_age=prime_age 
            pop_employed=employed 
            pop_unemployed=unemployed 
            pop_nilf=nilf 
        [pweight=perwt_adj], by(year czone female) fast;
    #delimit cr
    * incorporate med school info by CZ
    fmerge m:1 czone using "${College}/data/clean/CZ_med_school_freqs.dta", assert(1 3) nogen

    replace n_med_schools = 0 if n_med_schools == .
    gen byte has_med_school = (n_med_schools > 0)

    lab var n_med_schools "Number of medical schools in CZ"
    lab var has_med_school "CZ has at least one medical school"

    save "${College}/data/clean/collapsed_sample-year_CZ_sex.dta", replace
restore
preserve
    #delimit ;
    `g'collapse
        (sum) physician_* nurse* 
        (mean) inc*1999* 
        (median) inctot_1999_median=inctot_1999
            incwage_1999_median=incwage_1999
            incbusfm_1999_median=incbusfm_1999
            inctot_1999_physician_median=inctot_1999_physician
            incwage_1999_physician_median=incwage_1999_physician
            incbusfm_1999_physician_median=incbusfm_1999_physician
        (count) pop=sample 
        (sum) pop_prime_age=prime_age 
            pop_employed=employed 
            pop_unemployed=unemployed 
            pop_nilf=nilf 
        [pweight=perwt_adj], by(year czone female under_40) fast;
    #delimit cr
    * incorporate med school info by CZ
    fmerge m:1 czone using "${College}/data/clean/CZ_med_school_freqs.dta", assert(1 3) nogen

    replace n_med_schools = 0 if n_med_schools == .
    gen byte has_med_school = (n_med_schools > 0)

    lab var n_med_schools "Number of medical schools in CZ"
    lab var has_med_school "CZ has at least one medical school"

    save "${College}/data/clean/collapsed_sample-year_CZ_sex_age.dta", replace
restore
preserve
    // * collapsing by cohort pools across years; simple adjustment by # of sample years
    // quiet gdistinct year
    // replace perwt_adj = perwt_adj / r(ndistinct)

    #delimit ;
    `g'collapse
        (sum) physician_* nurse* 
        (mean) inc*1999* 
        (median) inctot_1999_median=inctot_1999
            incwage_1999_median=incwage_1999
            incbusfm_1999_median=incbusfm_1999
            inctot_1999_physician_median=inctot_1999_physician
            incwage_1999_physician_median=incwage_1999_physician
            incbusfm_1999_physician_median=incbusfm_1999_physician
        (count) pop=sample 
        (sum) pop_prime_age=prime_age 
            pop_employed=employed 
            pop_unemployed=unemployed 
            pop_nilf=nilf 
        if !missing(cohort)
        [pweight=perwt_adj], by(czone female cohort) fast;
    #delimit cr
    * incorporate med school info by CZ
    fmerge m:1 czone using "${College}/data/clean/CZ_med_school_freqs.dta", assert(1 3) nogen

    replace n_med_schools = 0 if n_med_schools == .
    gen byte has_med_school = (n_med_schools > 0)

    lab var n_med_schools "Number of medical schools in CZ"
    lab var has_med_school "CZ has at least one medical school"

    save "${College}/data/clean/collapsed_sample-CZ_sex_cohort.dta", replace
restore
preserve
    // * collapsing by cohort pools across years; simple adjustment by # of sample years
    // quiet gdistinct year
    // replace perwt_adj = perwt_adj / r(ndistinct)

    #delimit ;
    `g'collapse
        (sum) physician_* nurse* 
        (mean) inc*1999* 
        (median) inctot_1999_median=inctot_1999
            incwage_1999_median=incwage_1999
            incbusfm_1999_median=incbusfm_1999
            inctot_1999_physician_median=inctot_1999_physician
            incwage_1999_physician_median=incwage_1999_physician
            incbusfm_1999_physician_median=incbusfm_1999_physician
        (count) pop=sample 
        (sum) pop_prime_age=prime_age 
            pop_employed=employed 
            pop_unemployed=unemployed 
            pop_nilf=nilf 
        if !missing(cohort_piecewise)
        [pweight=perwt_adj], by(czone female cohort_piecewise) fast;
    #delimit cr
    * incorporate med school info by CZ
    fmerge m:1 czone using "${College}/data/clean/CZ_med_school_freqs.dta", assert(1 3) nogen

    replace n_med_schools = 0 if n_med_schools == .
    gen byte has_med_school = (n_med_schools > 0)

    lab var n_med_schools "Number of medical schools in CZ"
    lab var has_med_school "CZ has at least one medical school"

    save "${College}/data/clean/collapsed_sample-CZ_sex_cohort_piecewise.dta", replace
restore
preserve 
    #delimit ;
    `g'collapse
        (sum) physician_* nurse* 
        (mean) inc*1999* 
        (median) inctot_1999_median=inctot_1999
            incwage_1999_median=incwage_1999
            incbusfm_1999_median=incbusfm_1999
            inctot_1999_physician_median=inctot_1999_physician
            incwage_1999_physician_median=incwage_1999_physician
            incbusfm_1999_physician_median=incbusfm_1999_physician
        (count) pop=sample 
        (sum) pop_prime_age=prime_age 
            pop_employed=employed 
            pop_unemployed=unemployed 
            pop_nilf=nilf 
        /* (semean) inctot_1999_se=inctot_1999
            incwage_1999_se=incwage_1999
            incbusfm_1999_se=incbusfm_1999
            inctot_1999_physician_se=inctot_1999_physician
            incwage_1999_physician_se=incwage_1999_physician
            incbusfm_1999_physician_se=incbusfm_1999_physician */
        [pweight=perwt_adj], by(year czone us_born) fast;
    #delimit cr
    * incorporate med school info by CZ
    fmerge m:1 czone using "${College}/data/clean/CZ_med_school_freqs.dta", assert(1 3) nogen

    replace n_med_schools = 0 if n_med_schools == .
    gen byte has_med_school = (n_med_schools > 0)

    lab var n_med_schools "Number of medical schools in CZ"
    lab var has_med_school "CZ has at least one medical school"

    save "${College}/data/clean/collapsed_sample-year_CZ_nationality.dta", replace
restore
preserve
    #delimit ;
    `g'collapse
        (sum) physician_* nurse* 
        (mean) inc*1999* 
        (median) inctot_1999_median=inctot_1999
            incwage_1999_median=incwage_1999
            incbusfm_1999_median=incbusfm_1999
            inctot_1999_physician_median=inctot_1999_physician
            incwage_1999_physician_median=incwage_1999_physician
            incbusfm_1999_physician_median=incbusfm_1999_physician
        (count) pop=sample 
        (sum) pop_prime_age=prime_age 
            pop_employed=employed 
            pop_unemployed=unemployed 
            pop_nilf=nilf 
        [pweight=perwt_adj], by(year czone female us_born) fast;
    #delimit cr
    * incorporate med school info by CZ
    fmerge m:1 czone using "${College}/data/clean/CZ_med_school_freqs.dta", assert(1 3) nogen

    replace n_med_schools = 0 if n_med_schools == .
    gen byte has_med_school = (n_med_schools > 0)

    lab var n_med_schools "Number of medical schools in CZ"
    lab var has_med_school "CZ has at least one medical school"

    save "${College}/data/clean/collapsed_sample-year_CZ_sex_nationality.dta", replace
restore
preserve
    #delimit ;
    `g'collapse
        (sum) physician_* nurse* 
        (mean) inc*1999* 
        (median) inctot_1999_median=inctot_1999
            incwage_1999_median=incwage_1999
            incbusfm_1999_median=incbusfm_1999
            inctot_1999_physician_median=inctot_1999_physician
            incwage_1999_physician_median=incwage_1999_physician
            incbusfm_1999_physician_median=incbusfm_1999_physician
        (count) pop=sample 
        (sum) pop_prime_age=prime_age 
            pop_employed=employed 
            pop_unemployed=unemployed 
            pop_nilf=nilf 
        [pweight=perwt_adj], by(year czone female under_40 us_born) fast;
    #delimit cr
    * incorporate med school info by CZ
    fmerge m:1 czone using "${College}/data/clean/CZ_med_school_freqs.dta", assert(1 3) nogen

    replace n_med_schools = 0 if n_med_schools == .
    gen byte has_med_school = (n_med_schools > 0)

    lab var n_med_schools "Number of medical schools in CZ"
    lab var has_med_school "CZ has at least one medical school"

    save "${College}/data/clean/collapsed_sample-year_CZ_sex_age_nationality.dta", replace
restore
preserve
    // * collapsing by cohort pools across years; simple adjustment by # of sample years
    // quiet gdistinct year
    // replace perwt_adj = perwt_adj / r(ndistinct)

    #delimit ;
    `g'collapse
        (sum) physician_* nurse* 
        (mean) inc*1999* 
        (median) inctot_1999_median=inctot_1999
            incwage_1999_median=incwage_1999
            incbusfm_1999_median=incbusfm_1999
            inctot_1999_physician_median=inctot_1999_physician
            incwage_1999_physician_median=incwage_1999_physician
            incbusfm_1999_physician_median=incbusfm_1999_physician
        (count) pop=sample 
        (sum) pop_prime_age=prime_age 
            pop_employed=employed 
            pop_unemployed=unemployed 
            pop_nilf=nilf 
        if !missing(cohort)
        [pweight=perwt_adj], by(czone female cohort us_born) fast;
    #delimit cr
    * incorporate med school info by CZ
    fmerge m:1 czone using "${College}/data/clean/CZ_med_school_freqs.dta", assert(1 3) nogen

    replace n_med_schools = 0 if n_med_schools == .
    gen byte has_med_school = (n_med_schools > 0)

    lab var n_med_schools "Number of medical schools in CZ"
    lab var has_med_school "CZ has at least one medical school"

    save "${College}/data/clean/collapsed_sample-CZ_sex_cohort_nationality.dta", replace
restore
preserve
    // * collapsing by cohort pools across years; simple adjustment by # of sample years
    // quiet gdistinct year
    // replace perwt_adj = perwt_adj / r(ndistinct)

    #delimit ;
    `g'collapse
        (sum) physician_* nurse* 
        (mean) inc*1999* 
        (median) inctot_1999_median=inctot_1999
            incwage_1999_median=incwage_1999
            incbusfm_1999_median=incbusfm_1999
            inctot_1999_physician_median=inctot_1999_physician
            incwage_1999_physician_median=incwage_1999_physician
            incbusfm_1999_physician_median=incbusfm_1999_physician
        (count) pop=sample 
        (sum) pop_prime_age=prime_age 
            pop_employed=employed 
            pop_unemployed=unemployed 
            pop_nilf=nilf 
        if !missing(cohort_piecewise)
        [pweight=perwt_adj], by(czone female cohort_piecewise us_born) fast;
    #delimit cr
    * incorporate med school info by CZ
    fmerge m:1 czone using "${College}/data/clean/CZ_med_school_freqs.dta", assert(1 3) nogen

    replace n_med_schools = 0 if n_med_schools == .
    gen byte has_med_school = (n_med_schools > 0)

    lab var n_med_schools "Number of medical schools in CZ"
    lab var has_med_school "CZ has at least one medical school"

    save "${College}/data/clean/collapsed_sample-CZ_sex_cohort_piecewise_nationality.dta", replace
restore