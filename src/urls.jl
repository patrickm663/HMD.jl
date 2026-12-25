# License: MIT
# Construction of download URLs for HMD data files

const HMD_BASE_URL = "https://www.mortality.org"
const HMD_DATA_PATH = "/File/GetDocument/hmd.v6"

# Name of the file in a country's `STATS` folder that holds table `tbl` (a
# code) at grouping `grp`. Files without an age-by-period grouping drop it.
function stats_filename(tbl::AbstractString, grp::AbstractString)::String
  if tbl ∈ ("Births", "Deaths_lexis", "Exposures_lexis")
    return tbl * ".txt"
  elseif tbl == "Population"
    return grp == "1x5" ? "Population5.txt" : "Population.txt"
  elseif tbl == "E0per" && grp == "1x1"
    return tbl * ".txt"
  else
    return tbl * "_" * grp * ".txt"
  end
end

# Download URL for an HMD file; `country` and `tbl` may be names or codes
function hmd_url(country::AbstractString, tbl::AbstractString, grp::AbstractString;
                 base_url::AbstractString=HMD_BASE_URL)::String
  code = resolve_country(country)
  file = stats_filename(resolve_table(tbl), check_group(grp, get_groups(), "get_groups"))
  return string(base_url, HMD_DATA_PATH, "/", code, "/STATS/", file)
end

