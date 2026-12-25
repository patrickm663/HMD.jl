# License: MIT

"""
    HMD

Load data from the [Human Mortality Database](https://www.mortality.org/)
(HMD) into `DataFrame`s.

Sign in once with [`hmd_login`](@ref) and pass the session to
[`read_HMD`](@ref).
"""
module HMD

using CSV: CSV
using DataFrames: DataFrame, select, unstack
using HTTP: HTTP

include("errors.jl")
include("codes.jl")
include("parse.jl")
include("urls.jl")
include("session.jl")
include("read.jl")
include("transform.jl")

export HMDSession, hmd_login, read_HMD
export get_countries, get_tables, get_groups
export transform
export HMDAuthError, HMDRequestError

end # module HMD
