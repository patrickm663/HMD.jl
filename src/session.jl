# License: MIT
# Signing in to the Human Mortality Database and downloading files

const USER_AGENT = "HMD.jl (+https://github.com/patrickm663/HMD.jl)"
const REQUEST_HEADERS = ["User-Agent" => USER_AGENT]

"""
    HMDSession

A signed-in connection to the Human Mortality Database, returned by
[`hmd_login`](@ref) and passed to [`read_HMD`](@ref).

Each session keeps its own cookies, so several sessions (for example for
different accounts) can be used side by side. The password is not stored;
when a session expires, sign in again with [`hmd_login`](@ref).
"""
struct HMDSession
  username::String
  base_url::String
  cookiejar::HTTP.CookieJar
end

Base.show(io::IO, s::HMDSession) = print(io, "HMDSession(\"", s.username, "\")")

"""
    hmd_login(; verbose=false)::HMDSession
    hmd_login(username, password; verbose=false)::HMDSession

Sign in to the Human Mortality Database and return an [`HMDSession`](@ref)
for [`read_HMD`](@ref).

Without arguments, the credentials are read from the `HMD_USERNAME` (the
e-mail address you registered with) and `HMD_PASSWORD` environment variables.
This keeps the password out of scripts and REPL history.

Throws an [`HMDAuthError`](@ref) if no credentials are found or the HMD
rejects them, with the reason the HMD gives (for example, "The email address
or password is incorrect").

# Example
```julia
# in the shell: export HMD_USERNAME=you@example.com HMD_PASSWORD=...
session = hmd_login()
aus = read_HMD(session, "AUS", "Mx", "1x1")
nzl = read_HMD(session, "NZL_NP", "Mx", "1x1")
```
"""
function hmd_login(; verbose::Bool=false, base_url::AbstractString=HMD_BASE_URL)::HMDSession
  username, password = credentials_from_env()
  return hmd_login(username, password; verbose, base_url)
end

function hmd_login(username::AbstractString, password::AbstractString;
                   verbose::Bool=false, base_url::AbstractString=HMD_BASE_URL)::HMDSession
  if isempty(username) || isempty(password)
    throw(HMDAuthError("the username and password must not be empty"))
  end
  jar = HTTP.CookieJar()
  login_url = string(base_url, "/Account/Login")

  verbose && println("Connecting to ", base_url, "...")
  page = HTTP.request("GET", login_url, REQUEST_HEADERS; cookiejar=jar, status_exception=false)
  if page.status != 200
    throw(HMDAuthError("could not load the sign-in page (HTTP $(page.status))"))
  end
  token = extract_token(String(page.body))

  verbose && println("Signing in as ", username, "...")
  form = Dict("Email" => username, "Password" => password, "__RequestVerificationToken" => token)
  response = HTTP.request("POST", login_url, REQUEST_HEADERS, form;
                          cookiejar=jar, redirect=false, status_exception=false)
  check_login_response(response.status, HTTP.header(response, "Location", ""), String(response.body))

  verbose && println("Signed in.")
  return HMDSession(username, base_url, jar)
end

function credentials_from_env()::Tuple{String, String}
  username = get(ENV, "HMD_USERNAME", "")
  password = get(ENV, "HMD_PASSWORD", "")
  if isempty(username) || isempty(password)
    throw(HMDAuthError("no HMD credentials found: set the HMD_USERNAME and HMD_PASSWORD " *
                       "environment variables, or call hmd_login(username, password)"))
  end
  return username, password
end

# The anti-forgery token embedded in the sign-in form
function extract_token(html::AbstractString)::String
  for pattern in (r"name=\"__RequestVerificationToken\"[^>]*?value=\"([^\"]+)\"",
                  r"value=\"([^\"]+)\"[^>]*?name=\"__RequestVerificationToken\"")
    m = match(pattern, html)
    m === nothing || return String(m.captures[1])
  end
  throw(HMDAuthError("the sign-in page has no verification token; the HMD website may have changed"))
end

# A successful sign-in redirects away from the sign-in page; a failed one
# re-renders the form (HTTP 200) with the reason in a validation summary.
function check_login_response(status::Integer, location::AbstractString, body::AbstractString)
  if 300 <= status < 400
    if occursin("/Account/Login", location) || occursin("/Account/Lockout", location)
      throw(HMDAuthError("the HMD rejected the sign-in (redirected to $location)"))
    end
    return nothing
  elseif status == 200
    throw(HMDAuthError(something(login_error_message(body), "the HMD rejected the sign-in")))
  else
    throw(HMDAuthError("unexpected response from the sign-in page (HTTP $status)"))
  end
end

function login_error_message(html::AbstractString)::Union{Nothing, String}
  m = match(r"validation-summary-errors[^>]*>\s*<ul>\s*<li>([^<]+)</li>"s, html)
  return m === nothing ? nothing : strip(m.captures[1])
end

# Download a text file, refusing redirects so that an expired session is
# reported as such instead of returning the sign-in page as data.
function fetch_text(url::AbstractString; cookiejar::Union{Nothing, HTTP.CookieJar}=nothing)::String
  response = if cookiejar === nothing
    HTTP.request("GET", url, REQUEST_HEADERS; cookies=false, redirect=false, status_exception=false)
  else
    HTTP.request("GET", url, REQUEST_HEADERS; cookiejar, redirect=false, status_exception=false)
  end
  status = response.status
  if 300 <= status < 400
    location = HTTP.header(response, "Location", "")
    if occursin("/Account/Login", location)
      throw(HMDAuthError("the HMD refused the download because the session is not signed in; " *
                         "it may have expired, so call hmd_login again"))
    end
    throw(HMDRequestError(url, status, "unexpected redirect to $location"))
  elseif status == 404
    throw(HMDRequestError(url, status, "file not found; check that this table is published at this grouping"))
  elseif status != 200
    throw(HMDRequestError(url, status, "download failed"))
  end
  body = String(response.body)
  if startswith(lstrip(body), "<")
    throw(HMDRequestError(url, status, "expected a data file but received a web page"))
  end
  return body
end
