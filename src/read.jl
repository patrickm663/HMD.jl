# License: MIT
# Reading HMD and JMD tables from the web or from local files

# Keywords shared by every reader that downloads
const DOWNLOAD_KEYWORDS = """
- `missingvalue`: the value for entries the database marks as not available
  (`.`); by default they are `missing`. Pass `0.0` for the behaviour of
  HMD.jl 0.3, or `NaN` to keep the columns of type `Float64`
- `cache`: keep a copy of each downloaded file and reuse it on later calls,
  in this and future sessions (default `true`); see [`hmd_cache_dir`](@ref)
- `refresh`: download the file again even if a cached copy exists, and
  replace that copy (default `false`)
"""

"""
    read_HMD(session::HMDSession, country, tbl, grp; save=false, verbose=false,
             missingvalue=missing, cache=true, refresh=false)::DataFrame

Download an HMD table using a signed-in `session` from [`hmd_login`](@ref).
This is the method to use when downloading several tables, because it signs
in only once.

- `country`: a country name or code, for example `"Australia"` or `"AUS"`;
  see [`get_countries`](@ref)
- `tbl`: a table name or code, for example `"Death Rates"` or `"Mx"`; see
  [`get_tables`](@ref)
- `grp`: an age-by-period grouping such as `"1x1"`; see [`get_groups`](@ref).
  Tables without a grouping (such as `"Births"`) ignore it, except that
  `"Population"` with `"1x5"` gives the five-year age groups.

Keywords:
- `save`: also write the table to `<country>_<table>_<group>.csv` (using the
  codes) in the current directory
- `verbose`: print progress messages
$DOWNLOAD_KEYWORDS
Throws an `ArgumentError` for an invalid country, table or group, an
[`HMDAuthError`](@ref) if the session is no longer signed in, and an
[`HMDRequestError`](@ref) if the file cannot be downloaded.

# Example
```julia
session = hmd_login()  # reads HMD_USERNAME and HMD_PASSWORD
mx = read_HMD(session, "AUS", "Mx", "1x1")
e0 = read_HMD(session, "Australia", "Life expectancy at birth", "1x1")
```
"""
function read_HMD(session::HMDSession, country::AbstractString, tbl::AbstractString, grp::AbstractString;
                  save::Bool=false, verbose::Bool=false, missingvalue::Union{Missing, Real}=missing,
                  cache::Bool=true, refresh::Bool=false)::DataFrame
  url = hmd_url(country, tbl, grp; base_url=session.base_url)
  return read_hmd_url(() -> session, url, country, tbl, grp; save, verbose, missingvalue, cache, refresh)
end

"""
    read_HMD(country, tbl, grp; kwargs...)::DataFrame

Download one table, signing in with the credentials in the `HMD_USERNAME` and
`HMD_PASSWORD` environment variables if the table is not already cached. The
keywords are those of `read_HMD(session, country, tbl, grp)`. To download
several tables, call [`hmd_login`](@ref) once and pass the session instead.
"""
function read_HMD(country::AbstractString, tbl::AbstractString, grp::AbstractString;
                  save::Bool=false, verbose::Bool=false, missingvalue::Union{Missing, Real}=missing,
                  cache::Bool=true, refresh::Bool=false)::DataFrame
  url = hmd_url(country, tbl, grp)  # validates the inputs before any sign-in
  return read_hmd_url(() -> hmd_login(; verbose), url, country, tbl, grp; save, verbose, missingvalue, cache, refresh)
end

"""
    read_HMD(country, tbl, grp, username, password; kwargs...)::DataFrame

Download one table, signing in with `username` (the e-mail address you
registered with) and `password` if the table is not already cached. The
keywords are those of `read_HMD(session, country, tbl, grp)`.

Prefer [`hmd_login`](@ref) with the `HMD_USERNAME` and `HMD_PASSWORD`
environment variables, which keeps the password out of your scripts and REPL
history. This method is kept for backwards compatibility.
"""
function read_HMD(country::AbstractString, tbl::AbstractString, grp::AbstractString,
                  username::AbstractString, password::AbstractString;
                  save::Bool=false, verbose::Bool=false, missingvalue::Union{Missing, Real}=missing,
                  cache::Bool=true, refresh::Bool=false)::DataFrame
  url = hmd_url(country, tbl, grp)  # validates the inputs before any sign-in
  login = () -> hmd_login(username, password; verbose)
  return read_hmd_url(login, url, country, tbl, grp; save, verbose, missingvalue, cache, refresh)
end

# Read the HMD table at `url` from the cache, or download it with a session
# from `login()`, which is therefore only called when a download is needed.
function read_hmd_url(login, url::AbstractString, country::AbstractString, tbl::AbstractString,
                      grp::AbstractString; save::Bool, verbose::Bool, missingvalue::Union{Missing, Real},
                      cache::Bool, refresh::Bool)::DataFrame
  txt = cached_text(url; cache, refresh, verbose) do
    session = login()
    verbose && println("Downloading ", url)
    fetch_text(url; cookiejar=session.cookiejar)
  end
  df = process_raw_txt(txt; missingvalue)
  if save
    save_csv(df, string(resolve_country(country), "_", resolve_table(tbl), "_", grp, ".csv"); verbose)
  end
  return df
end

"""
    read_HMD(file_name; save=false, verbose=false, missingvalue=missing)::DataFrame

Read a `.txt` data file downloaded from the HMD or the JMD and saved locally.

Keywords:
- `save`: also write the table next to the input, with a `.csv` extension
- `verbose`: print a message when the CSV is written
- `missingvalue`: the value for entries the file marks as not available
  (`.`); by default they are `missing`. Pass `0.0` for the behaviour of
  HMD.jl 0.3, or `NaN` to keep the columns of type `Float64`

# Example
```julia
births = read_HMD("Births.txt")
```
"""
function read_HMD(file_name::AbstractString; save::Bool=false, verbose::Bool=false,
                  missingvalue::Union{Missing, Real}=missing)::DataFrame
  endswith(lowercase(file_name), ".txt") || throw(ArgumentError("expected a .txt file from the HMD or JMD, got \"$file_name\""))
  isfile(file_name) || throw(ArgumentError("file not found: \"$file_name\""))
  df = process_raw_txt(read(file_name, String); missingvalue)
  save && save_csv(df, first(splitext(file_name)) * ".csv"; verbose)
  return df
end

"""
    read_JMD(prefecture, tbl, grp; save=false, verbose=false,
             missingvalue=missing, cache=true, refresh=false)::DataFrame

Download a table from the Japanese Mortality Database. The JMD is free to use
and needs no account; please cite it as its
[guidelines](https://www.ipss.go.jp/p-toukei/JMD/citationguidelines-en.html)
ask.

- `prefecture`: a name (`"Tokyo"`, or `"All Japan"`), a two-digit code
  (`"13"`) or an integer (`13`); see [`get_prefectures`](@ref)
- `tbl`: a table name or code, for example `"Death Rates"` or `"Mx"`; see
  [`get_jmd_tables`](@ref)
- `grp`: an age-by-period grouping such as `"1x1"`; see
  [`get_jmd_groups`](@ref)

Keywords:
- `save`: also write the table to `JMD_<prefecture>_<table>_<group>.csv`
  (using the codes) in the current directory
- `verbose`: print progress messages
$DOWNLOAD_KEYWORDS
Throws an `ArgumentError` for invalid inputs and an [`HMDRequestError`](@ref)
if the file cannot be downloaded.

# Example
```julia
tokyo = read_JMD("Tokyo", "Mx", "1x1")
japan = read_JMD(0, "Life expectancy at birth", "1x1")
```
"""
function read_JMD(prefecture::Union{AbstractString, Integer}, tbl::AbstractString, grp::AbstractString;
                  save::Bool=false, verbose::Bool=false, missingvalue::Union{Missing, Real}=missing,
                  cache::Bool=true, refresh::Bool=false)::DataFrame
  url = jmd_url(prefecture, tbl, grp)
  txt = cached_text(url; cache, refresh, verbose) do
    verbose && println("Downloading ", url)
    fetch_text(url)
  end
  df = process_raw_txt(txt; missingvalue)
  if save
    save_csv(df, string("JMD_", resolve_prefecture(prefecture), "_", resolve_jmd_table(tbl), "_", grp, ".csv"); verbose)
  end
  return df
end

function save_csv(df::DataFrame, file_path::AbstractString; verbose::Bool=false)
  CSV.write(file_path, df)
  verbose && println("File saved as: ", file_path)
  return file_path
end
