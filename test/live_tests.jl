# Tests against the live websites. They are skipped unless HMD_LIVE_TESTS=true.
# The HMD test also needs HMD_USERNAME and HMD_PASSWORD; run it with
#
#   HMD_LIVE_TESTS=true HMD_USERNAME=... HMD_PASSWORD=... julia --project -e 'using Pkg; Pkg.test()'

@testitem "Live: JMD download" tags=[:live] begin
  using DataFrames
  if get(ENV, "HMD_LIVE_TESTS", "") == "true"
    df = read_JMD("Tokyo", "Mx", "1x1"; cache=false)
    @test names(df) == ["Year", "Age", "Female", "Male", "Total"]
    @test df[1, :Year] == 1947
    @test_throws HMDRequestError read_JMD("Tokyo", "Deaths_lexis", "1x1"; cache=false)  # listed but not published
  else
    @test_skip "set HMD_LIVE_TESTS=true to run"
  end
end

@testitem "Live: HMD sign-in and download" tags=[:live] begin
  using DataFrames
  live = get(ENV, "HMD_LIVE_TESTS", "") == "true"
  if live && !isempty(get(ENV, "HMD_USERNAME", "")) && !isempty(get(ENV, "HMD_PASSWORD", ""))
    session = hmd_login()
    df = read_HMD(session, "AUS", "Mx", "1x1"; cache=false)
    @test names(df) == ["Year", "Age", "Female", "Male", "Total"]
    @test nrow(read_HMD(session, "AUS", "E0per", "1x5"; cache=false)) > 0
    @test nrow(read_HMD(session, "Australia", "Life tables: Females", "5x1"; cache=false)) > 0
  else
    @test_skip "set HMD_LIVE_TESTS=true, HMD_USERNAME and HMD_PASSWORD to run"
  end
end
