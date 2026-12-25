# License: MIT
# Parsing of the whitespace-delimited text files published by the HMD and JMD

# Convert the text of an HMD or JMD `STATS` file into a `DataFrame`. The title
# lines above the header (which starts with "Year") are dropped, the open age
# group "110+" becomes 110 and missing values written as "." become 0.0.
#
# CSV.jl splits on runs of spaces itself (`ignorerepeated`), so the text is
# copied only once, to drop the '+' signs; this is several times faster than
# rewriting the text into comma-separated form first.
function process_raw_txt(table_txt::AbstractString)::DataFrame
  header = findfirst("Year", table_txt)
  header === nothing && throw(ArgumentError("not an HMD/JMD data file: no header row starting with \"Year\" was found"))
  header_line = count(==('\n'), SubString(table_txt, 1, first(header))) + 1

  df = CSV.read(strip_plus(table_txt), DataFrame; header=header_line, delim=' ',
                ignorerepeated=true, missingstring=".", stringtype=String)
  for name in names(df)
    df[!, name] = zero_missing(df[!, name])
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

# Replace the values marked "." (not available) by zero. A numeric column with
# such values becomes Float64, as when the files were read with "." as "0.0".
# Dispatching on the column type keeps each conversion loop type-stable.
function zero_missing(col::AbstractVector)
  Missing <: eltype(col) || return col
  return fill_missing(col, nonmissingtype(eltype(col)))
end

fill_missing(col::AbstractVector, ::Type{<:Real}) = Float64[ismissing(x) ? 0.0 : Float64(x) for x in col]
fill_missing(col::AbstractVector, ::Type{<:AbstractString}) = String[ismissing(x) ? "0.0" : String(x) for x in col]
fill_missing(col::AbstractVector, ::Type{Union{}}) = fill(0.0, length(col))  # every value was "."
fill_missing(col::AbstractVector, ::Type) = col
