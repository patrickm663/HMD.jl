# Tests against the live websites. They are skipped unless HMD_LIVE_TESTS=true,
# in which case the HMD tests also need HMD_USERNAME and HMD_PASSWORD and fail,
# rather than skip, if those are not set. In bash or zsh:
#
#   printf 'Email: '; read -r HMD_USERNAME
#   printf 'Password: '; stty -echo; read -r HMD_PASSWORD; stty echo; echo
#   export HMD_USERNAME HMD_PASSWORD
#   HMD_LIVE_TESTS=true julia --project -e 'using Pkg; Pkg.test()'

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

@testitem "Live: HMD rejects bad credentials" tags=[:live] begin
  # A made-up account on a reserved domain, so that no real account can be
  # locked out by repeated failed sign-ins.
  if get(ENV, "HMD_LIVE_TESTS", "") == "true"
    err = try
      hmd_login("nobody@hmd-jl.invalid", "not-a-real-password")
      nothing
    catch e
      e
    end
    @test err isa HMDAuthError
    @test err isa HMDAuthError && occursin("incorrect", err.msg)
    # and a session that never signed in cannot download
    session = HMDSession("nobody@hmd-jl.invalid", HMD.HMD_BASE_URL, HMD.HTTP.CookieJar())
    @test_throws HMDAuthError read_HMD(session, "AUS", "Mx", "1x1"; cache=false)
  else
    @test_skip "set HMD_LIVE_TESTS=true to run"
  end
end

@testitem "Live: HMD sign-in and download" tags=[:live] begin
  using DataFrames
  if get(ENV, "HMD_LIVE_TESTS", "") == "true"
    has_credentials = !isempty(get(ENV, "HMD_USERNAME", "")) && !isempty(get(ENV, "HMD_PASSWORD", ""))
    has_credentials || @error "HMD_LIVE_TESTS=true but HMD_USERNAME or HMD_PASSWORD is not set in the test process"
    @test has_credentials
    if has_credentials
      session = hmd_login()
      df = read_HMD(session, "AUS", "Mx", "1x1"; cache=false)
      @test names(df) == ["Year", "Age", "Female", "Male", "Total"]
      @test nrow(read_HMD(session, "AUS", "E0per", "1x5"; cache=false)) > 0
      @test nrow(read_HMD(session, "Australia", "Life tables: Females", "5x1"; cache=false)) > 0
    end
  else
    @test_skip "set HMD_LIVE_TESTS=true, HMD_USERNAME and HMD_PASSWORD to run"
  end
end
