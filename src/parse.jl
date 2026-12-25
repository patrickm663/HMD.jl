# License: MIT
# Parsing of the whitespace-delimited text files published by the HMD and JMD

# Convert the text of an HMD or JMD `STATS` file into a `DataFrame`. The title
# lines above the header (which starts with "Year") are dropped, the open age
# group "110+" becomes 110 and missing values written as "." become 0.0.
function process_raw_txt(table_txt::AbstractString)::DataFrame
  header = findfirst("Year", table_txt)
  header === nothing && throw(ArgumentError("not an HMD/JMD data file: no header row starting with \"Year\" was found"))
  table_csv = String(table_txt[first(header):end])

  # Collapse runs of spaces into commas and drop the comma left at line starts
  table_csv = replace(table_csv, "\r\n" => "\n")
  table_csv = replace(table_csv, r"[ ]+" => ",")
  table_csv = replace(table_csv, r"\n," => "\n")
  # Remove '+' from the open age group, e.g. '110+'
  table_csv = replace(table_csv, "+" => "")
  # Set '.' (not available) to 0 -- covers edge cases
  table_csv = replace(table_csv, ",.," => ",0.0,")
  table_csv = replace(table_csv, ",.\n" => ",0.0\n")
  table_csv = replace(table_csv, "0.0,.,0.0\n" => "0.0,0.0,0.0\n")

  return CSV.read(IOBuffer(table_csv), DataFrame; stringtype=String)
end
