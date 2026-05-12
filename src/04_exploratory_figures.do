clear all 

**# national trends over time
use physician* nurse* /* pop* */ year female using "${College}/data/clean/collapsed_sample-year_CZ_sex.dta", clear

collapse (sum) physician* nurse* /* pop* */, by(year female)

lab var physician_any "physician"
lab var physician_hospitalist "hospitalists"
lab var physician_nonhospitalist "non-hospitalists"
lab var nurse "nurse"

lab var physician_any_ns "physician, not in school"
lab var physician_hospitalist_ns "hospitalists, not in school"
lab var physician_nonhospitalist_ns "non-hospitalists, not in school"
lab var nurse_ns "nurse, not in school"

foreach var in physician_hospitalist physician_nonhospitalist physician_any nurse {
    #delimit ;
    twoway 
        (line `var' year if female == 0,
            yaxis(1)) 
        (line `var' year if female == 1, 
            yaxis(2)),
        title("`: variable label `var''")
        ytitle("count, male", axis(1))
        ytitle("count, female", axis(2))
        xlabel(1960(10)1980)
        ylabel(, format("%10.0fc") axis(1))
        ylabel(, format("%10.0fc") axis(2))
        legend(
            order(
                1 "Male"
                2 "Female"
            )
        )
        name(`var', replace)
        ;
    #delimit cr
    graph close
}
grc1leg2 physician_hospitalist physician_nonhospitalist physician_any nurse, lrows(1)
graph export "${College}/output/graphs/physicians_nurses_trends.pdf", name(Graph) replace

foreach var in physician_hospitalist_ns physician_nonhospitalist_ns physician_any_ns nurse_ns {
    #delimit ;
    twoway 
        (line `var' year if female == 0,
            yaxis(1)) 
        (line `var' year if female == 1, 
            yaxis(2)),
        title("`: variable label `var''")
        ytitle("count, male", axis(1))
        ytitle("count, female", axis(2))
        xlabel(1960(10)1980)
        ylabel(, format("%10.0fc") axis(1))
        ylabel(, format("%10.0fc") axis(2))
        legend(
            order(
                1 "Male"
                2 "Female"
            )
        )
        name(`var', replace)
        ;
    #delimit cr
    graph close
}
grc1leg2 physician_hospitalist_ns physician_nonhospitalist_ns physician_any_ns nurse_ns, lrows(1)
graph export "${College}/output/graphs/physicians_nurses_trends-not_in_school.pdf", name(Graph) replace

foreach var of varlist physician_* nurse* {
    bysort year (female): replace `var' = (`var'[2]) / (`var'[1]+`var'[2])
    replace `var' = 0 if `var' == .
}
bysort year (female): drop if _n ==  2
drop female

lab var physician_any "female physician share"
lab var physician_hospitalist "female hospitalists share"
lab var physician_nonhospitalist "female non-hospitalists share"
lab var nurse "female nurse share"

lab var physician_any_ns "female physician share, not in school"
lab var physician_hospitalist_ns "female hospitalists share, not in school"
lab var physician_nonhospitalist_ns "female non-hospitalists share, not in school"
lab var nurse_ns "female nurse share, not in school"

foreach var in physician_hospitalist physician_nonhospitalist physician_any nurse {
    #delimit ;
    twoway 
        (line `var' year),
        title("`: variable label `var''")
        ytitle("")
        xlabel(1960(10)1980)
        ylabel(, format("%3.2f"))
        name(`var', replace)
        ;
    #delimit cr
    graph close
}
graph combine physician_hospitalist physician_nonhospitalist physician_any nurse
graph export "${College}/output/graphs/female_shares_trends.pdf", name(Graph) replace

foreach var in physician_hospitalist_ns physician_nonhospitalist_ns physician_any_ns nurse_ns {
    #delimit ;
    twoway 
        (line `var' year),
        title("`: variable label `var''")
        ytitle("")
        xlabel(1960(10)1980)
        ylabel(, format("%3.2f"))
        name(`var', replace)
        ;
    #delimit cr
    graph close
}
graph combine physician_hospitalist_ns physician_nonhospitalist_ns physician_any_ns nurse_ns
graph export "${College}/output/graphs/female_shares_trends-not_in_school.pdf", name(Graph) replace

**# CZ with/out medical school
use physician* nurse* /* pop* */ n_med_schools has_med_school year female using "${College}/data/clean/collapsed_sample-year_CZ_sex.dta", clear

collapse (sum) physician* nurse*, by(year female has_med_school)
foreach var of varlist physician* nurse* {
    bysort year has_med_school (female): replace `var' = (`var'[2]) / (`var'[1]+`var'[2])
    replace `var' = 0 if `var' == .
}
bysort year has_med_school (female): drop if _n ==  2
drop female

lab var physician_any "female physician share"
lab var physician_hospitalist "female hospitalists share"
lab var physician_nonhospitalist "female non-hospitalists share"
lab var nurse "female nurse share"

foreach var in physician_hospitalist physician_nonhospitalist physician_any nurse {
    #delimit ;
    twoway 
        (line `var' year if has_med_school == 1)
        (line `var' year if has_med_school == 0)
        ,
        title("`: variable label `var''")
        ytitle("")
        xlabel(1960(10)1980)
        ylabel(, format("%3.2f"))
        legend(
            order(
                1 "CZ has med school"
                2 "no med school"
            )
        )
        name(`var', replace)
        ;
    #delimit cr
    graph close
}

grc1leg2 physician_hospitalist physician_nonhospitalist physician_any nurse, lrows(1)
graph export "${College}/output/graphs/female_shares_trend-by_med_CZ.pdf", name(Graph) replace

**# CZ with/out medical school, by age
use physician* nurse /* pop* */ n_med_schools has_med_school year female under_40 using "${College}/data/clean/collapsed_sample-year_CZ_sex_age.dta", clear

collapse (sum) physician* nurse, by(year female has_med_school under_40)
order year female has_med_school under_40
foreach var in physician_any physician_hospitalist physician_nonhospitalist nurse {
    bysort year has_med_school under_40 (female): replace `var' = (`var'[2]) / (`var'[1]+`var'[2]) 
    replace `var' = 0 if `var' == .
}
bysort year has_med_school under_40 (female): drop if _n ==  2
drop female

lab var physician_any "female physician share"
lab var physician_hospitalist "female hospitalists share"
lab var physician_nonhospitalist "female non-hospitalists share"
lab var nurse "female nurse share"

foreach var in physician_hospitalist physician_nonhospitalist physician_any nurse {
    #delimit ;
    twoway 
        (line `var' year if has_med_school == 1 & under_40 == 1)
        (line `var' year if has_med_school == 0 & under_40 == 1)
        ,
        title("`: variable label `var''")
        ytitle("")
        xlabel(1960(10)1980)
        ylabel(, format("%3.2f"))
        legend(
            order(
                1 "CZ has med school"
                2 "no med school"
            )
        )
        name(`var', replace)
        ;
    #delimit cr
    graph close
}
grc1leg2 physician_hospitalist physician_nonhospitalist physician_any nurse, lrows(1)
graph export "${College}/output/graphs/female_shares_trend_le40-by_med_CZ.pdf", name(Graph) replace

foreach var in physician_hospitalist physician_nonhospitalist physician_any nurse {
    #delimit ;
    twoway 
        (line `var' year if has_med_school == 1 & under_40 == 0)
        (line `var' year if has_med_school == 0 & under_40 == 0)
        ,
        title("`: variable label `var''")
        ytitle("")
        xlabel(1960(10)1980)
        ylabel(, format("%3.2f"))
        legend(
            order(
                1 "CZ has med school"
                2 "no med school"
            )
        )
        name(`var', replace)
        ;
    #delimit cr
    graph close
}
grc1leg2 physician_hospitalist physician_nonhospitalist physician_any nurse, lrows(1)
graph export "${College}/output/graphs/female_shares_trend_gt40-by_med_CZ.pdf", name(Graph) replace

**# CZ with/out medical school, by age and whether US-born
use physician* nurse /* pop* */ n_med_schools has_med_school year female under_40 us_born using "${College}/data/clean/collapsed_sample-year_CZ_sex_age_nationality.dta", clear

collapse (sum) physician* nurse, by(year female has_med_school under_40 us_born)
order year female has_med_school under_40 us_born
foreach var in physician_any physician_hospitalist physician_nonhospitalist nurse {
    bysort year has_med_school under_40 us_born (female): replace `var' = (`var'[2]) / (`var'[1]+`var'[2]) 
    replace `var' = 0 if `var' == .
}
bysort year has_med_school under_40 us_born (female): drop if _n ==  2
drop female

lab var physician_any "female physician share"
lab var physician_hospitalist "female hospitalists share"
lab var physician_nonhospitalist "female non-hospitalists share"
lab var nurse "female nurse share"

foreach var in physician_hospitalist physician_nonhospitalist physician_any nurse {
    #delimit ;
    twoway 
        (line `var' year if has_med_school == 1 & under_40 == 1 & us_born == 1)
        (line `var' year if has_med_school == 0 & under_40 == 1 & us_born == 1)
        ,
        title("`: variable label `var''")
        ytitle("")
        xlabel(1960(10)1980)
        ylabel(, format("%3.2f"))
        legend(
            order(
                1 "CZ has med school"
                2 "no med school"
            )
        )
        name(`var', replace)
        note("Note: age <= 40; US-born")
        ;
    #delimit cr
    graph close
}
grc1leg2 physician_hospitalist physician_nonhospitalist physician_any nurse, lrows(1) notetonote
graph export "${College}/output/graphs/female_shares_trend_le40-us_born_by_med_CZ.pdf", name(Graph) replace

foreach var in physician_hospitalist physician_nonhospitalist physician_any nurse {
    #delimit ;
    twoway 
        (line `var' year if has_med_school == 1 & under_40 == 1 & us_born == 0)
        (line `var' year if has_med_school == 0 & under_40 == 1 & us_born == 0)
        ,
        title("`: variable label `var''")
        ytitle("")
        xlabel(1960(10)1980)
        ylabel(, format("%3.2f"))
        legend(
            order(
                1 "CZ has med school"
                2 "no med school"
            )
        )
        name(`var', replace)
        note("Note: age <= 40; non-US-born")
        ;
    #delimit cr
    graph close
}
grc1leg2 physician_hospitalist physician_nonhospitalist physician_any nurse, lrows(1) notetonote
graph export "${College}/output/graphs/female_shares_trend_le40-non_us_born_by_med_CZ.pdf", name(Graph) replace

foreach var in physician_hospitalist physician_nonhospitalist physician_any nurse {
    #delimit ;
    twoway 
        (line `var' year if has_med_school == 1 & under_40 == 0 & us_born == 1)
        (line `var' year if has_med_school == 0 & under_40 == 0 & us_born == 1)
        ,
        title("`: variable label `var''")
        ytitle("")
        xlabel(1960(10)1980)
        ylabel(, format("%3.2f"))
        legend(
            order(
                1 "CZ has med school"
                2 "no med school"
            )
        )
        name(`var', replace)
        note("Note: age > 40; US-born")
        ;
    #delimit cr
    graph close
}
grc1leg2 physician_hospitalist physician_nonhospitalist physician_any nurse, lrows(1) notetonote
graph export "${College}/output/graphs/female_shares_trend_gt40-us_born-by_med_CZ.pdf", name(Graph) replace

foreach var in physician_hospitalist physician_nonhospitalist physician_any nurse {
    #delimit ;
    twoway 
        (line `var' year if has_med_school == 1 & under_40 == 0 & us_born == 0)
        (line `var' year if has_med_school == 0 & under_40 == 0 & us_born == 0)
        ,
        title("`: variable label `var''")
        ytitle("")
        xlabel(1960(10)1980)
        ylabel(, format("%3.2f"))
        legend(
            order(
                1 "CZ has med school"
                2 "no med school"
            )
        )
        name(`var', replace)
        note("Note: age > 40; non-US-born")
        ;
    #delimit cr
    graph close
}
grc1leg2 physician_hospitalist physician_nonhospitalist physician_any nurse, lrows(1) notetonote
graph export "${College}/output/graphs/female_shares_trend_gt40-non_us_born-by_med_CZ.pdf", name(Graph) replace

**# CZ with/out medical school, over med school cohort
use physician* nurse* n_med_schools has_med_school female cohort using "${College}/data/clean/collapsed_sample-CZ_sex_cohort.dta", clear

collapse (sum) physician* nurse*, by(cohort female has_med_school)
order cohort female has_med_school
foreach var of varlist physician_* nurse* {
    bysort cohort has_med_school (female): replace `var' = (`var'[2]) / (`var'[1]+`var'[2]) 
    replace `var' = 0 if `var' == .
}
bysort cohort has_med_school (female): drop if _n ==  2
drop female

lab var physician_any "female physician share"
lab var physician_hospitalist "female hospitalists share"
lab var physician_nonhospitalist "female non-hospitalists share"
lab var nurse "female nurse share

foreach var in physician_hospitalist physician_nonhospitalist physician_any {
    #delimit ;
    twoway 
        (line `var' cohort if has_med_school == 1 & inrange(cohort,1950,1980))
        (line `var' cohort if has_med_school == 0 & inrange(cohort,1950,1980))
        ,
        title("`: variable label `var''")
        ytitle("")
        /* xlabel() */
        xmtick(1950(5)1980)
        ylabel(, format("%3.2f"))
        legend(
            order(
                1 "CZ has med school"
                2 "no med school"
            )
        )
        name(`var', replace)
        note("Note: restricted to cohorts 1950 - 1980")
        ;
    #delimit cr
    graph close
}
grc1leg2 physician_hospitalist physician_nonhospitalist physician_any, lrows(1) notetonote
graph export "${College}/output/graphs/female_shares_trend-by_med_CZ_cohort.pdf", name(Graph) replace

**# CZ with/out medical school, over med school cohort (piecewise construction; ages 25-34 in survey year)
use physician* nurse* n_med_schools has_med_school female cohort_piecewise using "${College}/data/clean/collapsed_sample-CZ_sex_cohort_piecewise.dta", clear

collapse (sum) physician* nurse*, by(cohort_piecewise female has_med_school)
order cohort_piecewise female has_med_school
foreach var of varlist physician_* nurse* {
    bysort cohort_piecewise has_med_school (female): replace `var' = (`var'[2]) / (`var'[1]+`var'[2]) 
    replace `var' = 0 if `var' == .
}
bysort cohort_piecewise has_med_school (female): drop if _n ==  2
drop female

lab var physician_any "female physician share"
lab var physician_hospitalist "female hospitalists share"
lab var physician_nonhospitalist "female non-hospitalists share"
lab var nurse "female nurse share

foreach var in physician_hospitalist physician_nonhospitalist physician_any {
    #delimit ;
    twoway 
        (line `var' cohort_piecewise if has_med_school == 1)
        (line `var' cohort_piecewise if has_med_school == 0)
        ,
        title("`: variable label `var''")
        ytitle("")
        /* xlabel() */
        xmtick(1950(5)1980)
        ylabel(, format("%3.2f"))
        legend(
            order(
                1 "CZ has med school"
                2 "no med school"
            )
        )
        name(`var', replace)
        note("Note: restricted by construction to cohorts 1950 - 1980")
        ;
    #delimit cr
    graph close
}
grc1leg2 physician_hospitalist physician_nonhospitalist physician_any, lrows(1) notetonote
graph export "${College}/output/graphs/female_shares_trend-by_med_CZ_cohort_piecewise.pdf", name(Graph) replace

**# CZ with/out medical school, over med school cohort, by whether US-born
use physician* nurse* /* pop* */ n_med_schools has_med_school female cohort us_born using "${College}/data/clean/collapsed_sample-CZ_sex_cohort_nationality.dta", clear

collapse (sum) physician* nurse*, by(cohort female has_med_school us_born)
order cohort female has_med_school
foreach var of varlist physician_* nurse* {
    bysort cohort has_med_school us_born (female): replace `var' = (`var'[2]) / (`var'[1]+`var'[2]) 
    replace `var' = 0 if `var' == .
}
bysort cohort has_med_school us_born (female): drop if _n ==  2
drop female

lab var physician_any "female physician share"
lab var physician_hospitalist "female hospitalists share"
lab var physician_nonhospitalist "female non-hospitalists share"
lab var nurse "female nurse share

foreach var in physician_hospitalist physician_nonhospitalist physician_any {
    #delimit ;
    twoway 
        (line `var' cohort if has_med_school == 1 & inrange(cohort,1950,1980) & us_born == 1)
        (line `var' cohort if has_med_school == 0 & inrange(cohort,1950,1980) & us_born == 1)
        ,
        title("`: variable label `var''")
        ytitle("")
        /* xlabel() */
        ylabel(, format("%3.2f"))
        legend(
            order(
                1 "CZ has med school"
                2 "no med school"
            )
        )
        name(`var', replace)
        note("Note: restricted to cohorts 1950 - 1980; US-born")
        ;
    #delimit cr
    graph close
}
grc1leg2 physician_hospitalist physician_nonhospitalist physician_any, lrows(1) notetonote
graph export "${College}/output/graphs/female_shares_trend-us_born-by_med_CZ_cohort.pdf", name(Graph) replace

foreach var in physician_hospitalist physician_nonhospitalist physician_any {
    #delimit ;
    twoway 
        (line `var' cohort if has_med_school == 1 & inrange(cohort,1950,1980) & us_born == 0)
        (line `var' cohort if has_med_school == 0 & inrange(cohort,1950,1980) & us_born == 0)
        ,
        title("`: variable label `var''")
        ytitle("")
        /* xlabel() */
        ylabel(, format("%3.2f"))
        legend(
            order(
                1 "CZ has med school"
                2 "no med school"
            )
        )
        name(`var', replace)
        note("Note: restricted to cohorts 1950 - 1980; non-US-born")
        ;
    #delimit cr
    graph close
}
grc1leg2 physician_hospitalist physician_nonhospitalist physician_any, lrows(1) notetonote
graph export "${College}/output/graphs/female_shares_trend-non-us_born-by_med_CZ_cohort.pdf", name(Graph) replace

**# CZ with/out medical school, over med school cohort (piecewise construction; ages 25-34 in survey year), by whether US-born
use physician* nurse* /* pop* */ n_med_schools has_med_school female cohort_piecewise us_born using "${College}/data/clean/collapsed_sample-CZ_sex_cohort_piecewise_nationality.dta", clear

collapse (sum) physician* nurse*, by(cohort_piecewise female has_med_school us_born)
order cohort_piecewise female has_med_school
foreach var of varlist physician_* nurse* {
    bysort cohort_piecewise has_med_school us_born (female): replace `var' = (`var'[2]) / (`var'[1]+`var'[2]) 
    replace `var' = 0 if `var' == .
}
bysort cohort_piecewise has_med_school us_born (female): drop if _n ==  2
drop female

lab var physician_any "female physician share"
lab var physician_hospitalist "female hospitalists share"
lab var physician_nonhospitalist "female non-hospitalists share"
lab var nurse "female nurse share

foreach var in physician_hospitalist physician_nonhospitalist physician_any {
    #delimit ;
    twoway 
        (line `var' cohort_piecewise if has_med_school == 1 & us_born == 1)
        (line `var' cohort_piecewise if has_med_school == 0 & us_born == 1)
        ,
        title("`: variable label `var''")
        ytitle("")
        /* xlabel() */
        ylabel(, format("%3.2f"))
        legend(
            order(
                1 "CZ has med school"
                2 "no med school"
            )
        )
        name(`var', replace)
        note("Note: restricted by construction to cohorts 1950 - 1980; US-born")
        ;
    #delimit cr
    graph close
}
grc1leg2 physician_hospitalist physician_nonhospitalist physician_any, lrows(1) notetonote
graph export "${College}/output/graphs/female_shares_trend-us_born-by_med_CZ_cohort_piecewise.pdf", name(Graph) replace

foreach var in physician_hospitalist physician_nonhospitalist physician_any {
    #delimit ;
    twoway 
        (line `var' cohort_piecewise if has_med_school == 1 & us_born == 0)
        (line `var' cohort_piecewise if has_med_school == 0 & us_born == 0)
        ,
        title("`: variable label `var''")
        ytitle("")
        /* xlabel() */
        ylabel(, format("%3.2f"))
        legend(
            order(
                1 "CZ has med school"
                2 "no med school"
            )
        )
        name(`var', replace)
        note("Note: restricted by construction to cohorts 1950 - 1980; non-US-born")
        ;
    #delimit cr
    graph close
}
grc1leg2 physician_hospitalist physician_nonhospitalist physician_any, lrows(1) notetonote
graph export "${College}/output/graphs/female_shares_trend-non-us_born-by_med_CZ_cohort_piecewise.pdf", name(Graph) replace

**# CZ with/out medical school, by CZ size
use czone year pop if year == 1960 using "${College}/data/clean/collapsed_sample-year_CZ.dta", clear

_pctile pop if year == 1960, p(50)
gen czone_above_median = (pop >= r(r1))
lab var czone_above_median "CZ 1960 population >= median"

keep czone czone_above_median
tempfile cz_pop_median
save `cz_pop_median'

use physician* nurse n_med_schools has_med_school czone year female using "${College}/data/clean/collapsed_sample-year_CZ_sex.dta", clear

fmerge m:1 czone using `cz_pop_median', assert(3) nogen

collapse (sum) physician* nurse, by(year female has_med_school czone_above_median)
order year female has_med_school czone_above_median
foreach var in physician_any physician_hospitalist physician_nonhospitalist nurse {
    bysort year has_med_school czone_above_median (female): replace `var' = (`var'[2]) / (`var'[1]+`var'[2]) 
    replace `var' = 0 if `var' == .
}
bysort year has_med_school czone_above_median (female): drop if _n ==  2
drop female

lab var physician_any "female physician share"
lab var physician_hospitalist "female hospitalists share"
lab var physician_nonhospitalist "female non-hospitalists share"
lab var nurse "female nurse share"

foreach var in physician_hospitalist physician_nonhospitalist physician_any nurse {
    #delimit ;
    twoway 
        (line `var' year if has_med_school == 1 & czone_above_median == 1)
        (line `var' year if has_med_school == 0 & czone_above_median == 1)
        ,
        title("`: variable label `var''")
        ytitle("")
        xlabel(1960(10)1980)
        ylabel(, format("%3.2f"))
        legend(
            order(
                1 "CZ has med school"
                2 "no med school"
            )
        )
        name(`var', replace)
        ;
    #delimit cr
    graph close
}
grc1leg2 physician_hospitalist physician_nonhospitalist physician_any nurse, lrows(1)
graph export "${College}/output/graphs/female_shares_trend_large_CZ-by_med_CZ.pdf", name(Graph) replace

* small (below median size) CZs all have no med schools
foreach var in physician_hospitalist physician_nonhospitalist physician_any nurse {
    #delimit ;
    twoway 
        (line `var' year if has_med_school == 1 & czone_above_median == 0)
        (line `var' year if has_med_school == 0 & czone_above_median == 0)
        ,
        title("`: variable label `var''")
        ytitle("")
        xlabel(1960(10)1980)
        ylabel(, format("%3.2f"))
        legend(
            order(
                1 "CZ has med school"
                2 "no med school"
            )
        )
        note("Note: no small CZ contains medical schools")
        name(`var', replace)
        ;
    #delimit cr
    graph close
}
grc1leg2 physician_hospitalist physician_nonhospitalist physician_any nurse, lrows(1) notetonote 
graph export "${College}/output/graphs/female_shares_trend_small_CZ-by_med_CZ.pdf", name(Graph) replace

**### by CZ size, among CZs without medical schools 
use czone year pop has_med_school if year == 1960 & has_med_school == 0 using "${College}/data/clean/collapsed_sample-year_CZ.dta", clear

_pctile pop if year == 1960, p(50)
gen czone_above_median = (pop >= r(r1))
lab var czone_above_median "CZ 1960 population >= median"

keep czone czone_above_median
tempfile cz_pop_median
save `cz_pop_median'

use physician* nurse n_med_schools has_med_school czone year female if has_med_school == 0 using "${College}/data/clean/collapsed_sample-year_CZ_sex.dta", clear

fmerge m:1 czone using `cz_pop_median', assert(2 3) nogen

collapse (sum) physician* nurse, by(year female czone_above_median)
order year female czone_above_median
foreach var in physician_any physician_hospitalist physician_nonhospitalist nurse {
    bysort year czone_above_median (female): replace `var' = (`var'[2]) / (`var'[1]+`var'[2]) 
    replace `var' = 0 if `var' == .
}
bysort year czone_above_median (female): drop if _n ==  2
drop female

lab var physician_any "female physician share"
lab var physician_hospitalist "female hospitalists share"
lab var physician_nonhospitalist "female non-hospitalists share"
lab var nurse "female nurse share"
foreach var in physician_hospitalist physician_nonhospitalist physician_any nurse {
    #delimit ;
    twoway 
        (line `var' year if czone_above_median == 1)
        (line `var' year if czone_above_median == 0)
        ,
        title("`: variable label `var''")
        ytitle("")
        xlabel(1960(10)1980)
        ylabel(, format("%3.2f"))
        legend(
            order(
                1 "CZ above median size (of CZs without medical school)"
                2 "below median size (of CZs without medical school)"
            )
        )
        name(`var', replace)
        ;
    #delimit cr
    graph close
}
grc1leg2 physician_hospitalist physician_nonhospitalist physician_any nurse, lrows(1)
graph export "${College}/output/graphs/female_shares_trend-by_CZ_size-no_med_CZs.pdf", name(Graph) replace

**### by CZ size, among CZs with medical schools 
use czone year pop has_med_school if year == 1960 & has_med_school == 1 using "${College}/data/clean/collapsed_sample-year_CZ.dta", clear

_pctile pop if year == 1960, p(50)
gen czone_above_median = (pop >= r(r1))
lab var czone_above_median "CZ 1960 population >= median"

keep czone czone_above_median
tempfile cz_pop_median
save `cz_pop_median'

use physician* nurse n_med_schools has_med_school czone year female if has_med_school == 1 using "${College}/data/clean/collapsed_sample-year_CZ_sex.dta", clear

fmerge m:1 czone using `cz_pop_median', assert(2 3) nogen

collapse (sum) physician* nurse, by(year female czone_above_median)
order year female czone_above_median
foreach var in physician_any physician_hospitalist physician_nonhospitalist nurse {
    bysort year czone_above_median (female): replace `var' = (`var'[2]) / (`var'[1]+`var'[2]) 
    replace `var' = 0 if `var' == .
}
bysort year czone_above_median (female): drop if _n ==  2
drop female

lab var physician_any "female physician share"
lab var physician_hospitalist "female hospitalists share"
lab var physician_nonhospitalist "female non-hospitalists share"
lab var nurse "female nurse share"
foreach var in physician_hospitalist physician_nonhospitalist physician_any nurse {
    #delimit ;
    twoway 
        (line `var' year if czone_above_median == 1)
        (line `var' year if czone_above_median == 0)
        ,
        title("`: variable label `var''")
        ytitle("")
        xlabel(1960(10)1980)
        ylabel(, format("%3.2f"))
        legend(
            order(
                1 "CZ above median size (of CZs with medical school)"
                2 "below median size (of CZs with medical school)"
            )
        )
        name(`var', replace)
        ;
    #delimit cr
    graph close
}
grc1leg2 physician_hospitalist physician_nonhospitalist physician_any nurse, lrows(1)
graph export "${College}/output/graphs/female_shares_trend-by_CZ_size-med_CZs.pdf", name(Graph) replace

**# female physician trends by med school enrollment
use "${College}/data/clean/med_school_enrollment_panel.dta" if !missing(czone), clear

bysort czone year (school_name_helgerman): gen schools = school_name
bysort czone year (school_name_helgerman): replace schools = schools[_n-1] + cond(!mi(schools[_n-1]),"; ","") + schools
bysort czone year (school_name_helgerman): gen schools_helgerman = school_name_helgerman
bysort czone year (school_name_helgerman): replace schools_helgerman = schools_helgerman[_n-1] + cond(!mi(schools_helgerman[_n-1]),"; ","")  + schools_helgerman

// sort czone school_name_helgerman year
// br if inlist(czone, 19400, 19700, 24300)

collapse (sum) students* (last) schools*, by(czone year)

gen students_total = students_men + students_women, after(students_women)

replace year = 1970 if year == 1969

* join enrollment into year-CZ-sex panel, keeping CZs with medical schools 
// note: this procedure keeps CZ-years that didn't yet have a medical school
join, into("${College}/data/clean/collapsed_sample-year_CZ_sex.dta") by(czone year)

bysort czone year: egen pop_total = total(pop)
order pop_total, after(pop)
gen enrollment_to_pop = students_total / pop_total

egen enrollment_median = median(students_total) if year == 1960
egen enrollment_ratio_median = median(enrollment_to_pop) if year == 1960

bysort czone (enrollment_median): replace enrollment_median = enrollment_median[1]
bysort czone (enrollment_ratio_median): replace enrollment_ratio_median = enrollment_ratio_median[1]

gen enrollment_above_median = (students_total >= enrollment_median) if _merge == 3
gen enrollment_ratio_above_median = (enrollment_to_pop >= enrollment_ratio_median) if _merge == 3
replace enrollment_above_median = -1 if _merge == 1
replace enrollment_ratio_above_median = -1 if _merge == 1
lab var enrollment_above_median "CZ medical school enrollment above 1960 median"
lab var enrollment_ratio_above_median "CZ medical school enrollment to population ratio above 1960 median"

**## by enrollment count, above / below median
preserve
collapse (sum) physician* nurse, by(year female enrollment_above_median)
order year female enrollment_above_median
foreach var in physician_any physician_hospitalist physician_nonhospitalist nurse {
    bysort year enrollment_above_median (female): replace `var' = (`var'[2]) / (`var'[1]+`var'[2]) 
    replace `var' = 0 if `var' == .
}
bysort year enrollment_above_median (female): drop if _n ==  2
drop female

lab var physician_any "female physician share"
lab var physician_hospitalist "female hospitalists share"
lab var physician_nonhospitalist "female non-hospitalists share"
lab var nurse "female nurse share"
foreach var in physician_hospitalist physician_nonhospitalist physician_any nurse {
    #delimit ;
    twoway 
        (line `var' year if enrollment_above_median == 1)
        (line `var' year if enrollment_above_median == 0)
        (line `var' year if enrollment_above_median == -1)
        ,
        title("`: variable label `var''")
        ytitle("")
        xlabel(1960(10)1980)
        ylabel(, format("%3.2f"))
        legend(
            order(
                1 "CZ with above median medical school enrollment"
                2 "below median size medical school enrollment"
                3 "CZs without medical school"
            )
        )
        name(`var', replace)
        ;
    #delimit cr
    graph close
}
grc1leg2 physician_hospitalist physician_nonhospitalist physician_any nurse, lrows(1)
graph export "${College}/output/graphs/female_shares_trend-by_enrollment.pdf", name(Graph) replace
restore

**## by enrollment to population ratio, above / below median
preserve
collapse (sum) physician* nurse, by(year female enrollment_ratio_above_median)
order year female enrollment_ratio_above_median
foreach var in physician_any physician_hospitalist physician_nonhospitalist nurse {
    bysort year enrollment_ratio_above_median (female): replace `var' = (`var'[2]) / (`var'[1]+`var'[2]) 
    replace `var' = 0 if `var' == .
}
bysort year enrollment_ratio_above_median (female): drop if _n ==  2
drop female

lab var physician_any "female physician share"
lab var physician_hospitalist "female hospitalists share"
lab var physician_nonhospitalist "female non-hospitalists share"
lab var nurse "female nurse share"
foreach var in physician_hospitalist physician_nonhospitalist physician_any nurse {
    #delimit ;
    twoway 
        (line `var' year if enrollment_ratio_above_median == 1)
        (line `var' year if enrollment_ratio_above_median == 0)
        (line `var' year if enrollment_ratio_above_median == -1)
        ,
        title("`: variable label `var''")
        ytitle("")
        xlabel(1960(10)1980)
        ylabel(, format("%3.2f"))
        legend(
            order(
                1 "CZ above median medical enrollment-to-population ratio"
                2 "below median medical enrollment-to-population ratio"
                3 "CZs without medical school"
            )
        )
        name(`var', replace)
        ;
    #delimit cr
    graph close
}
grc1leg2 physician_hospitalist physician_nonhospitalist physician_any nurse, lrows(1)
graph export "${College}/output/graphs/female_shares_trend-by_enrollment_ratio.pdf", name(Graph) replace
restore

**# CZ with/out medical school, by whether US-born
use physician* nurse* /* pop* */ n_med_schools has_med_school year female us_born using "${College}/data/clean/collapsed_sample-year_CZ_sex_nationality.dta", clear

collapse (sum) physician* nurse*, by(year female has_med_school us_born)
foreach var of varlist physician* nurse* {
    bysort year has_med_school us_born (female): replace `var' = (`var'[2]) / (`var'[1]+`var'[2])
    replace `var' = 0 if `var' == .
}
bysort year has_med_school us_born (female): drop if _n ==  2
drop female

lab var physician_any "female physician share"
lab var physician_hospitalist "female hospitalists share"
lab var physician_nonhospitalist "female non-hospitalists share"
lab var nurse "female nurse share"

foreach var in physician_hospitalist physician_nonhospitalist physician_any nurse {
    #delimit ;
    twoway 
        (line `var' year if has_med_school == 1 & us_born == 1)
        (line `var' year if has_med_school == 0 & us_born == 1)
        ,
        title("`: variable label `var''")
        ytitle("")
        xlabel(1960(10)1980)
        ylabel(, format("%3.2f"))
        legend(
            order(
                1 "CZ has med school"
                2 "no med school"
            )
        )
        name(`var', replace)
        note("Note: US-born")
        ;
    #delimit cr
    graph close
}

grc1leg2 physician_hospitalist physician_nonhospitalist physician_any nurse, lrows(1) notetonote
graph export "${College}/output/graphs/female_shares_trend-us_born-by_med_CZ.pdf", name(Graph) replace

foreach var in physician_hospitalist physician_nonhospitalist physician_any nurse {
    #delimit ;
    twoway 
        (line `var' year if has_med_school == 1 & us_born == 0)
        (line `var' year if has_med_school == 0 & us_born == 0)
        ,
        title("`: variable label `var''")
        ytitle("")
        xlabel(1960(10)1980)
        ylabel(, format("%3.2f"))
        legend(
            order(
                1 "CZ has med school"
                2 "no med school"
            )
        )
        name(`var', replace)
        note("Note: non-US-born")
        ;
    #delimit cr
    graph close
}

grc1leg2 physician_hospitalist physician_nonhospitalist physician_any nurse, lrows(1) notetonote
graph export "${College}/output/graphs/female_shares_trend-non_us_born-by_med_CZ.pdf", name(Graph) replace

**# CZ with below/above median share of young physicians
use czone physician_any physician_any_young year using "${College}/data/clean/collapsed_sample-year_CZ.dta", clear

gen young_physician_share = (physician_any_young / physician_any)
replace young_physician_share = 0 if (physician_any == 0)

bysort year: egen median_young_phys_share = pctile(young_physician_share)
gen czone_above_median = (young_physician_share >= median_young_phys_share)
lab var czone_above_median "CZ young physician share >= median"

keep czone year czone_above_median
tempfile cz_phys_median
save `cz_phys_median'

use czone physician* nurse* /* pop* */ n_med_schools year female using "${College}/data/clean/collapsed_sample-year_CZ_sex.dta", clear

fmerge m:1 czone year using `cz_phys_median', assert(3) nogen nolabel

gen young_physician_share = (physician_any_young / physician_any)
replace young_physician_share = 0 if (physician_any == 0)

collapse (sum) physician* nurse*, by(year female czone_above_median)
foreach var of varlist physician* nurse* {
    bysort year czone_above_median (female): replace `var' = (`var'[2]) / (`var'[1]+`var'[2])
    replace `var' = 0 if `var' == .
}
bysort year czone_above_median (female): drop if _n ==  2
drop female

lab var physician_any "female physician share"
lab var physician_hospitalist "female hospitalists share"
lab var physician_nonhospitalist "female non-hospitalists share"
lab var nurse "female nurse share"

foreach var in physician_hospitalist physician_nonhospitalist physician_any nurse {
    #delimit ;
    twoway 
        (line `var' year if czone_above_median == 1)
        (line `var' year if czone_above_median == 0)
        ,
        title("`: variable label `var''")
        ytitle("")
        xlabel(1960(10)1980)
        ylabel(, format("%3.2f"))
        legend(
            order(
                1 "CZ young physician share >= median"
                2 "CZ young physician share < median"
            )
        )
        name(`var', replace)
        ;
    #delimit cr
    graph close
}

grc1leg2 physician_hospitalist physician_nonhospitalist physician_any nurse, lrows(1)
graph export "${College}/output/graphs/female_shares_trend-by_CZ_young_physician.pdf", name(Graph) replace

**## CZ with below/above median share of young physicians, 1960 basis
use czone physician_any physician_any_young year if year == 1960 using "${College}/data/clean/collapsed_sample-year_CZ.dta", clear

gen young_physician_share = (physician_any_young / physician_any)
replace young_physician_share = 0 if (physician_any == 0)

bysort year: egen median_young_phys_share = pctile(young_physician_share)
gen czone_above_median = (young_physician_share >= median_young_phys_share)
lab var czone_above_median "CZ young physician share >= median"

keep czone czone_above_median
tempfile cz_phys_median
save `cz_phys_median'

use czone physician* nurse* /* pop* */ n_med_schools year female using "${College}/data/clean/collapsed_sample-year_CZ_sex.dta", clear

fmerge m:1 czone using `cz_phys_median', assert(3) nogen nolabel

gen young_physician_share = (physician_any_young / physician_any)
replace young_physician_share = 0 if (physician_any == 0)

collapse (sum) physician* nurse*, by(year female czone_above_median)
foreach var of varlist physician* nurse* {
    bysort year czone_above_median (female): replace `var' = (`var'[2]) / (`var'[1]+`var'[2])
    replace `var' = 0 if `var' == .
}
bysort year czone_above_median (female): drop if _n ==  2
drop female

lab var physician_any "female physician share"
lab var physician_hospitalist "female hospitalists share"
lab var physician_nonhospitalist "female non-hospitalists share"
lab var nurse "female nurse share"

foreach var in physician_hospitalist physician_nonhospitalist physician_any nurse {
    #delimit ;
    twoway 
        (line `var' year if czone_above_median == 1)
        (line `var' year if czone_above_median == 0)
        ,
        title("`: variable label `var''")
        ytitle("")
        xlabel(1960(10)1980)
        ylabel(, format("%3.2f"))
        legend(
            order(
                1 "CZ young physician share >= 1960 median"
                2 "CZ young physician share < 1960 median"
            )
        )
        name(`var', replace)
        ;
    #delimit cr
    graph close
}

grc1leg2 physician_hospitalist physician_nonhospitalist physician_any nurse, lrows(1)
graph export "${College}/output/graphs/female_shares_trend-by_CZ_young_physician-1960_basis.pdf", name(Graph) replace

**# distribution of young physicians
use czone year pop if year == 1960 using "${College}/data/clean/collapsed_sample-year_CZ.dta", clear

_pctile pop if year == 1960, p(5)
gen czone_above_p5 = (pop >= r(r1))
lab var czone_above_p5 "CZ 1960 population >= 5th percentile"

keep czone czone_above_p5
tempfile cz_pop_p5
save `cz_pop_p5'

use physician_any physician_any_young year female czone has_med_school pop using "${College}/data/clean/collapsed_sample-year_CZ_sex.dta", clear

fmerge m:1 czone using `cz_pop_p5', assert(3) nogen

gen young_physician_share = (physician_any_young / physician_any)
replace young_physician_share = 0 if (physician_any == 0)
// note: some CZ-sex-year's have no physicians

kdensity young_physician_share if female == 0, nograph
local bwidth_m = r(bwidth)
kdensity young_physician_share if female == 1, nograph
local bwidth_f = r(bwidth)

#delimit ;
twoway (kdensity young_physician_share if female == 0, bwidth(`bwidth_m'))
    (kdensity young_physician_share if female == 1, bwidth(`bwidth_f')), 
    by(
        year, 
        note("Note: Epanechnikov kernel. {it:x}-values are each CZ's share of physicians with age {&isin} [25,34]. CZs with no physicians are assigned 0.") 
        ixaxes iyaxes
        legend(at(4) pos(0))
    )
    legend(
        order(
                1 "Male"
                2 "Female"
        )
    )
    xlabel(0(0.2)1 0 "0" 1 "1", format(%2.1f))
    ytitle("kernel density") 
    xtitle("young physician share")
    ;
#delimit cr
graph export "${College}/output/graphs/young_physicians_kdensity-by_sex.pdf", name(Graph) replace

preserve
drop czone_above_p5 pop
reshape wide young_physician_share physician_any physician_any_young, i(czone female) j(year)
pwcorr young_physician_share1980 young_physician_share1960 if female == 0, sig  
local rho_m : di %04.3f r(rho)
local p_m : di %04.3f r(sig)["young_physician_share1980","young_physician_share1960"]
pwcorr young_physician_share1980 young_physician_share1960 if female == 1, sig 
local rho_f : di %04.3f r(rho)
local p_f : di %04.3f r(sig)["young_physician_share1980","young_physician_share1960"]

* add dummy data points to plot 45º line on binscatter
_pctile young_physician_share1960, percentiles(95)
summ young_physician_share1960 if young_physician_share1960 > r(r1), meanonly
local max = ceil(r(mean)*10)/10 /* round up to the nearest 0.1 */

tempname tmp_frm
frame create `tmp_frm'
frame `tmp_frm' {
    clear
    input female young_physician_share1980 young_physician_share1960, automatic
        -1 0 0
        -1 0 0
    end
    replace young_physician_share1980 = `max' in 2
    replace young_physician_share1960 = `max' in 2
    list
    tempfile tmp_data
    save `tmp_data'
}
append using `tmp_data'

#delimit ;
binscatter young_physician_share1980 young_physician_share1960
    ,
    mcolor(none stc1%50 stc2%50) msymbol(none o o) lcolor(black*0.5 stc1 stc2)
    by(female)
    xlabel(0(0.2)0.9 0 "0", format(%2.1f))
    ylabel(0(0.2)0.9 0 "0", format(%2.1f))
    xtitle("1960 young physician share")
    ytitle("1980 young physician share")
    note("Note: binned values of a CZ's share of physicians with age {&isin} [25,34]." "CZs with no physicians are assigned 0." "{it:r} = `rho_m' ({it:p} = `p_m') for male; {it:r} = `rho_f' ({it:p} = `p_f') for female.", span)
    legend(
        order(
            2 "Male"
            3 "Female"
            4 "{it:y} = {it:x}"
        )
    )
    aspect(1)
    xsize(5in) ysize(5in)
    ;
#delimit cr
restore
graph export "${College}/output/graphs/young_physicians_1960_1980-by_sex.pdf", name(Graph) replace

* same as above, young_physicians_1960_1980-by_sex.pdf, but try dropping smallest 5% of CZs
preserve
drop pop
keep if czone_above_p5 == 1
reshape wide young_physician_share physician_any physician_any_young, i(czone female) j(year)
pwcorr young_physician_share1980 young_physician_share1960 if female == 0, sig  
local rho_m : di %04.3f r(rho)
local p_m : di %04.3f r(sig)["young_physician_share1980","young_physician_share1960"]
pwcorr young_physician_share1980 young_physician_share1960 if female == 1, sig 
local rho_f : di %04.3f r(rho)
local p_f : di %04.3f r(sig)["young_physician_share1980","young_physician_share1960"]

* add dummy data points to plot 45º line on binscatter
_pctile young_physician_share1960, percentiles(95)
summ young_physician_share1960 if young_physician_share1960 > r(r1), meanonly
local max = ceil(r(mean))*10/10 /* round up to the nearest 0.1 */

tempname tmp_frm
frame create `tmp_frm'
frame `tmp_frm' {
    clear
    input female young_physician_share1980 young_physician_share1960, automatic
        -1 0 0
        -1 0 0
    end
    replace young_physician_share1980 = `max' in 2
    replace young_physician_share1960 = `max' in 2
    list
    tempfile tmp_data
    save `tmp_data'
}
append using `tmp_data'

#delimit ;
binscatter young_physician_share1980 young_physician_share1960
    ,
    mcolor(none stc1%50 stc2%50) msymbol(none o o) lcolor(black*0.5 stc1 stc2)
    by(female)
    xlabel(0(0.2)0.9 0 "0", format(%2.1f))
    ylabel(0(0.2)0.9 0 "0", format(%2.1f))
    xtitle("1960 young physician share")
    ytitle("1980 young physician share")
    note("Note: binned values of a CZ's share of physicians with age {&isin} [25,34]." "CZs with no physicians are assigned 0." "{it:r} = `rho_m' ({it:p} = `p_m') for male; {it:r} = `rho_f' ({it:p} = `p_f') for female." "CZs whose 1960 population is less than the 5th percentile are dropped", span)
    legend(
        order(
            2 "Male"
            3 "Female"
            4 "{it:y} = {it:x}"
        )
    )
    aspect(1)
    xsize(5in) ysize(5in)
    ;
#delimit cr
graph export "${College}/output/graphs/young_physicians_1960_1980-by_sex-drop_5th_pctile.pdf", name(Graph) replace
restore

**## try LMA-level
preserve 
gen lma = substr(strofreal(czone,"%05.0f"),1,3), after(czone)
collapse (sum) physician_any*, by(lma year female)

gen young_physician_share = (physician_any_young / physician_any)
replace young_physician_share = 0 if (physician_any == 0)

reshape wide young_physician_share physician_any physician_any_young, i(lma female) j(year)
pwcorr young_physician_share1980 young_physician_share1960 if female == 0, sig  
local rho_m : di %04.3f r(rho)
local p_m : di %04.3f r(sig)["young_physician_share1980","young_physician_share1960"]
pwcorr young_physician_share1980 young_physician_share1960 if female == 1, sig 
local rho_f : di %04.3f r(rho)
local p_f : di %04.3f r(sig)["young_physician_share1980","young_physician_share1960"]

* add dummy data points to plot 45º line on binscatter
_pctile young_physician_share1960, percentiles(95)
summ young_physician_share1960 if young_physician_share1960 > r(r1), meanonly
local max = ceil(r(mean)*10)/10 /* round up to the nearest 0.1 */

tempname tmp_frm
frame create `tmp_frm'
frame `tmp_frm' {
    clear
    input female young_physician_share1980 young_physician_share1960, automatic
        -1 0 0
        -1 0 0
    end
    replace young_physician_share1980 = `max' in 2
    replace young_physician_share1960 = `max' in 2
    list
    tempfile tmp_data
    save `tmp_data'
}
append using `tmp_data'

#delimit ;
binscatter young_physician_share1980 young_physician_share1960
    ,
    mcolor(none stc1%50 stc2%50) msymbol(none o o) lcolor(black*0.5 stc1 stc2)
    by(female)
    xlabel(0(0.2)0.9 0 "0", format(%2.1f))
    ylabel(0(0.2)0.9 0 "0", format(%2.1f))
    xtitle("1960 young physician share")
    ytitle("1980 young physician share")
    note("Note: binned values of a LMA's share of physicians with age {&isin} [25,34]." "LMAs with no physicians are assigned 0." "{it:r} = `rho_m' ({it:p} = `p_m') for male; {it:r} = `rho_f' ({it:p} = `p_f') for female.", span)
    legend(
        order(
            2 "Male"
            3 "Female"
            4 "{it:y} = {it:x}"
        )
    )
    aspect(1)
    xsize(5in) ysize(5in)
    ;
#delimit cr
// graph export "${College}/output/graphs/young_physicians_1960_1980-by_sex-LMA_level.pdf", name(Graph) replace
restore

* try weight by population
preserve
drop czone_above_p5
reshape wide young_physician_share physician_any physician_any_young pop, i(czone female) j(year)
pwcorr young_physician_share1980 young_physician_share1960 if female == 0 [aw=pop1960], sig  
local rho_m : di %04.3f r(rho)
local p_m : di %04.3f r(sig)["young_physician_share1980","young_physician_share1960"]
pwcorr young_physician_share1980 young_physician_share1960 if female == 1 [aw=pop1960], sig 
local rho_f : di %04.3f r(rho)
local p_f : di %04.3f r(sig)["young_physician_share1980","young_physician_share1960"]

* add dummy data points to plot 45º line on binscatter
_pctile young_physician_share1960 [aw=pop1960], percentiles(95)
summ young_physician_share1960 if young_physician_share1960 > r(r1) [aw=pop1960], meanonly
local max = ceil(r(mean)*10)/10 /* round up to the nearest 0.1 */

tempname tmp_frm
frame create `tmp_frm'
frame `tmp_frm' {
    clear
    input female young_physician_share1980 young_physician_share1960 pop1960, automatic
        -1 0 0 1
        -1 0 0 1
    end
    replace young_physician_share1980 = `max' in 2
    replace young_physician_share1960 = `max' in 2
    list
    tempfile tmp_data
    save `tmp_data'
}
append using `tmp_data'

#delimit ;
binscatter young_physician_share1980 young_physician_share1960 [aw=pop1960]
    ,
    mcolor(none stc1%50 stc2%50) msymbol(none o o) lcolor(black*0.5 stc1 stc2)
    by(female)
    xlabel(0(0.2)0.9 0 "0", format(%2.1f))
    ylabel(0(0.2)0.9 0 "0", format(%2.1f))
    xtitle("1960 young physician share")
    ytitle("1980 young physician share")
    note("Note: binned values of a CZ's share of physicians with age {&isin} [25,34]." "CZs with no physicians are assigned 0. Weighted by 1960 CZ population." "{it:r} = `rho_m' ({it:p} = `p_m') for male; {it:r} = `rho_f' ({it:p} = `p_f') for female.", span)
    legend(
        order(
            2 "Male"
            3 "Female"
            4 "{it:y} = {it:x}"
        )
    )
    aspect(1)
    xsize(5in) ysize(5in)
    ;
#delimit cr
restore
graph export "${College}/output/graphs/pop_wt/young_physicians_1960_1980-by_sex.pdf", name(Graph) replace

* binned scatter young physician share, male v female, by year
preserve
drop czone_above_p5 pop
reshape wide young_physician_share physician_any physician_any_young, i(czone year) j(female)
rename (*0 *1) (*_m *_f)
forval i = 60(10)80 {
    pwcorr young_physician_share_m young_physician_share_f if year == 19`i', sig  
    local rho_`i' : di %04.3f r(rho)
    local p_`i' : di %04.3f r(sig)["young_physician_share_m","young_physician_share_f"]
}

* add dummy data points to plot 45º line on binscatter
_pctile young_physician_share_m, percentiles(95)
summ young_physician_share_m if young_physician_share_m > r(r1), meanonly
local max = ceil(r(mean)*10)/10 /* round up to the nearest 0.1 */

tempname tmp_frm
frame create `tmp_frm'
frame `tmp_frm' {
    clear
    input year young_physician_share_f young_physician_share_m, automatic
        0 0 0
        0 0 0
    end
    replace young_physician_share_f = `max' in 2
    replace young_physician_share_m = `max' in 2
    list
    tempfile tmp_data
    save `tmp_data'
}
append using `tmp_data'

#delimit ;
binscatter young_physician_share_f young_physician_share_m
    ,
    mcolor(none stc1%50 stc2%50 lavender%50) msymbol(none o o o) lcolor(black*0.5 stc1 stc2 lavender)
    by(year)
    xlabel(0(0.2)0.6 0 "0", format(%2.1f))
    ylabel(0(0.2)0.6 0 "0", format(%2.1f))
    xtitle("male young physician share")
    ytitle("female young physician share")
    note("Note: binned values of a CZ's share of physicians with age {&isin} [25,34]. CZs with no physicians are assigned 0." "{it:r} = `rho_60' ({it:p} = `p_60') for 1960; {it:r} = `rho_70' ({it:p} = `p_70') for 1970; {it:r} = `rho_80' ({it:p} = `p_80') for 1980;", span)
    legend(
        order(
            2 "1960"
            3 "1970"
            4 "1980"
            5 "{it:y} = {it:x}"
        )
    )
    aspect(1)
    ;
#delimit cr
restore
graph export "${College}/output/graphs/young_physicians_sex-by_year.pdf", name(Graph) replace


* binned scatter young physician share, male v female, by year, population weight
preserve
drop czone_above_p5
reshape wide young_physician_share physician_any physician_any_young pop, i(czone year) j(female)
rename (*0 *1) (*_m *_f)
gen pop = pop_m + pop_f

forval i = 60(10)80 {
    pwcorr young_physician_share_m young_physician_share_f if year == 19`i' [aw=pop], sig  
    local rho_`i' : di %04.3f r(rho)
    local p_`i' : di %04.3f r(sig)["young_physician_share_m","young_physician_share_f"]
}

* add dummy data points to plot 45º line on binscatter
_pctile young_physician_share_m  [aw=pop], percentiles(95)
summ young_physician_share_m if young_physician_share_m > r(r1) [aw=pop], meanonly
local max = ceil(r(mean)*10)/10 /* round up to the nearest 0.1 */

tempname tmp_frm
frame create `tmp_frm'
frame `tmp_frm' {
    clear
    input year young_physician_share_f young_physician_share_m pop, automatic
        0 0 0 1
        0 0 0 1
    end
    replace young_physician_share_f = `max' in 2
    replace young_physician_share_m = `max' in 2
    list
    tempfile tmp_data
    save `tmp_data'
}
append using `tmp_data'

#delimit ;
binscatter young_physician_share_f young_physician_share_m [aw=pop]
    ,
    mcolor(none stc1%50 stc2%50 lavender%50) msymbol(none o o o) lcolor(black*0.5 stc1 stc2 lavender)
    by(year)
    xlabel(0(0.2)0.6 0 "0", format(%2.1f))
    ylabel(0(0.2)0.6 0 "0", format(%2.1f))
    xtitle("male young physician share")
    ytitle("female young physician share")
    note("Note: binned values of a CZ's share of physicians with age {&isin} [25,34]. CZs with no physicians are assigned 0. Weighted by total CZ population." "{it:r} = `rho_60' ({it:p} = `p_60') for 1960; {it:r} = `rho_70' ({it:p} = `p_70') for 1970; {it:r} = `rho_80' ({it:p} = `p_80') for 1980;", span)
    legend(
        order(
            2 "1960"
            3 "1970"
            4 "1980"
            5 "{it:y} = {it:x}"
        )
    )
    aspect(1)
    ;
#delimit cr
restore
graph export "${College}/output/graphs/pop_wt/young_physicians_sex-by_year.pdf", name(Graph) replace

collapse (sum) physician_any physician_any_young pop, by(year czone has_med_school czone_above_p5)
gen young_physician_share = (physician_any_young / physician_any)
replace young_physician_share = 0 if (physician_any == 0)

// forval yr = 1960(10)1980 {
//     quiet summ young_physician_share if year == `yr', d
//     local median_`yr' = r(p50)
// }

kdensity young_physician_share, nograph
local bwidth = r(bwidth)

#delimit ;
twoway (kdensity young_physician_share, bwidth(`bwidth')), 
    by(
        year, 
        note("Note: Epanechnikov kernel. {it:x}-values are each CZ's share of physicians with age {&isin} [25,34]. CZs with no physicians are assigned 0.") 
        ixaxes iyaxes
    )
    xlabel(0(0.2)1 0 "0" 1 "1", format(%2.1f))
    ytitle("kernel density") 
    xtitle("young physician share")
    ;
#delimit cr
graph export "${College}/output/graphs/young_physicians_kdensity.pdf", name(Graph) replace

* same as above, young_physicians_kdensity.pdf, but try dropping smallest 5% of CZs
preserve
keep if czone_above_p5
kdensity young_physician_share, nograph
local bwidth = r(bwidth)

#delimit ;
twoway (kdensity young_physician_share, bwidth(`bwidth')), 
    by(
        year, 
        note("Note: Epanechnikov kernel. {it:x}-values are each CZ's share of physicians with age {&isin} [25,34]. CZs with no physicians are assigned 0.") 
        ixaxes iyaxes
    )
    xlabel(0(0.2)1 0 "0" 1 "1", format(%2.1f))
    ytitle("kernel density") 
    xtitle("young physician share")
    ;
#delimit cr
restore

kdensity young_physician_share if has_med_school == 0, nograph
local bwidth_nomed = r(bwidth)
kdensity young_physician_share if has_med_school == 1, nograph
local bwidth_med = r(bwidth)

#delimit ;
twoway (kdensity young_physician_share if has_med_school == 1, bwidth(`bwidth_med'))
    (kdensity young_physician_share if has_med_school == 0, bwidth(`bwidth_nomed')), 
    by(
        year, 
        note("Note: Epanechnikov kernel. {it:x}-values are each CZ's share of physicians with age {&isin} [25,34]. CZs with no physicians are assigned 0.") 
        ixaxes iyaxes
        legend(at(4) pos(0))
    )
    legend(
        order(
                1 "CZ has med school"
                2 "no med school"
        )
    )
    xlabel(0(0.2)1 0 "0" 1 "1", format(%2.1f))
    ytitle("kernel density") 
    xtitle("young physician share")
    ;
#delimit cr
graph export "${College}/output/graphs/young_physicians_kdensity-by_med_CZ.pdf", name(Graph) replace


preserve
drop pop
reshape wide young_physician_share physician_any physician_any_young, i(czone) j(year)
pwcorr young_physician_share1980 young_physician_share1960, sig  
local rho : di %04.3f r(rho)
local p : di %04.3f r(sig)["young_physician_share1980","young_physician_share1960"]

* add dummy data points to plot 45º line on binscatter
_pctile young_physician_share1960, percentiles(95)
summ young_physician_share1960 if young_physician_share1960 > r(r1), meanonly
local max = ceil(r(mean)*10)/10 /* round up to the nearest 0.1 */

tempname tmp_frm
frame create `tmp_frm'
frame `tmp_frm' {
    clear
    input flag young_physician_share1980 young_physician_share1960, automatic
        -1 0 0
        -1 0 0
    end
    replace young_physician_share1980 = `max' in 2
    replace young_physician_share1960 = `max' in 2
    list
    tempfile tmp_data
    save `tmp_data'
}
gen flag = 0
append using `tmp_data'

#delimit ;
binscatter young_physician_share1980 young_physician_share1960
    , 
    by(flag)
    mcolor(none black%50) msymbol(none o) lcolor(red black)
    xlabel(0(0.2)0.6 0 "0", format(%2.1f))
    ylabel(0(0.2)0.6 0 "0", format(%2.1f))
    xtitle("1960 young physician share")
    ytitle("1980 young physician share")
    legend(order(3 "{it:y} = {it:x}"))
    aspect(1) xsize(5in) ysize(5in)
    note("Note: binned values of a CZ's share of physicians with age {&isin} [25,34]." "CZs with no physicians are assigned 0. {it:r} = `rho' ({it:p} = `p')", span)
    ;
#delimit cr
graph export "${College}/output/graphs/young_physicians_1960_1980.pdf", name(Graph) replace
restore

preserve
drop pop
reshape wide young_physician_share physician_any physician_any_young, i(czone has_med_school) j(year)
lab def cz_med 0 "no med school" 1 "CZ has med school", replace
lab val has_med_school cz_med
pwcorr young_physician_share1980 young_physician_share1960 if has_med_school == 0, sig  
local rho_nomed : di %04.3f r(rho)
local p_nomed : di %04.3f r(sig)["young_physician_share1980","young_physician_share1960"]
pwcorr young_physician_share1980 young_physician_share1960 if has_med_school == 1, sig 
local rho_med : di %04.3f r(rho)
local p_med : di %04.3f r(sig)["young_physician_share1980","young_physician_share1960"]

* add dummy data points to plot 45º line on binscatter
_pctile young_physician_share1960, percentiles(95)
summ young_physician_share1960 if young_physician_share1960 > r(r1), meanonly
local max = ceil(r(mean)*10)/10 /* round up to the nearest 0.1 */

tempname tmp_frm
frame create `tmp_frm'
frame `tmp_frm' {
    clear
    input has_med_school young_physician_share1980 young_physician_share1960, automatic
        -1 0 0
        -1 0 0
    end
    replace young_physician_share1980 = `max' in 2
    replace young_physician_share1960 = `max' in 2
    list
    tempfile tmp_data
    save `tmp_data'
}
append using `tmp_data'

#delimit ;
binscatter young_physician_share1980 young_physician_share1960
    , mcolor(none stc2%50 stc1%50) msymbol(none o o) lcolor(black*0.5 stc2 stc1)
    by(has_med_school)
    xlabel(0(0.2)0.6 0 "0", format(%2.1f) gmin gmax)
    ylabel(0(0.2)0.6 0 "0", format(%2.1f) gmin gmax)
    xtitle("1960 young physician share")
    ytitle("1980 young physician share")
    note("Note: values represent a CZ's share of physicians with age {&isin} [25,34]. CZs with no physicians are assigned 0." "{it:r} = `rho_nomed' ({it:p} = `p_nomed') for CZs without medical schools; {it:r} = `rho_med' ({it:p} = `p_med') for CZs with medical school.", span)
    legend(
        order(
            3 "`: label (has_med_school) 1'"
            2 "`: label (has_med_school) 0'"
            4 "{it:y} = {it:x}"
        )
        region(lcolor(black) lwidth(thin))
    )
    aspect(1)
    ;
#delimit cr
graph export "${College}/output/graphs/young_physicians_1960_1980-by_med_CZ.pdf", name(Graph) replace
restore

preserve
reshape wide young_physician_share physician_any physician_any_young pop, i(czone) j(year)
pwcorr young_physician_share1980 young_physician_share1960 [aw=pop1960], sig  
local rho : di %04.3f r(rho)
local p : di %04.3f r(sig)["young_physician_share1980","young_physician_share1960"]

* add dummy data points to plot 45º line on binscatter
_pctile young_physician_share1960 [aw=pop1960], percentiles(95)
summ young_physician_share1960 if young_physician_share1960 > r(r1) [aw=pop1960], meanonly
local max = ceil(r(mean)*10)/10 /* round up to the nearest 0.1 */

tempname tmp_frm
frame create `tmp_frm'
frame `tmp_frm' {
    clear
    input flag young_physician_share1980 young_physician_share1960 pop1960, automatic
        -1 0 0 1
        -1 0 0 1
    end
    replace young_physician_share1980 = `max' in 2
    replace young_physician_share1960 = `max' in 2
    list
    tempfile tmp_data
    save `tmp_data'
}
gen flag = 0
append using `tmp_data'

#delimit ;
binscatter young_physician_share1980 young_physician_share1960 [aw=pop1960]
    , 
    by(flag)
    mcolor(none black%50) msymbol(none o) lcolor(red black)
    xlabel(0(0.2)0.6 0 "0", format(%2.1f))
    ylabel(0(0.2)0.6 0 "0", format(%2.1f))
    xtitle("1960 young physician share")
    ytitle("1980 young physician share")
    legend(order(3 "{it:y} = {it:x}"))
    aspect(1) xsize(5in) ysize(5in)
    note("Note: binned values of a CZ's share of physicians with age {&isin} [25,34]." "Weighted by 1960 CZ population." "CZs with no physicians are assigned 0. {it:r} = `rho' ({it:p} = `p')", span)
    ;
#delimit cr
restore
graph export "${College}/output/graphs/pop_wt/young_physicians_1960_1980.pdf", name(Graph) replace

preserve
reshape wide young_physician_share physician_any physician_any_young pop, i(czone has_med_school) j(year)
lab def cz_med 0 "no med school" 1 "CZ has med school", replace
lab val has_med_school cz_med

pwcorr young_physician_share1980 young_physician_share1960 if has_med_school == 0 [aw=pop1960], sig  
local rho_nomed : di %04.3f r(rho)
local p_nomed : di %04.3f r(sig)["young_physician_share1980","young_physician_share1960"]
pwcorr young_physician_share1980 young_physician_share1960 if has_med_school == 1 [aw=pop1960], sig 
local rho_med : di %04.3f r(rho)
local p_med : di %04.3f r(sig)["young_physician_share1980","young_physician_share1960"]

* add dummy data points to plot 45º line on binscatter
_pctile young_physician_share1960 [aw=pop1960], percentiles(95)
summ young_physician_share1960 if young_physician_share1960 > r(r1) [aw=pop1960], meanonly
local max = ceil(r(mean)*10)/10 /* round up to the nearest 0.1 */

tempname tmp_frm
frame create `tmp_frm'
frame `tmp_frm' {
    clear
    input has_med_school young_physician_share1980 young_physician_share1960 pop1960, automatic
        -1 0 0 1
        -1 0 0 1
    end
    replace young_physician_share1980 = `max' in 2
    replace young_physician_share1960 = `max' in 2
    list
    tempfile tmp_data
    save `tmp_data'
}
append using `tmp_data'

#delimit ;
binscatter young_physician_share1980 young_physician_share1960 [aw=pop1960]
    , mcolor(none stc2%50 stc1%50) msymbol(none o o) lcolor(black*0.5 stc2 stc1)
    by(has_med_school)
    xlabel(0(0.2)0.6 0 "0", format(%2.1f) gmin gmax)
    ylabel(0(0.2)0.6 0 "0", format(%2.1f) gmin gmax)
    xtitle("1960 young physician share")
    ytitle("1980 young physician share")
    note("Note: values represent a CZ's share of physicians with age {&isin} [25,34]. CZs with no physicians are assigned 0." "{it:r} = `rho_nomed' ({it:p} = `p_nomed') for CZs without medical schools; {it:r} = `rho_med' ({it:p} = `p_med') for CZs with medical school.", span)
    legend(
        order(
            3 "`: label (has_med_school) 1'"
            2 "`: label (has_med_school) 0'"
            4 "{it:y} = {it:x}"
        )
        region(lcolor(black) lwidth(thin))
    )
    aspect(1)
    ;
#delimit cr
graph export "${College}/output/graphs/pop_wt/young_physicians_1960_1980-by_med_CZ.pdf", name(Graph) replace
restore

**# med school enrollment by CZ
* drop University of Puerto Rico
use "${College}/data/clean/med_school_enrollment_panel.dta" if !missing(czone), clear

collapse (sum) students_men students_women, by(czone year) fast

reshape long students_, i(czone year) j(sex) string
rename students_ enrollment

#delimit ;
scatter enrollment year if sex == "men", 
    connect(ascending) msymbol(none) 
    lcolor(stc1%50) lwidth(thin) 
    xlabel(1960 1969 1980)  xtitle("Year")
    ylabel(#4) ytitle("Male enrollment")
    name(enrollment_m, replace);
scatter enrollment year if sex == "women", 
    connect(ascending) msymbol(none) 
    lcolor(stc2%50) lwidth(thin) 
    xlabel(1960 1969 1980) xtitle("Year") 
    ylabel(#4) ytitle("Female enrollment")
    name(enrollment_f, replace);
#delimit cr
graph close enrollment_m enrollment_f
graph combine enrollment_m enrollment_f
/* #delimit ;
twoway (scatter enrollment year if sex == "men", 
    connect(ascending) msymbol(none) lcolor(stc1%50) lwidth(thin) yaxis(1))
    (scatter enrollment year if sex == "women", 
    connect(ascending) msymbol(none) lcolor(stc2%50) lwidth(thin) yaxis(2)),
    xlabel(1960 1969 1980)
    xtitle("year")
    ytitle("Male enrollment", axis(1))
    ytitle("Female enrollment", axis(2))
    legend(
        order(
            1 "Male"
            2 "Female"
        )
    )
    ;
#delimit cr */
graph export "${College}/output/graphs/enrollment_trend-by_sex.pdf", name(Graph) replace

bysort czone sex (year): gen enrollment_growth = enrollment-enrollment[_n-1]
bysort czone sex (year): gen enrollment_growth_rate = enrollment_growth/enrollment[_n-1]

#delimit ;
twoway 
    kdensity enrollment if sex == "men" & year == 1960 & !missing(enrollment) ||
    kdensity enrollment if sex == "men" & year == 1969 & !missing(enrollment) ||
    kdensity enrollment if sex == "men" & year == 1980 & !missing(enrollment) ||, 
    xlabel(#3)
    xtitle("Male enrollment")
    ytitle("kernel density")
    legend(
        order(
            1 "1960"
            2 "1969"
            3 "1980"
        )
    )
    name(enrollment_m, replace) 
;
#delimit ;
twoway
    kdensity enrollment if sex == "women" & year == 1960 & !missing(enrollment) ||
    kdensity enrollment if sex == "women" & year == 1969 & !missing(enrollment) ||
    kdensity enrollment if sex == "women" & year == 1980 & !missing(enrollment) ||, 
    xlabel(#4)
    xtitle("Female enrollment")
    ytitle("kernel density")
    legend(
        order(
            1 "1960"
            2 "1969"
            3 "1980"
        )
    )
    name(enrollment_f, replace) 
;
#delimit cr
graph close
grc1leg2 enrollment_m enrollment_f, cols(2) lrow(1) note("Note: Each curve corresponds to the density of enrollment counts in year {it:t}. Observations at the CZ level. Epanechnikov kernel.")
graph export "${College}/output/graphs/enrollment_kdensity.pdf", name(Graph) replace

#delimit ;
twoway 
    kdensity enrollment_growth if sex == "men" & year == 1969 & !missing(enrollment_growth) ||
    kdensity enrollment_growth if sex == "men" & year == 1980 & !missing(enrollment_growth) ||, 
    xlabel(#4)
    xtitle("Absolute change in male enrollment")
    ytitle("kernel density")
    legend(
        order(
            1 "1969"
            2 "1980"
        )
    )
    name(enrollment_growth_m, replace) 
;
#delimit ;
twoway
    kdensity enrollment_growth if sex == "women" & year == 1969 & !missing(enrollment_growth) ||
    kdensity enrollment_growth if sex == "women" & year == 1980 & !missing(enrollment_growth) ||, 
    xlabel(#4)
    xtitle("Absolute change in female enrollment")
    ytitle("kernel density")
    legend(
        order(
            1 "1969"
            2 "1980"
        )
    )
    name(enrollment_growth_f, replace) 
;
#delimit cr
graph close
grc1leg2 enrollment_growth_m enrollment_growth_f, cols(2) lrow(1) note("Note: Each curve corresponds to the density of (enrollment{sub:t} - enrollment{sub:t_prev}); t {&isin} {1960, 1969, 1980}. Observations at the CZ level." "Epanechnikov kernel.")
graph export "${College}/output/graphs/enrollment_growth_kdensity.pdf", name(Graph) replace

#delimit ;
twoway 
    kdensity enrollment_growth_rate if sex == "men" & year == 1969 & !missing(enrollment_growth_rate) ||
    kdensity enrollment_growth_rate if sex == "men" & year == 1980 & !missing(enrollment_growth_rate) ||, 
    xlabel(#4)
    xtitle("Relative change in male enrollment")
    ytitle("kernel density")
    legend(
        order(
            1 "1969"
            2 "1980"
        )
    )
    name(enrollment_growth_m, replace) 
;
#delimit ;
twoway
    kdensity enrollment_growth_rate if sex == "women" & year == 1969 & !missing(enrollment_growth_rate) ||
    kdensity enrollment_growth_rate if sex == "women" & year == 1980 & !missing(enrollment_growth_rate) ||, 
    xlabel(#4)
    xtitle("Relative change in female enrollment")
    ytitle("kernel density")
    legend(
        order(
            1 "1969"
            2 "1980"
        )
    )
    name(enrollment_growth_f, replace) 
;
#delimit cr
graph close
grc1leg2 enrollment_growth_m enrollment_growth_f, cols(2) lrow(1) note("Note: Each curve corresponds to the density of (enrollment{sub:t} - enrollment{sub:t_prev}) / enrollment{sub:t_prev}; t {&isin} {1960, 1969, 1980}." "Observations at the CZ level. Epanechnikov kernel.")
graph export "${College}/output/graphs/enrollment_growth_rate_kdensity.pdf", name(Graph) replace

**# descriptive stats, birthplace of foreign-born physicians, by gender
cap log close immigrant_physician_share
log using "${College}/output/tables/immigrant_physician_share.log", replace text name(immigrant_physician_share)
use year female physician_any us_born bpl* perwt* using "${College}/data/clean/ipums_usa_cz-constructed_vars.dta", clear
bysort year female: tab physician_any us_born [iweight=perwt_adj], row
log close immigrant_physician_share

cap log close immigrant_physician_birthplace
log using "${College}/output/tables/immigrant_physician_birthplace.log", replace text name(immigrant_physician_birthplace)
d
bysort year female: tab bpl if physician_any & !us_born [iweight=perwt_adj], sort
log close immigrant_physician_birthplace

**# predictive power of age/enrollment on young physician labor force
// NOTE: clarification per https://github.com/nshenhav/College_Integration/issues/5#issuecomment-3189805192
use "${College}/data/clean/med_school_enrollment_panel.dta" if !missing(czone), clear

collapse (sum) students_* graduates_*, by(czone year) fast

reshape long students_ graduates_, i(czone year) j(sex) string
rename (students_ graduates_) (enrollment graduates)

gen female = (sex == "women")
replace year = 1970 if year == 1969 // NOTE: we only have 1969 enrollment; #5

join enrollment graduates, into("${College}/data/clean/collapsed_sample-year_CZ_sex.dta") by(czone year female) nolabel assert(master matched) nogen
replace enrollment = 0 if enrollment == .
replace graduates = 0 if graduates == .

bysort czone year: egen total_pop = total(pop)

drop *_ns *hospitalist* inc* pop* nurse

rename total_pop pop

* linearly interpolate cumulative # female grads over the past decade
// NOTE: this evaluates to NA for CZs that have no young physicians in one decade and gains any or no young female physician in the next.
bysort czone (year female): gen female_grad_sum_approx = 11*(graduates[_n]+graduates[_n-2]) / 2 if female == 1
lab var female_grad_sum_approx "Linearly interpolated total female grads, T-10 to T"

* compute the share of young physicians who are female; age in [25,34]
bysort czone year (female): gen young_female_share = (physician_any_young[2]) / (physician_any_young[1]+physician_any_young[2])
bysort czone year (female): replace young_female_share = 0 if (physician_any_young[2]) == 0

* store CZ's female enrollment and share
bysort czone year (female): gen female_enrollment = enrollment[2]
bysort czone year (female): gen female_enrollment_share = enrollment[2] / (enrollment[1]+enrollment[2])
replace female_enrollment_share = 0 if female_enrollment == 0

* compute the ratio of cumulative # female grads over the past decade to # physicians who are "young" at the start of the decade (i.e., age in [25,34])
bysort czone (year female): gen female_grad_to_young_phys = female_grad_sum_approx /(physician_any_young[_n-2]+physician_any_young[_n-3])
bysort czone (year female): replace female_grad_to_young_phys = 0 if physician_any_young[_n-2]+physician_any_young[_n-3] == 0

keep if female == 1
drop physician* female enrollment graduates
gduplicates drop 

* compute the "predicted growth in young female share", i.e., change of the ratio
bysort czone (year): gen female_grad_to_young_phys_change = female_grad_to_young_phys[_n+1]-female_grad_to_young_phys[_n]
* compute the change in actual young female share
bysort czone (year): gen young_female_share_change = young_female_share[_n+1]-young_female_share[_n]
* compute change in enrollment
bysort czone (year): gen female_enrollment_change = female_enrollment[_n+1]-female_enrollment[_n]
bysort czone (year): gen female_enrollment_share_change = female_enrollment_share[_n+1]-female_enrollment_share[_n]

// keep if !mi(female_grad_to_young_phys_change)

foreach T in 1970 /* 1960 */ {
    // local T 1970
    * binscatter (T-10) - (T+10) acceleration in the young female share against the T young physician share
    pwcorr female_grad_to_young_phys_change young_female_share_change if year == `T', sig  
    local rho : di %04.3f r(rho)
    local p : di %04.3f r(sig)["female_grad_to_young_phys_change","young_female_share_change"]
    #delimit ;
        binscatter female_grad_to_young_phys_change young_female_share_change if year == `T',  nquantiles(30) /*  msize(tiny) mcolor(stc1%25) ||
        lfit female_grad_to_young_phys_change young_female_share_change if year == `T', */ 
        aspect(1)
        xtitle("change in share of young physicians who are female, `T'-`=`T'+10'") 
        ytitle("predicted growth in young female share, `=`T'-10'-`=`T'+10'") 
        note("Note: young is defined as age {&isin} [25,34], to proxy for recent graduates. {it:r} = `rho' ({it:p} = `p')." "{it:y}-values are the growth in the ratio between i) cumulative female grads over a decade (approx. {sup:11}{&frasl}{sub:2}({it:FemaleGrads{sub:T-10}+FemaleGrads{sub:T}})" "and ii) young physicans at the start of the decade (i.e., {it:YoungPhys{sub:T-10}}).", span);
    #delimit cr
    graph export "${College}/output/graphs/young_female_physician_predict_young_female_grads-`=`T'-10'-`=`T'+10'.pdf", name(Graph) replace 
    /* notes: female_grad_to_young_phys_change is 0 for CZs without medical schools; this is the overwhelming majority of places, and the best fit line is very flat and the correlation null because of these observations. 15 CZ-years (12 CZs, 1960 and 1970) had no female grads despite having medical schools. 3 CZs by 1969 have had 0 graduates. */

    // local T 1970
    * binscatter (T-10) - (T+10) acceleration in the young female share against the T young physician share; CZs with medical schools (three CZs had no female graduates over 1960-1970)
    preserve
    keep if has_med_school == 1
    pwcorr female_grad_to_young_phys_change young_female_share_change if year == `T', sig  
    local rho : di %04.3f r(rho)
    local p : di %04.3f r(sig)["female_grad_to_young_phys_change","young_female_share_change"]
    // reg female_grad_to_young_phys_change young_female_share_change if year == `T', r
    #delimit ;
        binscatter female_grad_to_young_phys_change young_female_share_change if year == `T', /*  msize(tiny) mcolor(stc1%25) ||
        lfit female_grad_to_young_phys_change young_female_share_change if year == `T' || 
        function y=x, lcolor(black) range(-0.5 1) || , */
        aspect(1)
        xtitle("change in share of young physicians who are female, `T'-`=`T'+10'") 
        ytitle("predicted growth in young female share, `=`T'-10'-`=`T'+10'") 
        note("Note: restricted to CZs with medical schools. Young is defined as age {&isin} [25,34], to proxy for recent graduates. {it:r} = `rho' ({it:p} = `p')." "{it:y}-values are the growth in the ratio between i) cumulative female grads over a decade (approx. {sup:11}{&frasl}{sub:2}({it:FemaleGrads{sub:T-10}+FemaleGrads{sub:T}})" "and ii) young physicans at the start of the decade (i.e., {it:YoungPhys{sub:T-10}}).", span);
    #delimit cr
    restore
    graph export "${College}/output/graphs/young_female_physician_predict_young_female_grads-`=`T'-10'-`=`T'+10'-med_CZ.pdf", name(Graph) replace 
    /* notes: */

    **## try population aweight
    // local T 1970
    * binscatter (T-10) - (T+10) acceleration in the young female share against the T young physician share, population weight
    pwcorr female_grad_to_young_phys_change young_female_share_change if year == `T' [aw=pop], sig  
    local rho : di %04.3f r(rho)
    local p : di %04.3f r(sig)["female_grad_to_young_phys_change","young_female_share_change"]
    #delimit ;
        binscatter female_grad_to_young_phys_change young_female_share_change if year == `T' [aw=pop],  nquantiles(30) /*  msize(tiny) mcolor(stc1%25) ||
        lfit female_grad_to_young_phys_change young_female_share_change if year == `T', */ 
        aspect(1)
        xtitle("change in share of young physicians who are female, `T'-`=`T'+10'") 
        ytitle("predicted growth in young female share, `=`T'-10'-`=`T'+10'") 
        note("Note: young is defined as age {&isin} [25,34], to proxy for recent graduates. {it:r} = `rho' ({it:p} = `p')." "{it:y}-values are the growth in the ratio between i) cumulative female grads over a decade (approx. {sup:11}{&frasl}{sub:2}({it:FemaleGrads{sub:T-10}+FemaleGrads{sub:T}})" "and ii) young physicans at the start of the decade (i.e., {it:YoungPhys{sub:T-10}}).", span);
    #delimit cr
    graph export "${College}/output/graphs/pop_wt/young_female_physician_predict_young_female_grads-`=`T'-10'-`=`T'+10'.pdf", name(Graph) replace 
    /* notes: female_grad_to_young_phys_change is 0 for CZs without medical schools; this is the overwhelming majority of places, and the best fit line is very flat and the correlation null because of these observations. 15 CZ-years (12 CZs, 1960 and 1970) had no female grads despite having medical schools. 3 CZs by 1969 have had 0 graduates. */

    // local T 1970
    * binscatter (T-10) - (T+10) acceleration in the young female share against the T young physician share; CZs with medical schools (three CZs had no female graduates over 1960-1970), population weight
    preserve
    keep if has_med_school == 1
    pwcorr female_grad_to_young_phys_change young_female_share_change if year == `T' [aw=pop], sig  
    local rho : di %04.3f r(rho)
    local p : di %04.3f r(sig)["female_grad_to_young_phys_change","young_female_share_change"]
    // reg female_grad_to_young_phys_change young_female_share_change if year == `T', r
    #delimit ;
        binscatter female_grad_to_young_phys_change young_female_share_change if year == `T' [aw=pop], /*  msize(tiny) mcolor(stc1%25) ||
        lfit female_grad_to_young_phys_change young_female_share_change if year == `T' || 
        function y=x, lcolor(black) range(-0.5 1) || , */
        aspect(1)
        xtitle("change in share of young physicians who are female, `T'-`=`T'+10'") 
        ytitle("predicted growth in young female share, `=`T'-10'-`=`T'+10'") 
        note("Note: restricted to CZs with medical schools. Young is defined as age {&isin} [25,34], to proxy for recent graduates. {it:r} = `rho' ({it:p} = `p')." "{it:y}-values are the growth in the ratio between i) cumulative female grads over a decade (approx. {sup:11}{&frasl}{sub:2}({it:FemaleGrads{sub:T-10}+FemaleGrads{sub:T}})" "and ii) young physicans at the start of the decade (i.e., {it:YoungPhys{sub:T-10}}).", span);
    #delimit cr
    restore
    graph export "${College}/output/graphs/pop_wt/young_female_physician_predict_young_female_grads-`=`T'-10'-`=`T'+10'-med_CZ.pdf", name(Graph) replace 
    /* notes: */
}

foreach T in 1960 1970 {
    // local T = 1970
    * binscatter change in young female share against change in female enrollment share, CZs with medical schools
    preserve
    keep if has_med_school == 1
    pwcorr female_enrollment_share_change young_female_share_change if year == `T', sig  
    local rho : di %04.3f r(rho)
    local p : di %04.3f r(sig)["female_enrollment_share_change","young_female_share_change"]
    #delimit ;
        binscatter young_female_share_change female_enrollment_share_change if year == `T',  nquantiles(30) /*  msize(tiny) mcolor(stc1%25) ||
        lfit young_female_share_change female_enrollment_share_change if year == `T', */ 
        aspect(1)
        xtitle("{&Delta} female enrollment share, `T'-`=`T'+10'") 
        ytitle("{&Delta} share of young physicians who are female, `T'-`=`T'+10'") 
        note("Note: restricted to CZs with medical schools. Young is defined as age {&isin} [25,34], to proxy for recent graduates. {it:r} = `rho' ({it:p} = `p')." "Change in female enrollment share is assigned 0 if enrollment is 0 in `T'.", span);
    #delimit cr
    restore
    graph export "${College}/output/graphs/female_enrollment_vs_young_female_share-`T'-`=`T'+10'-med_CZ.pdf", name(Graph) replace 

    // local T = 1970
    * binscatter change in young female share against change in female enrollment share, CZs with medical schools, population weight
    preserve
    keep if has_med_school == 1
    pwcorr female_enrollment_share_change young_female_share_change if year == `T' [aw=pop], sig  
    local rho : di %04.3f r(rho)
    local p : di %04.3f r(sig)["female_enrollment_share_change","young_female_share_change"]
    #delimit ;
        binscatter young_female_share_change female_enrollment_share_change if year == `T' [aw=pop],  nquantiles(30) /*  msize(tiny) mcolor(stc1%25) ||
        lfit young_female_share_change female_enrollment_share_change if year == `T', */ 
        aspect(1)
        xtitle("{&Delta} female enrollment share, `T'-`=`T'+10'") 
        ytitle("{&Delta} share of young physicians who are female, `T'-`=`T'+10'") 
        note("Note: restricted to CZs with medical schools. Young is defined as age {&isin} [25,34], to proxy for recent graduates. {it:r} = `rho' ({it:p} = `p')." "Change in female enrollment share is assigned 0 if enrollment is 0 in `T'." "", span);
    #delimit cr
    restore
    graph export "${College}/output/graphs/pop_wt/female_enrollment_vs_young_female_share-`T'-`=`T'+10'-med_CZ.pdf", name(Graph) replace 
}

* binscatter change in young female share (1970-1980) against change in female enrollment share (1960-1970), CZs with medical schools
preserve
keep if has_med_school == 1
tsset czone year, yearly delta(10)
gen female_enrol_share_change_lag = L.female_enrollment_share_change 
keep if !missing(female_enrol_share_change_lag,young_female_share_change)

pwcorr female_enrol_share_change_lag young_female_share_change, sig  
local rho : di %04.3f r(rho)
local p : di %04.3f r(sig)["female_enrol_share_change_lag","young_female_share_change"]
#delimit ;
    binscatter female_enrol_share_change_lag female_enrollment_share_change,  nquantiles(30) /*  msize(tiny) mcolor(stc1%25) ||
    lfit female_enrol_share_change_lag female_enrollment_share_change, */ 
    aspect(1)
    xtitle("{&Delta} female enrollment share, 1960-1970") 
    ytitle("{&Delta} share of young physicians who are female, 1970-1980") 
    note("Note: restricted to CZs with medical schools. Young is defined as age {&isin} [25,34], to proxy for recent graduates. {it:r} = `rho' ({it:p} = `p')." "Change in female enrollment share is assigned 0 if enrollment in 1960 is 0.", span);
#delimit cr
restore
graph export "${College}/output/graphs/female_enrollment_1970_vs_young_female_share_1980-med_CZ.pdf", name(Graph) replace 

* binscatter change in young female share (1970-1980) against change in female enrollment share (1960-1970), CZs with medical schools, population weight
preserve
keep if has_med_school == 1
tsset czone year, yearly delta(10)
gen female_enrol_share_change_lag = L.female_enrollment_share_change 
keep if !missing(female_enrol_share_change_lag,young_female_share_change)

pwcorr female_enrol_share_change_lag young_female_share_change [aw=pop], sig  
local rho : di %04.3f r(rho)
local p : di %04.3f r(sig)["female_enrol_share_change_lag","young_female_share_change"]
#delimit ;
    binscatter young_female_share_change female_enrol_share_change_lag [aw=pop],  nquantiles(30) /*  msize(tiny) mcolor(stc1%25) ||
    lfit young_female_share_change female_enrol_share_change_lag, */ 
    aspect(1)
    xtitle("{&Delta} female enrollment share, 1960-1970") 
    ytitle("{&Delta} share of young physicians who are female, 1970-1980") 
    note("Note: restricted to CZs with medical schools. Young is defined as age {&isin} [25,34], to proxy for recent graduates. {it:r} = `rho' ({it:p} = `p')." "Change in female enrollment share is assigned 0 if enrollment in 1960 is 0.", span);
#delimit cr
restore
graph export "${College}/output/graphs/pop_wt/female_enrollment_1970_vs_young_female_share_1980-med_CZ.pdf", name(Graph) replace 

**# predictive power of the share of young physicians on the change in the female physician share
use physician_any physician_any_young year female czone using "${College}/data/clean/collapsed_sample-year_CZ_sex.dta", clear

* compute the change in share of young physicians who are female ("young female share")
// NOTE: this evaluates to NA for CZs that have no young physicians in one decade and gains any young female physician in the next.
bysort czone (year female): gen young_female_share_change = (physician_any_young[_n+2]-physician_any_young[_n]) / (physician_any_young[_n]+physician_any_young[_n-1]) if female == 1

* compute the share of physicians who are "young"; age in [25,34]
bysort year czone: gen young_physician_share = (physician_any_young[1]+physician_any_young[2]) / (physician_any[1]+physician_any[2])
replace young_physician_share = 0 if young_physician_share == .

* compute the change in share of physicians who are female
// NOTE: this evaluates to NA for CZs that have no physicians in one decade and gains any female physician in the next.
bysort czone (year female): gen female_share_change =  (physician_any[_n+2]-physician_any[_n]) / (physician_any[_n]+physician_any[_n-1]) if female == 1

keep if female == 1
drop physician* female
gduplicates drop 

* compute the growth/change of young female share compared to decade after (note: this construction allows us to compare, say, 1970 young physician share with 1960-80 young female share)
bysort czone (year): gen young_female_share_change_diff = young_female_share_change[_n]-young_female_share_change[_n-1]
bysort czone (year): gen female_share_change_diff = female_share_change[_n]-female_share_change[_n-1]

// keep if !mi(female_share_change_diff)

foreach T in 1970 /* 1960 */ {
    // local T 1970
    * binscatter (T-10) - (T+10) acceleration in the young female share against the T young physician share
    pwcorr young_female_share_change_diff young_physician_share if year == `T', sig  
    local rho : di %04.3f r(rho)
    local p : di %04.3f r(sig)["young_female_share_change_diff","young_physician_share"]
    #delimit ;
    binscatter young_female_share_change_diff young_physician_share if year == `T', 
        xtitle("share of physicians who are young, `T'") 
        ytitle("{&Delta}{sup:2} share of young physicians who are female, `=`T'-10'-`=`T'+10'") 
        note("Note: young is defined as age {&isin} [25,34], to proxy for recent graduates. {it:r} = `rho' ({it:p} = `p')." "{&Delta}{sup:2} here denotes that {it:y}-values are second-order differences (i.e., difference in the change in shares).");
    #delimit cr
    graph export "${College}/output/graphs/young_physician_predict_young_female_physicians-`=`T'-10'-`=`T'+10'.pdf", name(Graph) replace 
    /* notes: downward trend? (once again, CZs with 0 young physician share -- because of no physicians or no young physicians -- are dropped) A CZ having a smaller young physician share in 1970 weakly correlates with an increase in the growth rate of females' share of young physicians; conversely, CZs with greater young physician shares see little to no change in the growth rate of young female physician share. */

    * binscatter (T-10) - (T+10) growth in the overall female physician share against the T young physician share
    pwcorr female_share_change_diff young_physician_share if year == `T', sig  
    local rho : di %04.3f r(rho)
    local p : di %04.3f r(sig)["female_share_change_diff","young_physician_share"]
    #delimit ;
    binscatter female_share_change_diff young_physician_share if year == `T', 
        xtitle("share of physicians who are young, `T'") 
        ytitle("{&Delta}{sup:2} share of physicians who are female, `=`T'-10'-`=`T'+10'") 
        note("Note: young is defined as age {&isin} [25,34], to proxy for recent graduates. {it:r} = `rho' ({it:p} = `p')." "{&Delta}{sup:2} here denotes that {it:y}-values are second-order differences (i.e., difference in the change in shares).");
    #delimit cr
    graph export "${College}/output/graphs/young_physician_predict_female_physicans-`=`T'-10'-`=`T'+10'.pdf", name(Graph) replace 
    /* notes: no correlation? (note CZs with 0 young physician share -- because of no physicians or no young physicians -- are dropped) Apparently, a CZ's change in growth rate of female physician share does not vary meaningfully with its 1970 young physician share. */
}
