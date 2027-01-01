# License: MIT
# Reshaping of long-form tables

"""
    age_by_year(df::DataFrame, col::Symbol)::DataFrame

Reshape a long-form table with `Year` and `Age` columns into an age-by-year
`DataFrame` holding column `col` (for example `:Total`): one row per age and
one column per year.

Throws an `ArgumentError` if `df` lacks `Year` or `Age` columns, or if `col`
is not one of its other columns.

# Example
```julia
mx = read_HMD(session, "AUS", "Mx", "1x1")
age_by_year(mx, :Total)  # 111 ages × (1 + number of years) columns
```

!!! compat "HMD.jl 0.4"
    This function was called `transform` before HMD.jl 0.4, a name that
    clashed with `DataFrames.transform`. `HMD.transform` still works but is
    deprecated and no longer exported.
"""
function age_by_year(df::DataFrame, col::Symbol)::DataFrame
  if !("Year" ∈ names(df) && "Age" ∈ names(df))
    throw(ArgumentError("age_by_year needs a table with Year and Age columns"))
  end
  valid = filter(x -> x ∉ ("Year", "Age"), names(df))
  if String(col) ∉ valid
    throw(ArgumentError("invalid column :$col: valid columns are $(join(valid, ", "))"))
  end
  return unstack(select(df, [:Year, :Age, col]), :Year, col)
end

# The pre-0.4 name, kept for existing code but not exported
Base.@deprecate transform(df::DataFrame, col::Symbol) age_by_year(df, col) false
