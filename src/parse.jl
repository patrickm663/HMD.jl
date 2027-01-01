# License: MIT
# Parsing of the whitespace-delimited text files published by the HMD and JMD

# Convert the text of an HMD or JMD `STATS` file into a `DataFrame`. The title
# lines above the header (which starts with "Year") are dropped and the open
# age group "110+" becomes 110. Values the databases mark as not available
# (".") are `missing`, unless `missingvalue` gives a value to use instead.
#
# CSV.jl splits on runs of spaces itself (`ignorerepeated`), so the text is
# copied only once, to drop the '+' signs; this is several times faster than
# rewriting the text into comma-separated form first.
function process_raw_txt(table_txt::AbstractString; missingvalue::Union{Missing, Real}=missing)::DataFrame
  header = findfirst("Year", table_txt)
  header === nothing && throw(ArgumentError("not an HMD/JMD data file: no header row starting with \"Year\" was found"))
  header_line = count(==('\n'), SubString(table_txt, 1, first(header))) + 1

  df = CSV.read(strip_plus(table_txt), DataFrame; header=header_line, delim=' ',
                ignorerepeated=true, missingstring=".", stringtype=String)
  if !ismissing(missingvalue)
    for name in names(df)
      df[!, name] = fill_missing(df[!, name], missingvalue)
    end
  end
  return df
end

# The bytes of `txt` without '+' characters, as in the open age group "110+"
function strip_plus(txt::AbstractString)::Vector{UInt8}
  src = codeunits(txt)
  buf = Vector{UInt8}(undef, length(src))
  n = 0
  @inbounds for b in src
    b == UInt8('+') && continue
    n += 1
    buf[n] = b
  end
  return resize!(buf, n)
end

# Replace the values marked "." (not available) by `value`. A numeric column
# takes the type that holds both its values and `value`, so `value = 0.0`
# turns an integer column into Float64. Dispatching on the element type keeps
# each conversion loop type-stable.
function fill_missing(col::AbstractVector, value::Real)
  Missing <: eltype(col) || return col
  return fill_missing(col, nonmissingtype(eltype(col)), value)
end

function fill_missing(col::AbstractVector, ::Type{T}, value::Real) where {T <: Real}
  S = promote_type(T, typeof(value))
  return S[ismissing(x) ? S(value) : S(x) for x in col]
end
fill_missing(col::AbstractVector, ::Type{<:AbstractString}, value::Real) =
  String[ismissing(x) ? string(value) : String(x) for x in col]
fill_missing(col::AbstractVector, ::Type{Union{}}, value::Real) = fill(value, length(col))  # every value was "."
fill_missing(col::AbstractVector, ::Type, ::Real) = col
