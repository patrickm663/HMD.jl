# License: MIT
# Exception types raised by HMD.jl

"""
    HMDAuthError(msg)

Raised when signing in to the Human Mortality Database fails, when no
credentials can be found, or when a download is refused because the session
is not signed in (for example, because it has expired).
"""
struct HMDAuthError <: Exception
  msg::String
end

Base.showerror(io::IO, e::HMDAuthError) = print(io, "HMDAuthError: ", e.msg)

"""
    HMDRequestError(url, status, msg)

Raised when a data file cannot be downloaded, for example because the server
returned `404 Not Found` for a combination of country, table and grouping that
the database does not publish.
"""
struct HMDRequestError <: Exception
  url::String
  status::Int
  msg::String
end

function Base.showerror(io::IO, e::HMDRequestError)
  print(io, "HMDRequestError: ", e.msg, " (HTTP ", e.status, ") for ", e.url)
end
