# License: MIT
# Valid countries, tables and groupings, and helpers to resolve
# long-form names into the codes used in download URLs.

"""
    get_countries()::Dict{String, String}

Return a `Dict` mapping the long-form name of each HMD country or territory
(for example `"Australia"`) to its HMD code (for example `"AUS"`).

Either form can be passed to [`read_HMD`](@ref).
"""
function get_countries()::Dict{String, String}
  return Dict{String, String}(
    "Australia" => "AUS",
    "Austria" => "AUT",
    "Belarus" => "BLR",
    "Belgium" => "BEL",
    "Bulgaria" => "BGR",
    "Canada" => "CAN",
    "Chile" => "CHL",
    "Croatia" => "HRV",
    "Czechia" => "CZE",
    "Czech Republic" => "CZE",
    "Denmark" => "DNK",
    "Estonia" => "EST",
    "Finland" => "FIN",
    "France" => "FRATNP",
    "France (Civilian)" => "FRACNP",
    "Germany" => "DEUTNP",
    "Germany (East)" => "DEUTE",
    "Germany (West)" => "DEUTW",
    "Greece" => "GRC",
    "Hong Kong" => "HKG",
    "Hungary" => "HUN",
    "Iceland" => "ISL",
    "Ireland" => "IRL",
    "Republic of Ireland" => "IRL",
    "Israel" => "ISR",
    "Italy" => "ITA",
    "Japan" => "JPN",
    "Latvia" => "LVA",
    "Lithuania" => "LTU",
    "Luxembourg" => "LUX",
    "Netherlands" => "NLD",
    "The Netherlands" => "NLD",
    "New Zealand" => "NZL_NP",
    "New Zealand (Maori)" => "NZL_MA",
    "New Zealand (Non-Maori)" => "NZL_NM",
    "Norway" => "NOR",
    "Poland" => "POL",
    "Portugal" => "PRT",
    "Republic of Korea" => "KOR",
    "South Korea" => "KOR",
    "Russia" => "RUS",
    "Slovakia" => "SVK",
    "Slovenia" => "SVN",
    "Spain" => "ESP",
    "Sweden" => "SWE",
    "Switzerland" => "CHE",
    "Taiwan" => "TWN",
    "United Kingdom" => "GBR_NP",
    "U.K." => "GBR_NP",
    "Great Britain" => "GBR_NP",
    "United Kingdom (England and Wales)" => "GBRTENW",
    "United Kingdom (England and Wales Civilian)" => "GBRCENW",
    "United Kingdom (Scotland)" => "GBR_SCO",
    "Scotland" => "GBR_SCO",
    "United Kingdom (Northern Ireland)" => "GBR_NIR",
    "Northern Ireland" => "GBR_NIR",
    "United States of America" => "USA",
    "U.S.A." => "USA",
    "U.S." => "USA",
    "Ukraine" => "UKR")
end

"""
    get_tables()::Dict{String, String}

Return a `Dict` mapping the long-form name of each HMD table (for example
`"Death Rates"`) to its file code (for example `"Mx"`).

Either form can be passed to [`read_HMD`](@ref).
"""
function get_tables()::Dict{String, String}
  return Dict{String, String}(
    "Births" => "Births",
    "Deaths" => "Deaths",
    "Deaths by Lexis Triangle" => "Deaths_lexis",
    "Population size" => "Population",
    "Exposure-to-risk" => "Exposures",
    "Exposure-to-risk by Lexis triangles" => "Exposures_lexis",
    "Death Rates" => "Mx",
    "Life tables: Females" => "fltper",
    "Life tables: Males" => "mltper",
    "Life tables: Total (both sexes)" => "bltper",
    "Life expectancy at birth" => "E0per",
    "Cohort: Exposure-to-risk" => "cExposures",
    "Cohort: Death Rates" => "cMx",
    "Cohort: Life tables: Females" => "fltcoh",
    "Cohort: Life tables: Males" => "mltcoh",
    "Cohort: Life tables: Total (both sexes)" => "bltcoh",
    "Cohort: Life expectancy at birth" => "E0coh")
end

"""
    get_groups()::Vector{String}

Return the valid HMD age-by-period groupings: `"1x1"`, `"1x5"`, `"1x10"`,
`"5x1"`, `"5x5"` and `"5x10"`. The first number is the width of the age
interval and the second the width of the period interval, both in years.
"""
get_groups()::Vector{String} = ["1x1", "1x5", "1x10", "5x1", "5x5", "5x10"]

# Return the code for `input`, accepting either a long-form name (a key of
# `lookup`) or a code (a value of `lookup`). Throws an `ArgumentError` naming
# `listing`, the function that lists valid values, when neither matches.
function resolve_code(input::AbstractString, lookup::Dict{String, String}, what::String, listing::String)::String
  haskey(lookup, input) && return lookup[input]
  input ∈ values(lookup) && return String(input)
  throw(ArgumentError("invalid $what \"$input\": see $listing() for a full list"))
end

resolve_country(country::AbstractString) = resolve_code(country, get_countries(), "country", "get_countries")
resolve_table(tbl::AbstractString) = resolve_code(tbl, get_tables(), "table", "get_tables")

function check_group(grp::AbstractString, valid::Vector{String}, listing::String)
  grp ∈ valid || throw(ArgumentError("invalid group \"$grp\": see $listing() for a full list"))
  return String(grp)
end
