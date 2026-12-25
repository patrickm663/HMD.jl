# License: MIT
# Reshaping of long-form tables

"""
    transform(df::DataFrame, col::Symbol)::DataFrame

Reshape a long-form table with `Year` and `Age` columns into an age-by-year
`DataFrame` holding column `col` (for example `:Total`): one row per age and
one column per year.

Throws an `ArgumentError` if `df` lacks `Year` or `Age` columns, or if `col`
is not one of its other columns.

!!! note
    DataFrames.jl also exports a function called `transform`. If both
    packages are loaded with `using`, call this one as `HMD.transform`.
"""
function transform(df::DataFrame, col::Symbol)::DataFrame
  if !("Year" ∈ names(df) && "Age" ∈ names(df))
    throw(ArgumentError("transform needs a table with Year and Age columns"))
  end
  valid = filter(x -> x ∉ ("Year", "Age"), names(df))
  if String(col) ∉ valid
    throw(ArgumentError("invalid column :$col: valid columns are $(join(valid, ", "))"))
  end
  return unstack(select(df, [:Year, :Age, col]), :Year, col)
end
