# HMD.jl
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Documentation](https://github.com/patrickm663/HMD.jl/actions/workflows/documentation.yml/badge.svg)](https://github.com/patrickm663/HMD.jl/actions/workflows/documentation.yml)
[![Tests](https://github.com/patrickm663/HMD.jl/actions/workflows/tests.yml/badge.svg)](https://github.com/patrickm663/HMD.jl/actions/workflows/tests.yml)
[![Dev](https://img.shields.io/badge/docs-dev-blue.svg)](https://patrickm663.github.io/HMD.jl/dev/)
[![codecov](https://codecov.io/gh/patrickm663/HMD.jl/graph/badge.svg?token=CXYVX2GRUF)](https://codecov.io/gh/patrickm663/HMD.jl)
[![Aqua QA](https://raw.githubusercontent.com/JuliaTesting/Aqua.jl/master/badge.svg)](https://github.com/JuliaTesting/Aqua.jl)

Makes it easy to get data from the [Human Mortality Database (HMD)](https://www.mortality.org/)
and the [Japanese Mortality Database (JMD)](https://www.ipss.go.jp/p-toukei/JMD/index-en.asp)
into Julia!

The full documentation, including a guide to signing in and the list of
countries, prefectures, tables and groupings, is at
**[patrickm663.github.io/HMD.jl](https://patrickm663.github.io/HMD.jl/dev/)**.

## Installation

HMD.jl needs Julia 1.13 or later and can be installed from the repository:

```julia
julia> using Pkg
julia> Pkg.add(url="https://github.com/patrickm663/HMD.jl")
```

## Human Mortality Database

The HMD is free, but requires an [account](https://www.mortality.org/Account/Auth).
Put your credentials in the `HMD_USERNAME` and `HMD_PASSWORD` environment
variables so that they stay out of your scripts, then sign in once and reuse
the session for as many downloads as you need:

```julia
julia> using HMD
julia> session = hmd_login()
HMDSession("you@example.com")

julia> mx = read_HMD(session, "AUS", "Mx", "1x1")
11100×5 DataFrame
   Row │ Year   Age    Female    Male      Total
       │ Int64  Int64  Float64   Float64   Float64
───────┼────────────────────────────────────────────
     1 │  1921      0  0.059987  0.076533  0.068444
     2 │  1921      1  0.012064  0.014339  0.013225
     3 │  1921      2  0.005779  0.006047  0.005916
     4 │  1921      3  0.002889  0.004197  0.003554
     5 │  1921      4  0.003254  0.003254  0.003254
...
```

Long-form names work too:

```julia
julia> lexis = read_HMD(session, "United Kingdom (England and Wales)", "Deaths by Lexis Triangle", "1x1")
40001×6 DataFrame
   Row │ Year   Age    Cohort   Female    Male      Total
       │ Int64  Int64  Float64  Float64   Float64   Float64
───────┼─────────────────────────────────────────────────────
     1 │  1841      0   1841.0  22154.1   27549.9   49704.0
     2 │  1841      0   1840.0  10645.9   13975.1   24621.0
...
```

A rejected sign-in raises an `HMDAuthError` with the HMD's reason (for example
*"The email address or password is incorrect"*), and so does a download with a
session that has expired. The original one-call form,
`read_HMD(country, table, group, username, password)`, still works.

## Japanese Mortality Database

The JMD covers Japan as a whole and each of its 47 prefectures, and needs no
account:

```julia
julia> tokyo = read_JMD("Tokyo", "Life expectancy at birth", "1x1")
79×4 DataFrame
 Row │ Year   Female   Male     Total
     │ Int64  Float64  Float64  Float64
─────┼──────────────────────────────────
   1 │  1947    58.93    54.47    56.66
   2 │  1948    62.9     58.54    60.71
...
```

Prefectures can be given by name, code or number (`"Tokyo"`, `"13"` or `13`),
and All Japan is `"All Japan"` or `0`.

## Caching

Downloads are cached locally, so reading a table again, even in a later
session, needs neither a connection nor a sign-in. Pass `refresh=true` to
download a table again, or call `clear_hmd_cache()` to empty the cache.

## Working with the data

Long-form tables can be reshaped into age-by-year matrices:

```julia
julia> age_by_year(mx, :Total)
111×101 DataFrame
 Row │ Age    1921      1922      1923      1924      ⋯
     │ Int64  Float64?  Float64?  Float64?  Float64?  ⋯
─────┼────────────────────────────────────────────────
   1 │     0  0.068444  0.054918  0.062651  0.059428  ⋯
   2 │     1  0.013225  0.009842  0.011239  0.011047  ⋯
...
```

Text files downloaded by hand from either database can be read locally, and any
table can be saved as a CSV with `save=true`:

```julia
julia> births = read_HMD("Births.txt"; save=true)  # also writes Births.csv
```

## Development

Run the tests with `julia --project -e 'using Pkg; Pkg.test()'`. The tests use
saved files and a local mock of the HMD sign-in, so they need neither a network
connection nor an account. Tests against the live websites run only when
`HMD_LIVE_TESTS=true` is set; otherwise they are skipped and reported as
broken. With live tests on, the HMD tests need `HMD_USERNAME` and
`HMD_PASSWORD` and fail if either is missing. They also check that the HMD
rejects a made-up account, so no real account is put at risk of a lockout.
In bash or zsh, the password can be entered without echoing it:

```bash
printf 'Email: '; read -r HMD_USERNAME
printf 'Password: '; stty -echo; read -r HMD_PASSWORD; stty echo; echo
export HMD_USERNAME HMD_PASSWORD
HMD_LIVE_TESTS=true julia --project -e 'using Pkg; Pkg.test()'
```

To build the documentation locally:

```bash
julia --project=docs -e 'using Pkg; Pkg.instantiate(); include("docs/make.jl")'
```

## Citing the data

Both databases ask that work using their data cite them; see the HMD's
[user agreement](https://www.mortality.org/Data/UserAgreement) and the JMD's
[guidelines for quotation](https://www.ipss.go.jp/p-toukei/JMD/citationguidelines-en.html).

## Acknowledgements

The R package [HMDHFDplus](https://github.com/timriffe/HMDHFDplus) was a big
help in working out how to parse user input correctly.

## Roadmap

- [ ] Make tables compatible with [MortalityTables.jl](https://github.com/JuliaActuary/MortalityTables.jl)

## License

MIT licensed.
