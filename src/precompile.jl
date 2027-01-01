# License: MIT
# Precompilation workload: parse, reshape and save small samples of each kind
# of file during precompilation, so that the first call in a session does not
# have to compile the CSV.jl and DataFrames.jl code paths. It runs offline.

# Sign in and download from a loopback server that mimics the HMD, so that
# the HTTP client code is compiled too. This never touches the network, and
# is skipped quietly wherever a local server cannot be started.
function precompile_requests(data::String)
  handler = function (req)
    if req.method == "GET" && startswith(req.target, "/Account/Login")
      return HTTP.Response(200, """<input name="__RequestVerificationToken" type="hidden" value="t" />""")
    elseif req.method == "POST"
      return HTTP.Response(302, ["Location" => "/", "Set-Cookie" => "auth=1; Path=/"], "")
    else
      return HTTP.Response(200, data)
    end
  end
  server = try
    HTTP.serve!(handler, "127.0.0.1", 0)
  catch
    return nothing
  end
  try
    base_url = string("http://127.0.0.1:", HTTP.port(server))
    mktempdir() do dir
      withenv("HMD_CACHE_DIR" => dir) do
        session = hmd_login("user@example.com", "password"; base_url)
        read_HMD(session, "AUS", "Mx", "1x1")  # downloaded and cached
        read_HMD(session, "AUS", "Mx", "1x1")  # read from the cache
        process_raw_txt(fetch_text(string(base_url, "/JMD/13/STATS/Mx_1x1.txt")))
      end
    end
  catch
    # a failed warm-up only costs compile time later
  finally
    HTTP.forceclose(server)
  end
  return nothing
end

@setup_workload begin
  # One sample per pattern of column types found in the HMD and JMD files
  samples = [
    # 1x1 rates: integer years and ages, an open age group, "." values
    """
    Country, Death rates (period 1x1)   Last modified: 01 Jan 2026

      Year          Age             Female            Male           Total
      1921           0             0.105821        0.138250        0.122259
      1921         110+            0.500000            .           0.500000
    """,
    # 1x5 rates: periods such as "1921-1924" are strings
    """
    Country, Death rates (period 1x5)   Last modified: 01 Jan 2026

        Year          Age             Female            Male           Total
     1921-1924         0             0.090000        0.110000        0.100000
     1921-1924       110+            0.600000        0.700000        0.650000
    """,
    # 5x1 life table: age groups are strings, counts are integers
    """
    Country, Life tables (period 5x1), Total   Last modified: 01 Jan 2026

      Year          Age         mx       qx    ax      lx      dx      Lx       Tx     ex
      1921            0    0.06103  0.05824  0.22  100000    5824   95434  5665823  56.66
      1921          1-4    0.00800  0.03150  1.50   94176    2967  370000  5570389  59.15
      1921         110+    0.63922  1.00000  1.56       1       1       2        2   1.56
    """,
    # Lexis triangles: a cohort column with "." for the open age group
    """
    Country, Deaths (Lexis triangle)   Last modified: 01 Jan 2026

      Year   Age   Cohort    Female        Male       Total
      1921     0     1921  22154.10    27549.90    49704.00
      1921   110+       .      9.13        0.68        9.81
    """,
    # Births: integers only, with Windows line endings as in the JMD
    replace("""
    Country, Births (1 year)   Last modified: 01 Jan 2026

    Year      Female      Male     Total
    1921       23262     24464     47726
    1922       23806     25102     48908
    """, "\n" => "\r\n"),
  ]

  @compile_workload begin
    for txt in samples
      process_raw_txt(txt; missingvalue=0.0)
      df = process_raw_txt(txt)
      "Total" ∈ names(df) && "Age" ∈ names(df) && age_by_year(df, :Total)
    end
    hmd_url("Australia", "Death Rates", "1x1")
    hmd_url("AUS", "Population", "1x5")
    jmd_url("Tokyo", "Mx", "1x5c")
    jmd_url(0, "E0per", "1x1")
    mktempdir() do dir
      file = joinpath(dir, "Births.txt")
      write(file, samples[end])
      read_HMD(file; save=true)
    end
    precompile_requests(samples[1])
  end
end
