@testitem "The verification token is read from the sign-in page" begin
  page = read(pkgdir(HMD, "test", "fixtures", "login_page.html"), String)
  @test HMD.extract_token(page) == "CfDJ8-synthetic_token-0123456789abcdef"
  # attribute order does not matter
  @test HMD.extract_token("<input value=\"abc\" type=\"hidden\" name=\"__RequestVerificationToken\" />") == "abc"
  @test_throws HMDAuthError HMD.extract_token("<html><form></form></html>")
end

@testitem "Rejected sign-ins report the reason the HMD gives" begin
  failed = read(pkgdir(HMD, "test", "fixtures", "login_failed.html"), String)
  @test HMD.login_error_message(failed) == "The email address or password is incorrect"
  @test HMD.login_error_message("<html></html>") === nothing

  # success: redirected away from the sign-in page
  @test HMD.check_login_response(302, "/", "") === nothing
  # failure: the form is shown again with a reason
  err = try
    HMD.check_login_response(200, "", failed)
  catch e
    e
  end
  @test err isa HMDAuthError
  @test occursin("incorrect", sprint(showerror, err))
  @test_throws HMDAuthError HMD.check_login_response(302, "/Account/Lockout", "")
  @test_throws HMDAuthError HMD.check_login_response(500, "", "")
end

@testitem "Credentials come from the environment" begin
  withenv("HMD_USERNAME" => nothing, "HMD_PASSWORD" => nothing) do
    @test_throws HMDAuthError HMD.credentials_from_env()
    @test_throws HMDAuthError hmd_login()
  end
  withenv("HMD_USERNAME" => "user@example.com", "HMD_PASSWORD" => "") do
    @test_throws HMDAuthError HMD.credentials_from_env()
  end
  withenv("HMD_USERNAME" => "user@example.com", "HMD_PASSWORD" => "secret") do
    @test HMD.credentials_from_env() == ("user@example.com", "secret")
  end
  @test_throws HMDAuthError hmd_login("", "secret")
end

@testitem "Invalid inputs fail before any sign-in" begin
  # No credentials are set and no network is used: the inputs are rejected first
  withenv("HMD_USERNAME" => nothing, "HMD_PASSWORD" => nothing) do
    @test_throws ArgumentError read_HMD("Atlantis", "Mx", "1x1")
    @test_throws ArgumentError read_HMD("AUS", "Mx", "2x2", "user@example.com", "secret")
  end
end

@testitem "Sessions never show the password" begin
  session = HMDSession("user@example.com", "https://www.mortality.org", HMD.HTTP.CookieJar())
  @test sprint(show, session) == "HMDSession(\"user@example.com\")"
  @test !hasfield(HMDSession, :password)
end

@testitem "Sign-in and download against a mock HMD server" begin
  using HTTP, DataFrames

  token = "mock-token-42"
  username, password = "user@example.com", "correct horse battery staple"
  data = read(pkgdir(HMD, "test", "data", "Mx_1x1.txt"), String)
  failed_page = read(pkgdir(HMD, "test", "fixtures", "login_failed.html"), String)
  signed_in = Set{String}()  # server-side session ids
  logins = Ref(0)
  downloads = Ref(0)

  cookie(req, name) = (m = match(Regex("(?:^|;\\s*)$name=([^;]+)"), HTTP.header(req, "Cookie", ""))) === nothing ? nothing : m.captures[1]

  handler = function (req)
    path = first(split(req.target, '?'))
    if req.method == "GET" && path == "/Account/Login"
      page = """<form id="account" method="post"><input name="__RequestVerificationToken" type="hidden" value="$token" /></form>"""
      return HTTP.Response(200, ["Set-Cookie" => "antiforgery=af1; Path=/; HttpOnly"], page)
    elseif req.method == "POST" && path == "/Account/Login"
      form = Dict(String(k) => String(v) for (k, v) in HTTP.URIs.queryparams(String(req.body)))
      valid = cookie(req, "antiforgery") == "af1" && get(form, "__RequestVerificationToken", "") == token &&
              get(form, "Email", "") == username && get(form, "Password", "") == password
      valid || return HTTP.Response(200, failed_page)
      logins[] += 1
      id = "s$(logins[])"
      push!(signed_in, id)
      return HTTP.Response(302, ["Location" => "/", "Set-Cookie" => "auth=$id; Path=/; HttpOnly"], "")
    elseif startswith(path, "/File/GetDocument/hmd.v6/")
      cookie(req, "auth") ∈ signed_in ||
        return HTTP.Response(302, ["Location" => "/Account/Login?ReturnUrl=$(HTTP.escapeuri(path))"], "")
      endswith(path, "/AUS/STATS/Mx_1x1.txt") && (downloads[] += 1; return HTTP.Response(200, data))
      endswith(path, "/AUS/STATS/Births.txt") && return HTTP.Response(200, "<!DOCTYPE html><html>error</html>")
      return HTTP.Response(404, "")
    end
    return HTTP.Response(404, "")
  end

  server = HTTP.serve!(handler, "127.0.0.1", 0)
  cache = mktempdir()
  try
    withenv("HMD_CACHE_DIR" => cache) do
      base_url = "http://127.0.0.1:$(HTTP.port(server))"

      # A wrong password reports the HMD's reason
      err = try
        hmd_login(username, "wrong"; base_url)
      catch e
        e
      end
      @test err isa HMDAuthError
      @test occursin("incorrect", err.msg)

      # Sign in once, then reuse the session for several downloads
      session = hmd_login(username, password; base_url)
      @test session isa HMDSession
      df = read_HMD(session, "AUS", "Mx", "1x1")
      @test names(df) == ["Year", "Age", "Female", "Male", "Total"]
      @test nrow(df) == nrow(read_HMD(pkgdir(HMD, "test", "data", "Mx_1x1.txt")))
      @test nrow(read_HMD(session, "Australia", "Death Rates", "1x1")) == nrow(df)
      @test logins[] == 1
      @test downloads[] == 1  # the second read came from the cache
      @test nrow(read_HMD(session, "AUS", "Mx", "1x1"; cache=false)) == nrow(df)
      @test downloads[] == 2

      # Credentials from the environment
      withenv("HMD_USERNAME" => username, "HMD_PASSWORD" => password) do
        @test hmd_login(; base_url) isa HMDSession
      end

      # Unpublished files and HTML pages are reported, not parsed
      @test_throws HMDRequestError read_HMD(session, "AUS", "Mx", "5x10")
      @test_throws HMDRequestError read_HMD(session, "AUS", "Births", "1x1")

      # An expired session is reported as such when a download is needed,
      # while tables already in the cache can still be read
      empty!(signed_in)
      err = try
        read_HMD(session, "AUS", "Mx", "1x1"; refresh=true)
      catch e
        e
      end
      @test err isa HMDAuthError
      @test occursin("hmd_login again", err.msg)
      @test nrow(read_HMD(session, "AUS", "Mx", "1x1")) == nrow(df)
    end
  finally
    HTTP.forceclose(server)
    rm(cache; recursive=true, force=true)
  end
end
