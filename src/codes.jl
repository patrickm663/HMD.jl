# License: MIT
# Valid countries, prefectures, tables and groupings, and helpers to resolve
# long-form names into the codes used in download URLs.

const COUNTRIES = Dict{String, String}(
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

"""
    get_countries()::Dict{String, String}

Return a `Dict` mapping the long-form name of each HMD country or territory
(for example `"Australia"`) to its HMD code (for example `"AUS"`).

Either form can be passed to [`read_HMD`](@ref).
"""
get_countries()::Dict{String, String} = copy(COUNTRIES)

const TABLES = Dict{String, String}(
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

"""
    get_tables()::Dict{String, String}

Return a `Dict` mapping the long-form name of each HMD table (for example
`"Death Rates"`) to its file code (for example `"Mx"`).

Either form can be passed to [`read_HMD`](@ref). The Japanese Mortality
Database publishes the period tables only; see [`get_jmd_tables`](@ref).
"""
get_tables()::Dict{String, String} = copy(TABLES)

const GROUPS = ["1x1", "1x5", "1x10", "5x1", "5x5", "5x10"]

"""
    get_groups()::Vector{String}

Return the valid HMD age-by-period groupings: `"1x1"`, `"1x5"`, `"1x10"`,
`"5x1"`, `"5x5"` and `"5x10"`. The first number is the width of the age
interval and the second the width of the period interval, both in years.
"""
get_groups()::Vector{String} = copy(GROUPS)

const PREFECTURE_NAMES = ["All Japan", "Hokkaido", "Aomori", "Iwate", "Miyagi", "Akita",
           "Yamagata", "Fukushima", "Ibaraki", "Tochigi", "Gunma", "Saitama",
           "Chiba", "Tokyo", "Kanagawa", "Niigata", "Toyama", "Ishikawa",
           "Fukui", "Yamanashi", "Nagano", "Gifu", "Shizuoka", "Aichi", "Mie",
           "Shiga", "Kyoto", "Osaka", "Hyogo", "Nara", "Wakayama", "Tottori",
           "Shimane", "Okayama", "Hiroshima", "Yamaguchi", "Tokushima",
           "Kagawa", "Ehime", "Kochi", "Fukuoka", "Saga", "Nagasaki",
           "Kumamoto", "Oita", "Miyazaki", "Kagoshima", "Okinawa"]
const PREFECTURES = Dict{String, String}(
  "Japan" => "00",
  (name => lpad(i - 1, 2, '0') for (i, name) in enumerate(PREFECTURE_NAMES))...)

"""
    get_prefectures()::Dict{String, String}

Return a `Dict` mapping each region of the Japanese Mortality Database to its
two-digit code: `"All Japan"` (also `"Japan"`) is `"00"`, and the 47
prefectures run from `"Hokkaido" => "01"` to `"Okinawa" => "47"`.

A name, a two-digit code or an integer can be passed to [`read_JMD`](@ref).
"""
get_prefectures()::Dict{String, String} = copy(PREFECTURES)

const JMD_TABLES = filter(kv -> last(kv) ∈ ("Births", "Deaths", "Deaths_lexis", "Population", "Exposures",
                                              "Mx", "fltper", "mltper", "bltper", "E0per"), TABLES)

"""
    get_jmd_tables()::Dict{String, String}

Return the subset of [`get_tables`](@ref) published by the Japanese Mortality
Database: births, deaths, population, exposures, death rates, period life
tables and period life expectancy at birth. The JMD publishes no cohort tables
and no exposures by Lexis triangle.
"""
get_jmd_tables()::Dict{String, String} = copy(JMD_TABLES)

const JMD_GROUPS = [GROUPS; "1x5c"; "5x5c"]

"""
    get_jmd_groups()::Vector{String}

Return the groupings published by the Japanese Mortality Database: those of
[`get_groups`](@ref) plus `"1x5c"` and `"5x5c"`. The `c` groupings use
five-year periods centred on census years (1948--1952, 1953--1957, ...) and are
published for the 47 prefectures but not for All Japan.
"""
get_jmd_groups()::Vector{String} = copy(JMD_GROUPS)

const COUNTRY_CODES = Set(values(COUNTRIES))
const TABLE_CODES = Set(values(TABLES))
const JMD_TABLE_CODES = Set(values(JMD_TABLES))
const PREFECTURE_CODES = Set(values(PREFECTURES))

# Return the code for `input`, accepting either a long-form name (a key of
# `lookup`) or a code (a value of `lookup`). Throws an `ArgumentError` naming
# `listing`, the function that lists valid values, when neither matches.
function resolve_code(input::AbstractString, lookup::Dict{String, String}, codes::Set{String},
                      what::String, listing::String)::String
  code = get(lookup, input, nothing)
  code === nothing || return code
  input ∈ codes && return String(input)
  throw(ArgumentError("invalid $what \"$input\": see $listing() for a full list"))
end

resolve_country(country::AbstractString) = resolve_code(country, COUNTRIES, COUNTRY_CODES, "country", "get_countries")
resolve_table(tbl::AbstractString) = resolve_code(tbl, TABLES, TABLE_CODES, "table", "get_tables")
resolve_jmd_table(tbl::AbstractString) = resolve_code(tbl, JMD_TABLES, JMD_TABLE_CODES, "JMD table", "get_jmd_tables")
resolve_prefecture(pref::AbstractString) = resolve_code(pref, PREFECTURES, PREFECTURE_CODES, "prefecture", "get_prefectures")
function resolve_prefecture(pref::Integer)
  0 <= pref <= 47 || throw(ArgumentError("invalid prefecture code $pref: codes run from 0 (All Japan) to 47 (Okinawa)"))
  return lpad(pref, 2, '0')
end

function check_group(grp::AbstractString, valid::Vector{String}, listing::String)
  grp ∈ valid || throw(ArgumentError("invalid group \"$grp\": see $listing() for a full list"))
  return String(grp)
end
