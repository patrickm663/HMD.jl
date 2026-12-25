# HMD.jl

HMD.jl loads data from the [Human Mortality Database](https://www.mortality.org/)
(HMD) and the [Japanese Mortality Database](https://www.ipss.go.jp/p-toukei/JMD/index-en.asp)
(JMD) straight into `DataFrame`s, so that death rates, exposures, population
counts and life tables are a single function call away from a Julia session.

Both databases publish their series as plain-text files with the same layout.
HMD.jl builds the download address from a country (or prefecture), a table and
an age-by-period grouping, fetches the file and parses it, leaving you with a
tidy long-form table of `Year`, `Age` and the female, male and total columns.

## Installation

The package is installed from its repository:

```julia
using Pkg
Pkg.add(url="https://github.com/patrickm663/HMD.jl")
```

HMD.jl needs Julia 1.13 or later.

## Quick start

The HMD asks every user to register (free of charge) at
[mortality.org](https://www.mortality.org/Account/Auth). Put your credentials
in the `HMD_USERNAME` and `HMD_PASSWORD` environment variables, sign in once
and reuse the session:

```julia
using HMD

session = hmd_login()
mx = read_HMD(session, "AUS", "Mx", "1x1")
```

```
11100×5 DataFrame
   Row │ Year   Age    Female    Male      Total
       │ Int64  Int64  Float64   Float64   Float64
───────┼────────────────────────────────────────────
     1 │  1921      0  0.059987  0.076533  0.068444
     2 │  1921      1  0.012064  0.014339  0.013225
     3 │  1921      2  0.005779  0.006047  0.005916
   ⋮   │   ⋮      ⋮       ⋮         ⋮         ⋮
```

Long-form names work as well as codes, so
`read_HMD(session, "Australia", "Death Rates", "1x1")` returns the same table.
[Signing in to the HMD](@ref) explains the options for credentials in more
detail.

The JMD needs no account, so its prefecture-level data can be read directly:

```julia
tokyo = read_JMD("Tokyo", "Life expectancy at birth", "1x1")
```

```
79×4 DataFrame
 Row │ Year   Female   Male     Total
     │ Int64  Float64  Float64  Float64
─────┼──────────────────────────────────
   1 │  1947    58.93    54.47    56.66
   2 │  1948    62.9     58.54    60.71
  ⋮  │   ⋮       ⋮        ⋮        ⋮
```

## Features

- Signs in to the HMD once per session, with credentials taken from
  environment variables, and reports a rejected sign-in or an expired session
  as an [`HMDAuthError`](@ref) with the reason the HMD gives.
- Downloads any HMD table for any country, and any JMD table for All Japan and
  each of the 47 prefectures.
- Accepts long-form names (`"United Kingdom (Scotland)"`, `"Death Rates"`) as
  well as codes (`"GBR_SCO"`, `"Mx"`).
- Caches every download locally, so a table is fetched once and later reads
  need neither a connection nor a sign-in.
- Reads `.txt` files that were downloaded by hand, and can save any table as a
  CSV.
- Reshapes long-form tables into age-by-year matrices with
  [`age_by_year`](@ref).

## Citing the data

Both databases ask that work using their data cite them. See the HMD's
[citation guidelines](https://www.mortality.org/Data/UserAgreement) and the
JMD's [guidelines for quotation](https://www.ipss.go.jp/p-toukei/JMD/citationguidelines-en.html).

## Acknowledgements

The R package [HMDHFDplus](https://github.com/timriffe/HMDHFDplus) was a great
help in working out how to parse user input and the databases' file layouts.
