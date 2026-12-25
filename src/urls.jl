# License: MIT
# Construction of download URLs for HMD and JMD data files

const HMD_BASE_URL = "https://www.mortality.org"
const HMD_DATA_PATH = "/File/GetDocument/hmd.v6"
const JMD_BASE_URL = "https://www.ipss.go.jp/p-toukei/JMD"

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

# Download URL for a JMD file; `pref` may be a name, a two-digit code or an integer
function jmd_url(pref::Union{AbstractString, Integer}, tbl::AbstractString, grp::AbstractString;
                 base_url::AbstractString=JMD_BASE_URL)::String
  code = resolve_prefecture(pref)
  grp = check_group(grp, get_jmd_groups(), "get_jmd_groups")
  if code == "00" && endswith(grp, "c")
    throw(ArgumentError("the census-centred groupings (\"$grp\") are published for prefectures 01 to 47 only, not All Japan"))
  end
  file = stats_filename(resolve_jmd_table(tbl), grp)
  return string(base_url, "/", code, "/STATS/", file)
end
