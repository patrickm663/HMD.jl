# Japanese Mortality Database

The [Japanese Mortality Database](https://www.ipss.go.jp/p-toukei/JMD/index-en.asp)
(JMD), maintained by Japan's National Institute of Population and Social
Security Research, applies the HMD's methods to Japan as a whole and to each of
its 47 prefectures. Its files share the HMD's layout, so they come back from
HMD.jl in exactly the same shape.

The JMD is free to use and needs no account, so [`read_JMD`](@ref) has no
sign-in step. Its terms of use ask that any published work cite the database;
see the [guidelines for quotation](https://www.ipss.go.jp/p-toukei/JMD/citationguidelines-en.html).

## Reading a table

```julia
using HMD

tokyo = read_JMD("Tokyo", "Mx", "1x1")
```

The first argument is the region. It may be given as a name, a two-digit code
or an integer, so `"Tokyo"`, `"13"` and `13` all refer to the same prefecture.
Japan as a whole is `"All Japan"` (or `"Japan"`, `"00"` or `0`):

```julia
japan_e0 = read_JMD(0, "Life expectancy at birth", "1x1")
okinawa_lt = read_JMD("Okinawa", "Life tables: Total (both sexes)", "5x5")
```

[`get_prefectures`](@ref) lists every region and its code.

## Tables and groupings

The JMD publishes the HMD's period tables: births, deaths, population,
exposures, death rates, the three period life tables and period life
expectancy at birth ([`get_jmd_tables`](@ref)). It publishes no cohort tables
and no exposures by Lexis triangle. Deaths by Lexis triangle are available for
All Japan only; the prefecture pages link to the file, but the JMD does not
serve it, and [`read_JMD`](@ref) reports this as an [`HMDRequestError`](@ref).

Alongside the six HMD groupings, the JMD offers two of its own for the
prefectures, `"1x5c"` and `"5x5c"` ([`get_jmd_groups`](@ref)). These use
five-year periods centred on Japan's census years (1948--1952, 1953--1957, and
so on) rather than the usual 1950--1954 blocks, which suits analyses tied to
census populations. They are not published for All Japan.

```julia
read_JMD("Hokkaido", "Mx", "1x5c")   # periods 1947-1947, 1948-1952, ...
read_JMD("Hokkaido", "Mx", "1x5")    # periods 1947-1949, 1950-1954, ...
```

## Caching

The JMD's server does not compress its files and can take several seconds to
send one, so the local cache described in [Caching downloads](@ref) is
especially useful here: each table is downloaded once and then read from disk.
Pass `refresh=true` to fetch a table again after a JMD update.

## Saving and local files

As with the HMD, `save=true` writes the table to a CSV in the current
directory, named after the codes (for example `JMD_13_Mx_1x1.csv`). JMD files
that were downloaded by hand can be read with [`read_HMD`](@ref), which
understands both databases' files.
