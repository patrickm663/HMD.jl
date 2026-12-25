# Countries, tables and groups

These lists are generated from the package itself, so they always match what
[`read_HMD`](@ref) and [`read_JMD`](@ref) accept. Either column can be passed
to the functions.

## HMD countries and territories

```@eval
using HMD, Markdown
rows = ["| Name | Code |", "|:-----|:-----|"]
append!(rows, ["| $k | `$v` |" for (k, v) in sort(collect(get_countries()))])
Markdown.parse(join(rows, "\n"))
```

## JMD prefectures

```@eval
using HMD, Markdown
rows = ["| Name | Code |", "|:-----|:-----|"]
append!(rows, ["| $k | `$v` |" for (k, v) in sort(collect(get_prefectures()); by=kv -> (last(kv), first(kv)))])
Markdown.parse(join(rows, "\n"))
```

## Tables

```@eval
using HMD, Markdown
jmd = Set(values(get_jmd_tables()))
rows = ["| Name | Code | In the JMD |", "|:-----|:-----|:-----------|"]
append!(rows, ["| $k | `$v` | $(v in jmd ? "yes" : "no") |" for (k, v) in sort(collect(get_tables()); by=last)])
Markdown.parse(join(rows, "\n"))
```

## Groupings

A grouping such as `"5x10"` gives the width of the age interval and then the
width of the period interval, both in years. The HMD and the JMD both publish:

```@eval
using HMD, Markdown
Markdown.parse(join(["- `$g`" for g in get_groups()], "\n"))
```

For the prefectures, the JMD also publishes `"1x5c"` and `"5x5c"`, whose
five-year periods are centred on census years; see
[Japanese Mortality Database](@ref).

Tables without an age-by-period structure (births, the Lexis-triangle tables
and the population counts) ignore the grouping, except that `"Population"`
with `"1x5"` returns the five-year age groups. Not every table is published at
every grouping; a combination that does not exist raises an
[`HMDRequestError`](@ref).
