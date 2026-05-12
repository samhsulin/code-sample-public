clear all

* load county table from Census Bureau; 2010 codes
import delimited state_abb statefip countyfip county_name using "${College}/data/raw/national_county.txt", clear colrange(1:4)

tempfile counties
save `counties'

import delimited using "${College}/data/temp/med_school_county.csv", clear varname(1) case(lower)

isid medicalschool

gen county_name = gmaps_county_long

**# fill / correct locations assigned by Google Maps API

/* https://philadelphiaencyclopedia.org/essays/womans-medical-college-of-pennsylvania/; Philadelphia */
replace county_name = "Philadelphia County" if medicalschool == "Woman's Medical College"
replace state_abb = "PA" if medicalschool == "Woman's Medical College"
/* https://md.rcm.upr.edu/; San Juan */
replace county_name = "San Juan Municipio" if medicalschool == "University of Puerto Rico"
replace state_abb = "PR" if medicalschool == "University of Puerto Rico"
/* https://howard.edu/; D.C. */
replace county_name = "District of Columbia" if medicalschool == "Howard University"
replace state_abb = "DC" if medicalschool == "Howard University"
/* https://med.stanford.edu/about/highlights/history.html; not Orange county */
replace county_name = "Santa Clara County" if medicalschool == "Stanford University"
/* https://medicine.yale.edu/about/history-facts-and-figures/; https://portal.ct.gov/choosect/regions/new-haven; New Haven County */
replace county_name = "New Haven County" if medicalschool == "Yale University"
replace state_abb = "CT" if medicalschool == "Yale University"
/* https://hospital.uillinois.edu/about-ui-health/mission-vision-and-values/history; https://medicine.uic.edu/about/#tab-sectionID-5-1; med school historically based in Chicago */
replace county_name = "Cook County" if medicalschool == "University of Illinois"
/* https://50th.uci.edu/blog/2015/01/06/california-college-of-medicine-approved-as-uci-college-of-medicine/index.html; https://www.lib.uci.edu/sites/all/themerger/birth-of-uci-college-of-medicine.php; began in Los Angeles, moved to Irvine in 1968 --> both in same CZ*/
replace county_name = "Orange County" if medicalschool == "California College of Medicine"
replace state_abb = "CA" if medicalschool == "California College of Medicine"
/* https://www.cuanschutz.edu/about/our-history#ac-long-history-of-academic-research-and-treatment-excellence-0; medical campus started in Boulder, CO, moved to Denver and Aurora in later years. All three localities are in the same CZ */
replace county_name = "Denver County" if medicalschool == "University of Colorado"
/* https://www.medschool.lsuhsc.edu/alumni_affairs/history.aspx#early; https://www.worldatlas.com/articles/the-oldest-hospitals-in-the-united-states.html; medical school is in New Orleans */
replace county_name = "Orleans Parish" if medicalschool == "Louisiana State University"
/* https://www.upstate.edu/; http://www.ongov.net/; Syracuse is in Onondaga County */
replace county_name = "Onondaga County" if medicalschool == "State University of New York, Upstate"
replace state_abb = "NY" if medicalschool == "State University of New York, Upstate"
/* https://medicine.iu.edu/about/history; https://cfs.indianapolis.iu.edu/about/building-info.html#panel-0-1416786213-17-label; med school historically and primarily based in Indianapolis */
replace county_name = "Marion County" if medicalschool == "Indiana University"
/* https://www.jhu.edu/; https://publications.newberry.org/ahcb/documents/MD_Individual_County_Chronologies.htm#Individual_County_Chronologies; Baltimore independent city */
replace county_name = "Baltimore city" if medicalschool == "Johns Hopkins University"
replace state_abb = "MD" if medicalschool == "Johns Hopkins University"
/* https://www.slu.edu/medicine/about/history.php; facilities in St. Louis, MO, same CZ as St. Louis County */
replace county_name = "St. Louis city" if medicalschool == "St. Louis University"
/* https://medicine.washu.edu/; API mistook for UW in Washington state */
replace county_name = "St. Louis city" if medicalschool == "Washington University"
replace state_abb = "MO" if medicalschool == "Washington University"
/* https://www.gwu.edu/; API made a mistake for the county */
replace county_name = "District of Columbia" if medicalschool == "George Washington University"
/* https://www.umc.edu/UMMC/About-Us/History/History-Overview.html; https://catalog.olemiss.edu/university/history; med school is in Jackson, while main campus is in Oxford */
replace county_name = "Hinds County" if medicalschool == "University of Mississippi"
/* https://www.medschool.umaryland.edu/about/  */
replace county_name = "Baltimore city" if medicalschool == "University of Maryland"
replace state_abb = "MD" if medicalschool == "University of Maryland"
/* https://www.ohsu.edu/school-of-medicine/school-medicine-history; present-day OHSU in Multnomah County */
replace county_name = "Multnomah County" if medicalschool == "University of Oregon"
/* https://gsm.utmck.edu/about/history.cfm; NOTE: College of Medicine is in Memphis, TN (Shelby County), while the main campus is in Knoxville, TN (Knox County) */
replace county_name = "Shelby County" if medicalschool == "University of Tennessee"
/* https://www.britannica.com/topic/Thomas-Jefferson-University  */
replace county_name = "Philadelphia County" if medicalschool == "Jefferson Medical College"
replace state_abb = "PA" if medicalschool == "Jefferson Medical College"
/* https://weill.cornell.edu/our-story/history; med school is in NYC/Manhattan */
replace county_name = "New York County" if medicalschool == "Cornell University"
/* https://www.ouhsc.edu/about/history; med school is in Oklahoma City */
replace county_name = "Oklahoma County" if medicalschool == "University of Oklahoma"
/* https://www.ncpedia.org/education/medical#:~:text=North%20Carolina%20Medical%20Schools%20in%20the%2020th%20Century; in Chapel Hill, NC,  */
replace county_name = "Orange County" if medicalschool == "University of North Carolina"
/* bad name: should be University of South Dakota; https://www.usd.edu/Academics/Colleges-and-Schools/sanford-school-of-medicine/About-Us; https://red.library.usd.edu/cgi/viewcontent.cgi?article=1001&context=admin#page=4; med school is in Vermillion for our analysis window */
replace county_name = "Clay County" if medicalschool == "State University of South Dakota"
/* https://medschool.vcu.edu/about/history/; https://publications.newberry.org/ahcb/documents/VA_Individual_County_Chronologies.htm#Individual_County_Chronologies; Richmond independent city */
replace county_name = "Richmond city" if medicalschool == "Medical College of Virginia"
replace state_abb = "VA" if medicalschool == "Medical College of Virginia"
/* https://www.kumc.edu/school-of-medicine/about/history.html#:~:text=The%20new%20School%20of%20Medicine%20opened%20in%201924%20in%20its%20current%20location,%20the%20school's%20location; in Kansas City, KS */
replace county_name = "Wyandotte County" if medicalschool == "University of Kansas"
/* https://som.georgetown.edu/mission-and-culture/history/#; Washington D.C. */
replace county_name = "District of Columbia" if medicalschool == "Georgetown University"
replace state_abb = "DC" if medicalschool == "Georgetown University"
/* https://digitalcommons.unmc.edu/cgi/viewcontent.cgi?filename=1&article=1000&context=unmc_books&type=additional; in Omaha -> Douglas County */
replace county_name = "Douglas County" if medicalschool == "University of Nebraska"
/* https://www.bcm.edu/about-us/mission-vision-values/history; https://www.tmc.edu/; separated College of Medicine separated from Baylor University in 1969, and the entity of interest is at Texas Medical Center in Houston */
replace county_name = "Harris County" if medicalschool == "Baylor University"
/* https://exhibits.hsl.virginia.edu/centennial/growth_part2/index.html; exhibits.hsl.virginia.edu/centennial/growth_part3/index.html; medical campus in Charlottesville, VA (other parts in surrounding Albemarle county) */
replace county_name = "Charlottesville city" if medicalschool == "University of Virginia"
/* https://medicine.musc.edu/about/history/history-1824-to-2010; now MUSC, in central Charleston, SC */ 
replace county_name = "Charleston County" if medicalschool == "Medical College of South Carolina"
/* https://www.uab.edu/medicine/home/about/history; https://www.arcgis.com/apps/View/index.html?appid=8f31c69f27e740659c3a3824ee13ec62; in Birmingham, AL */
replace county_name = "Jefferson County" if medicalschool == "Medical College of Alabama"
/* https://www.rosalindfranklin.edu/academics/chicago-medical-school/about-the-school/history/; was in Chicago until 1980 (end of our analysis window?) */
replace county_name = "Cook County" if medicalschool == "Chicago Medical School"



fmerge m:1 county_name state_abb using `counties', keep(1 3)

drop _merge gmaps_county_long gmaps_county_short

gen cty_fips = statefip * 1000 + countyfip // for merging with crosswalk
replace cty_fips = 12025 if cty_fips == 12086 // Miami-Dade County

* load David Dorn's 1990 county to CZ crosswalk; has numeric variables "czone" and "cty_fips"; unique at cty_fips level
/* ad-hoc notes: 

- crosswalk does not cover Puerto Rico -> University of Puerto Rico would get dropped, and maybe this is an extension of #3 (https://github.com/nshenhav/College_Integration/issues/3)
- Miami-Dade County (12086) need to be reverted to the old code (12025)
*/

fmerge m:1 cty_fips using "${College}/data/raw/cw_cty_czone/cw_cty_czone.dta", keep(1 3)
list medicalschool if _merge == 1
drop _merge

* save table of med schools, now with county and CZ info
save "${College}/data/temp/med_school_county_CZ.dta", replace

* export a CSV table/spreadsheet with full documentation
gen notes = ""
replace notes = "https://philadelphiaencyclopedia.org/essays/womans-medical-college-of-pennsylvania/; Philadelphia" if medicalschool == "Woman's Medical College"
replace notes = "https://md.rcm.upr.edu/; San Juan" if medicalschool == "University of Puerto Rico"
replace notes = "https://howard.edu/; D.C." if medicalschool == "Howard University"
replace notes = "https://doi.org/doi:10.7282/T3BC40CF; https://archives.libraries.rutgers.edu/repositories/9/resources/420; New Brunswick/Piscataway --> in Middlesex county. New Jersey Medical School has been affiliated with Rutgers as well, but it's based in Neward in Essex County. Regardless, both are in the same CZ" if medicalschool == "Rutgers State University"
replace notes = "https://www.bumc.bu.edu/medlib/resources/reference-tools/historical-timeline/; Boston" if medicalschool == "Boston University"
replace notes = "https://www.downstate.edu/education-training/college-of-medicine/about/history.html; Brooklyn, NY" if medicalschool == "State University of New York, Downstate"
replace notes = "https://www.ucsf.edu/about/history-1; San Francisco, CA" if medicalschool == "University of California, San Francisco"
replace notes = "https://timeline.unm.edu/item/bringing-medicine-to-new-mexico.html; https://hsc.unm.edu/medicine/about/; Albuquerque --> in Bernalillo county" if medicalschool == "University of New Mexico"
replace notes = "https://case.edu/medicine/about/history; https://case.edu/about/history/; the university (and the medical school) has been in Cleveland since 1882." if medicalschool == "Case Western Reserve University"
replace notes = "https://archives.med.nyu.edu/collections/bellevue-hospital-medical-college-guide-records; https://archives.med.nyu.edu/about/nyu-langone-health-history; merged with Bellevue Hospital Medical College in the late 19th century, and both have been in New York City, and NYC is in one CZ." if medicalschool == "New York University"
replace notes = "https://pritzker.uchicago.edu/about; appears to have always been in Hyde Park/Chicago" if medicalschool == "University of Chicago"
replace notes = "https://medicine.llu.edu/about/history; unreliable primary source, but the medical school was split between Los Angeles and Loma Linda and settled in the latter in the late 1960s. Regardless, both Los Angeles and San Bernardino counties are in the same CZ" if medicalschool == "Loma Linda University"
replace notes = "https://www.surgery.wisc.edu/2024/11/04/100-years-of-surgery-celebrating-10-decades-of-improving-lives-and-moving-health-care-forward/; appears to have been located in Madison" if medicalschool == "University of Wisconsin"
replace notes = "https://www.vagelos.columbia.edu/about-us/history-vagelos-college-physicians-and-surgeons; predecessor and constituent institutions based in NYC/Manhattan" if medicalschool == "Columbia University"
replace notes = "https://medicine.temple.edu/about/history; based in Philadelphia, PA" if medicalschool == "Temple University"
replace notes = "https://med.stanford.edu/about/highlights/history.html; Stanford/Palo Alto in Santa Clara county" if medicalschool == "Stanford University"
replace notes = "https://lextoday.6amcity.com/university-kentucky-healthcare-lexington-ukhealthcare; many campuses, but was primarily serving Lexington" if medicalschool == "University of Kentucky"
replace notes = "https://einsteinmed.edu/about/history; in the Bronx/NYC" if medicalschool == "Albert Einstein College of Medicine"
replace notes = "https://www.albanymed.org/our-story/; in Albany, adjacent to the Albany Medical Center" if medicalschool == "Albany Medical College"
replace notes = "https://www.nymc.edu/about/history/; started in Manhattan, moved to Westchester county in 1971 --> same CZ" if medicalschool == "New York Medical College"
replace notes = "https://ww2.tnstate.edu/library/digital/meharry.htm; in Nashville" if medicalschool == "Meharry Medical College"
replace notes = "https://medicine.yale.edu/about/history-facts-and-figures/; https://portal.ct.gov/choosect/regions/new-haven; New Haven County" if medicalschool == "Yale University"
replace notes = "https://hospital.uillinois.edu/about-ui-health/mission-vision-and-values/history; https://medicine.uic.edu/about/#tab-sectionID-5-1; med school historically based in Chicago" if medicalschool == "University of Illinois"
replace notes = "https://www.lib.uci.edu/sites/all/themerger/birth-of-uci-college-of-medicine.php; https://50th.uci.edu/blog/2015/01/06/california-college-of-medicine-approved-as-uci-college-of-medicine/index.html; began in Los Angeles, moved to Irvine in 1968 --> both in same CZ" if medicalschool == "California College of Medicine"
replace notes = "https://wayne.edu/about/history; in Detroit, MI" if medicalschool == "Wayne State University"
replace notes = "https://medicine.hsc.wvu.edu/about/school-history/; https://medicine.wvu.edu/alumni/two-year-school-alumni/the-history-of-the-west-virginia-university-school-of-medicine/; in Morgantown, WV" if medicalschool == "West Virginia University"
replace notes = "https://medstudenthandbook.hms.harvard.edu/history-harvard-medicine#:~:text=The%20Medical%20School%20moved%20from%20Cambridge%20to%20Boston%20in%201810%20and%20has%20been%20here%20ever%20since." if medicalschool == "Harvard Medical School"
replace notes = "https://www.cuanschutz.edu/about/our-history#ac-long-history-of-academic-research-and-treatment-excellence-0; started in Boulder, CO, moved to Denver and Aurora in later years. All three localities are in the same CZ" if medicalschool == "University of Colorado"
replace notes = "https://medicine.buffalo.edu/about/history.html#:~:text=In%201893,%20moved%20to%20the%20university%E2%80%99s%20South%20Campus.; https://library.buffalo.edu/specialcollections/archives/ubhistory/campuses/detail.html?ID=5; in Buffalo, NY" if medicalschool == "State University of New York at Buffalo"
replace notes = "https://www.medschool.lsuhsc.edu/alumni_affairs/history.aspx#early; https://www.worldatlas.com/articles/the-oldest-hospitals-in-the-united-states.html; medical school is in New Orleans" if medicalschool == "Louisiana State University"
replace notes = "https://www.upstate.edu/com/about/history.php; https://www.upstate.edu/directions/wh.php; Syracuse, NY" if medicalschool == "State University of New York, Upstate"
replace notes = "https://www.maa.pitt.edu/about/school-medicine-history; https://edits.nationalmap.gov/apps/gaz-domestic/public/search/names/1182822; in Pittsburgh, PA" if medicalschool == "University of Pittsburgh"
replace notes = "https://www.michiganmedicine.org/about-us/michigan-medicine-history; https://maps.studentlife.umich.edu/building/diag-central-campus; various expanisions all in Ann Arbor and Chelsea in Washtenaw County" if medicalschool == "University of Michigan"
replace notes = "https://www.feinberg.northwestern.edu/about/history/1901-1950.html; www.feinberg.northwestern.edu/about/history/1951-2000.html; Evanston and Chicago, IL" if medicalschool == "Northwestern University"
replace notes = "https://web.archive.org/web/20060925090553/http://library.dartmouth.edu/cdp/read.php?cdp_id=55; facilities in Hanover and Lebanon, NH" if medicalschool == "Dartmouth Medical School"
replace notes = "https://medicine.iu.edu/about/history; https://cfs.indianapolis.iu.edu/about/building-info.html#panel-0-1416786213-17-label; med school historically and primarily based in Indianapolis, IN" if medicalschool == "Indiana University"
replace notes = "https://keck.usc.edu/otolaryngology/department-history/#chapter=chapter4; Los Angeles, CA" if medicalschool == "University of Southern California"
replace notes = "https://www.jhu.edu/; https://publications.newberry.org/ahcb/documents/MD_Individual_County_Chronologies.htm#Individual_County_Chronologies; https://www.hopkinsmedicine.org/about/history/timeline/; Baltimore independent city" if medicalschool == "Johns Hopkins University"
replace notes = "https://med.miami.edu/about-us/history; https://www.fop.miami.edu/_assets/pdf/cpd-pdf/um-medical-campus-tour_v8---reduced-size-1.pdf; various expansions in Miami-Dade" if medicalschool == "University of Miami"
replace notes = "https://www.slu.edu/medicine/about/history.php; facilities in St. Louis, MO" if medicalschool == "St. Louis University"
replace notes = "https://medicine.washu.edu/about/history/" if medicalschool == "Washington University"
replace notes = "https://smhs.gwu.edu/about/history; facilities in D.C." if medicalschool == "George Washington University"
replace notes = "https://medschool.duke.edu/about-us/history; https://medschool.duke.edu/about-us/duke-durham; based in Durham, NC" if medicalschool == "Duke University"
replace notes = "https://www.umc.edu/UMMC/About-Us/History/History-Overview.html; https://catalog.olemiss.edu/university/history; med school is in Jackson, while main campus is in Oxford" if medicalschool == "University of Mississippi"
replace notes = "https://www.utsouthwestern.edu/about-us/mission-history/; in Dallas, TX" if medicalschool == "University of Texas, Southwestern"
replace notes = "https://medicine.uiowa.edu/about-us/history; in Iowa City, IA" if medicalschool == "University of Iowa"
replace notes = "https://history.med.ufl.edu/course-offerings/general-timeline-for-the-j-hillis-miller-health-science-center/#:~:text=1949%20Lippard%20Report%20filed; in Gainesville, FL" if medicalschool == "University of Florida"
replace notes = "https://www.utmb.edu/som/home/history-past-deans; in Galveston, TX" if medicalschool == "University of Texas, medical branch"
replace notes = "https://www.medschool.umaryland.edu/about/; in Baltimore, MD" if medicalschool == "University of Maryland"
replace notes = "https://njms.rutgers.edu/about_njms/timeline.php; moves from Jersey city to Newark in late 1960s, but both are in the same CZ" if medicalschool == "New Jersey College of Medicine, Seton Hall University"
replace notes = "https://web.archive.org/web/20001003125127/http://www.bizjournals.com/philadelphia/stories/2000/01/10/story9.html; in Philadelphia, PA" if medicalschool == "Hahnemann Medical College"
replace notes = "https://med.und.edu/about/history.html; in Grand Forks, ND" if medicalschool == "University of North Dakota"
replace notes = "https://www.ohsu.edu/school-of-medicine/school-medicine-history; in Portland, OR" if medicalschool == "University of Oregon"
replace notes = "https://medicine.osu.edu/about-us/institution/history; wexnermedical.osu.edu/about-us/our-history; in Columbus, OH" if medicalschool == "Ohio State University"
replace notes = "https://ahc-ohp.lib.umn.edu/category/school-of-medicine/; ahc-ohp.lib.umn.edu/medical-school-timeline/; primarily in Minneapolis, MN, then expanded into Duluth in 1972" if medicalschool == "University of Minnesota"
replace notes = "https://medicine.tufts.edu/about/school-medicine/history-tufts-school-medicine; in Boston" if medicalschool == "Tufts University School of Medicine"
replace notes = "https://medicine.missouri.edu/150; https://www.muhealth.org/about-us/history; in Columbia, MO" if medicalschool == "University of Missouri"
replace notes = "https://gsm.utmck.edu/about/history.cfm; College of Medicine is in Memphis, TN (Shelby County), while the main campus is in Knoxville, TN (Knox County)" if medicalschool == "University of Tennessee"
replace notes = "https://medschool.ucla.edu/about/culture-mission/medical-school-history; and primary source; Los Angeles, CA" if medicalschool == "University of California, Los Angeles"
replace notes = "https://www.britannica.com/topic/Thomas-Jefferson-University; Philadelphia, PA" if medicalschool == "Jefferson Medical College"
replace notes = "https://medschool.vanderbilt.edu/history/; in Nashville, TN" if medicalschool == "Vanderbilt University"
replace notes = "https://www.uvmhealth.org/medcenter/about-uvm-medical-center/overview/history; in Burlington, VT" if medicalschool == "University of Vermont"
replace notes = "https://weill.cornell.edu/our-story/history; med school is in NYC/Manhattan" if medicalschool == "Cornell University"
replace notes = "https://www.ouhsc.edu/about/history; med school is in Oklahoma City" if medicalschool == "University of Oklahoma"
replace notes = "https://www.ncpedia.org/education/medical#:~:text=North%20Carolina%20Medical%20Schools%20in%20the%2020th%20Century; in Chapel Hill, NC" if medicalschool == "University of North Carolina"
replace notes = "https://www.usd.edu/Academics/Colleges-and-Schools/sanford-school-of-medicine/About-Us; https://red.library.usd.edu/cgi/viewcontent.cgi?article=1001&context=admin#page=4; med school is in Vermillion for our analysis window" if medicalschool == "State University of South Dakota"
replace notes = "https://medschool.vcu.edu/about/history/; https://publications.newberry.org/ahcb/documents/VA_Individual_County_Chronologies.htm#Individual_County_Chronologies; Richmond independent city" if medicalschool == "Medical College of Virginia"
replace notes = "https://school.wakehealth.edu/about-the-school/history; in Winston-Salem, NC" if medicalschool == "Bowman-Gray School of Medicine"
replace notes = "https://louisville.edu/medicine/about/history; in Louisville, KY" if medicalschool == "University of Louisville"
replace notes = "https://www.kumc.edu/school-of-medicine/about/history.html#:~:text=The%20new%20School%20of%20Medicine%20opened%20in%201924%20in%20its%20current%20location,%20the%20school's%20location; in Kansas City, KS" if medicalschool == "University of Kansas"
replace notes = "https://web.uams.edu/about/uams-history/; various locations in Little Rock, AR" if medicalschool == "University of Arkansas"
replace notes = "https://www.historylink.org/File/3332; https://www.uwmedicine.org/about/contact-us; in Seattle, WA" if medicalschool == "University of Washington"
replace notes = "https://som.georgetown.edu/mission-and-culture/history/#; Washington D.C." if medicalschool == "Georgetown University"
replace notes = "https://archive.org/details/medicalcolleges00assogoog/page/n12/mode/2up; www.luc.edu/stritch/about/history/; merge of several institutions based in Chicago, IL" if medicalschool == "Loyola University Stritch School of Medicine"
replace notes = "https://med.emory.edu/about/history/index.html; https://www.emorywheel.com/article/2017/12/emory-cdc-to-be-annexed-into-atlanta; in Druid Hills in DeKalb county, GA" if medicalschool == "Emory University"
replace notes = "https://www.marquette.edu/about/history.php; https://www.wisconsinhistory.org/Records/Newspaper/BA7876; www.mcw.edu/about-mcw/history-of-mcw/history-timeline; in Milwaukee, WI" if medicalschool == "Marquette University"
replace notes = "https://digitalcommons.unmc.edu/cgi/viewcontent.cgi?filename=1&article=1000&context=unmc_books&type=additional; in Omaha, NE" if medicalschool == "University of Nebraska"
replace notes = "https://www.med.upenn.edu/evpdean/perelman-school-of-medicine-history-timeline.html; in Philadelphia, PA" if medicalschool == "University of Pennsylvania"
replace notes = "https://www.facilities.rochester.edu/history/MC/SMH.htm; https://www.facilities.rochester.edu/history/MC/SMD.htm; https://www.urmc.rochester.edu/about-us/history-of-urmc; in Rochester, NY" if medicalschool == "University of Rochester"
replace notes = "https://medicine.tulane.edu/about-us/school-medicine-history; in New Orleans, LA" if medicalschool == "Tulane University"
replace notes = "https://www.bcm.edu/about-us/mission-vision-values/history; https://www.tmc.edu/; in Houston, TX" if medicalschool == "Baylor University"
replace notes = "https://www.augusta.edu/mcg/documents/mcghistory.pdf; various buildings in Augusta, GA" if medicalschool == "Medical College of Georgia"
replace notes = "https://exhibits.hsl.virginia.edu/centennial/growth_part2/index.html; exhibits.hsl.virginia.edu/centennial/growth_part3/index.html; https://opendata.charlottesville.org/datasets/charlottesville::municipal-boundary-area; medical campus in Charlottesville, VA (other parts in surrounding Albemarle county)" if medicalschool == "University of Virginia"
replace notes = "https://medicine.musc.edu/about/history/history-1824-to-2010; now MUSC, in central Charleston, SC" if medicalschool == "Medical College of South Carolina"
replace notes = "https://www.uchealth.com/about/history/; in Cincinatti, OH" if medicalschool == "University of Cincinnati"
replace notes = "https://collections.lib.utah.edu/details?id=1035703; https://collections.lib.utah.edu/details?id=1036079; in Salt Lake City, UT" if medicalschool == "University of Utah"
replace notes = "https://www.uab.edu/medicine/home/about/history; in Birmingham, AL" if medicalschool == "Medical College of Alabama"
replace notes = "https://www.rosalindfranklin.edu/academics/chicago-medical-school/about-the-school/history/; was in Chicago until 1980" if medicalschool == "Chicago Medical School"
replace notes = "https://www.creighton.edu/about/mission-history/history; appears to have been in Omaha, NE" if medicalschool == "Creighton University"

export delimited medicalschool county_name state_abb notes using "${College}/data/temp/med_school_county_documentation.csv", replace

* save table/crosswalk of number of med schools in each CZ
contract czone, freq(n_med_schools) nomiss 
save "${College}/data/clean/CZ_med_school_freqs.dta", replace
