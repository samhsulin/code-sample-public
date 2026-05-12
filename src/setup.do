* Specify Stata version on which code was developed and tested
version 18

clear all

cap program drop confirmdir
program define confirmdir, rclass
/* forked from http://fmwww.bc.edu/repec/bocode/c/confirmdir.ado
A clever helper function to confirm existence of directory by checking whether we can cd to it */
	local cwd `"`c(pwd)'"'
	quietly capture cd `"`1'"'
	local confirmdir=_rc 
	quietly cd `"`cwd'"'
	return scalar confirmdir = `confirmdir'
end

**# Set root directory global
/*
Replace with "username" user's login name, and set global 'root' to the path to the top-level of the replication folder on the user's machine
*/
if c(username) == "username" {
	global College "path/to/college_integration/folder"
	global College_dropbox "path/to/dropbox/folder"
}
/* Alternatively, define the global 'root' in your profile.do */

* Check root macro exists
capture confirm existence ${College}
if _rc != 0 {
	disp as error "Macro 'College' not found. Make sure to set up setup.do, or define the global 'College' in your profile.do"
	error _rc
}
capture confirm existence ${College_dropbox}
if _rc != 0 {
	disp as error "Macro 'College_dropbox' not found. Make sure to define the global 'College_dropbox' if need to export results to Dropbox"
}


* Configure settings
set varabbrev off
set more off

**# Install/update required packages

ssc install require, replace
require using "${College}/src/requirements.txt", install

**# set up directory structure if not already set up; src is presumed to exist
/* makes sure we have:
.
	|--data
	|----raw
	|----temp
	|----clean
	|--src
	|--output
	|----graphs
	|----logs
	|----tables
*/

local folders "data/raw data/temp data/clean output/graphs output/logs output/tables"
foreach folder in `folders' {
	cap confirmdir "${College}/`folder'"
	if r(confirmdir) != 0 {
		di "Creating directory ${College}/`folder'"
		mkdir "${College}/`folder'"
	}
}


* Assign name of the IPUMS extract (uncompressed) to be used
local potential_files : dir "${College}/data/raw" files "usa_*.dta"
local potential_files : list sort potential_files

local n : list sizeof potential_files

global latest_extract "`: word `n' of `potential_files''"
