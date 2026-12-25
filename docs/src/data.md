# Working with the data

## The shape of a table

Every table comes back in long form: one row per year (and, for most tables,
per age), with separate `Female`, `Male` and `Total` columns. Life tables have
one column per life-table function (`mx`, `qx`, `ax`, `lx`, `dx`, `Lx`, `Tx`
and `ex`) instead.

A few conventions are applied while parsing:

- The open age group, written `110+` in the source files, becomes the integer
  `110`.
- Values the databases mark as not available (`.`) are `missing`. They
  appear, for example, where a death rate cannot be computed because the
  exposure is zero, so they are genuinely unknown rather than zero. Pass
  `missingvalue` to any of the readers to fill them instead:
  `missingvalue=0.0` reproduces the behaviour of HMD.jl 0.3, and
  `missingvalue=NaN` keeps the rate columns of type `Float64`.
- Columns that hold ranges, such as the periods of a `1x5` table
  (`"1921-1924"`) or the age groups of a `5x1` table (`"1-4"`), are kept as
  `String`s.

## Caching downloads

Every file that [`read_HMD`](@ref) or [`read_JMD`](@ref) downloads is kept in
a local cache, and later reads of the same table, in this session or a future
one, use that copy instead of downloading it again. A cached HMD table needs
no sign-in at all, and a JMD table, whose server can take several seconds per
file, comes back at once.

The cache holds the files as they were downloaded, so options such as
`missingvalue` still apply to cached tables. Two keywords control it:

```julia
read_HMD(session, "AUS", "Mx", "1x1"; refresh=true)  # download again and update the cache
read_HMD(session, "AUS", "Mx", "1x1"; cache=false)   # neither read nor write the cache
```

The databases revise their series from time to time, so refresh a table, or
empty the whole cache with [`clear_hmd_cache`](@ref), when you need the
latest release. [`hmd_cache_dir`](@ref) gives the cache's location: a Julia
scratch space that `Pkg.gc()` removes once HMD.jl is uninstalled, or the
folder named by the `HMD_CACHE_DIR` environment variable.

## Saving a CSV

Pass `save=true` to write the table to a CSV as well as returning it. The file
is written to the current directory and named after the codes, for example
`AUS_Mx_1x1.csv`:

```julia
mx = read_HMD(session, "Australia", "Death Rates", "1x1"; save=true, verbose=true)
```

## Reading files downloaded by hand

Text files downloaded from either database can be read without a connection.
With `save=true` the CSV is written next to the input file:

```julia
births = read_HMD("Births.txt")
births = read_HMD("Births.txt"; save=true)  # also writes Births.csv
```

## Age-by-year matrices

Many mortality models work with a matrix of ages by years. [`age_by_year`](@ref)
reshapes a long-form table into that layout for one column:

```julia
julia> age_by_year(mx, :Total)
111×101 DataFrame
 Row │ Age    1921      1922      1923      ⋯
     │ Int64  Float64?  Float64?  Float64?  ⋯
─────┼──────────────────────────────────────
   1 │     0  0.068444  0.054918  0.062651  ⋯
   2 │     1  0.013225  0.009842  0.011239  ⋯
  ⋮  │   ⋮       ⋮         ⋮         ⋮      ⋱
```

Before HMD.jl 0.4 this function was called `transform`, which clashed with
`DataFrames.transform` whenever both packages were loaded. `HMD.transform`
still works for existing code, but it is deprecated and no longer exported.
