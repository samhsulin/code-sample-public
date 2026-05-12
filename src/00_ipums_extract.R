# install.packages("ipumsr")
library(ipumsr)
library(tidyverse)

# create an API key from https://account.ipums.org/api_keys
Sys.setenv(IPUMS_API_KEY = read_lines("src/ipums_key.txt")[[1]])

#' https://usa.ipums.org/usa-action/samples/sample_ids contains
#' the table of sample names and their IDs.
#' We want 1960 5%, 1970 1% Metro, and 1980 5%;
#' These are us1960b, us1970c/us1970d, and us1980a
#' https://usa.ipums.org/usa/sampdesc.shtml#us1970c

extract <- 
    define_extract_micro(
        collection = "usa",
        description = "1960 5%, 1970 1% Metro (forms 1 and 2), 1980 5%; geographic, demographic vars",
        samples = c("us1960b", "us1970c", "us1970d", "us1980a"),
        variables = list(
            var_spec(
                "STATEFIP",
                case_selections = c(
                    "01", "04", "05", "06", "08", "09", "10", "11", "12", "13", 
                    "16", "17", "18", "19", "20", "21", "22", "23", "24", "25", 
                    "26", "27", "28", "29", "30", "31", "32", "33", "34", "35", 
                    "36", "37", "38", "39", "40", "41", "42", "44", "45", "46", 
                    "47", "48", "49", "50", "51", "53", "54", "55", "56", "99"
                )
            ), 
            "COUNTYFIP", "PUMA", "PUMAMINI",
            "SEX", "AGE", "EDUC", "EMPSTAT", "OCC1950", "IND1950",
            "INCWAGE", "INCBUSFM", "INCBUS", "INCFARM", "INCTOT",
            "CPI99", "CNTYGP97", "CNTYGP98", "SCHOOL", "GRADEATT",
            "BPL"
        ),
        data_format = "stata"
    )

extract <- extract |> 
    submit_extract()

extract_download <- extract |>
    wait_for_extract(
        initial_delay_seconds = 120
    )

ddi_path <- extract_download |>
    download_extract(
        download_dir = "data/raw",
        overwrite = TRUE
    )

extract_name = ddi_path |> 
    basename() |> 
    str_replace(
        pattern = "(.*?)\\..*$", 
        replacement = "\\1"
    )

# default_names <- list.files(
#         path = "data/raw",
#         pattern = extract_name,
#         full.names = TRUE
#     )
# clean_names <- default_names |> 
#     str_replace(
#         extract_name,
#         paste0("ipums_usa-",format(Sys.Date(),"%Y%m%d"))
#     )

# file.rename(
#     from = default_names,
#     to = clean_names
# )

extract_paths = paste0(
    "data/raw/",
    list.files(
        path = "data/raw",
        pattern = ".gz"
    )
)
extract_path <- extract_paths[length(extract_paths)]

require(R.utils)
uncompressed_extract_path <- gunzip(
    extract_path,
    overwrite = TRUE,
    remove = FALSE
)
