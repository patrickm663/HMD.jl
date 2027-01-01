# Signing in to the HMD

The Human Mortality Database is free to use, but it requires an account. If you
do not have one yet, register at
[mortality.org/Account/Auth](https://www.mortality.org/Account/Auth); your
username is the e-mail address you register with.

## Credentials in environment variables

The recommended way to supply credentials is through two environment
variables, `HMD_USERNAME` and `HMD_PASSWORD`. Keeping the password in the
environment, rather than in a script, means it never ends up in version
control, in a shared notebook or in your REPL history.

Set them in the shell before starting Julia:

```bash
export HMD_USERNAME="you@example.com"
export HMD_PASSWORD="your password"
```

or, for the current Julia session only (bearing in mind that this line will be
saved in the REPL history):

```julia
ENV["HMD_USERNAME"] = "you@example.com"
ENV["HMD_PASSWORD"] = "your password"
```

## Sessions

[`hmd_login`](@ref) signs in and returns an [`HMDSession`](@ref). Pass the
session to [`read_HMD`](@ref) to download as many tables as you need; each
download reuses the same sign-in, which is both faster and kinder to the HMD's
servers than signing in again for every table.

```julia
using HMD

session = hmd_login()  # reads HMD_USERNAME and HMD_PASSWORD

tables = Dict(
  country => read_HMD(session, country, "Mx", "1x1")
  for country in ("AUS", "NZL_NP", "CAN")
)
```

Each session keeps its own cookies, so sessions for different accounts do not
interfere with one another. The password itself is not stored in the session,
and printing a session shows only the username:

```julia
julia> session
HMDSession("you@example.com")
```

Credentials can also be passed explicitly, which is occasionally useful when
they come from a secrets manager:

```julia
session = hmd_login(get_secret("hmd-user"), get_secret("hmd-password"))
```

## One-off downloads

For a single table there are two shorthands, each of which signs in, downloads
the table and discards the session:

```julia
mx = read_HMD("AUS", "Mx", "1x1")                        # credentials from ENV
mx = read_HMD("AUS", "Mx", "1x1", "you@example.com", pw) # explicit credentials
```

The second form is the original HMD.jl interface and is kept for backwards
compatibility. Both validate the country, table and group before contacting
the HMD, so a typo fails immediately without a sign-in, and both sign in only
when the table is not already in the local cache (see
[Caching downloads](@ref)).

## When something goes wrong

HMD.jl raises an exception, rather than returning `nothing`, whenever a
download cannot be completed:

- [`HMDAuthError`](@ref) when no credentials are found, when the HMD rejects
  them, or when a session is no longer signed in. A rejected sign-in carries
  the HMD's own explanation, for example *"The email address or password is
  incorrect"*. Sessions expire after a period of inactivity; when that happens,
  call [`hmd_login`](@ref) again.
- [`HMDRequestError`](@ref) when a file cannot be downloaded, most often a
  `404 Not Found` for a combination of table and grouping that the HMD does not
  publish for that country.
- `ArgumentError` for a country, table or group that HMD.jl does not
  recognise. The message names the function that lists the valid values.

```julia
try
  read_HMD(session, "AUS", "Mx", "1x1")
catch err
  err isa HMDAuthError || rethrow()
  session = hmd_login()
  read_HMD(session, "AUS", "Mx", "1x1")
end
```
