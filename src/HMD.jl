# License: MIT

"""
    HMD

Load data from the [Human Mortality Database](https://www.mortality.org/)
(HMD) and the [Japanese Mortality Database](https://www.ipss.go.jp/p-toukei/JMD/index-en.asp)
(JMD) into `DataFrame`s.

Sign in to the HMD once with [`hmd_login`](@ref) and pass the session to
[`read_HMD`](@ref); JMD data needs no account and is read with
[`read_JMD`](@ref).
"""
module HMD

using CSV: CSV
using DataFrames: DataFrame, select, unstack
using HTTP: HTTP
using PrecompileTools: @compile_workload, @setup_workload
using Scratch: @get_scratch!

include("errors.jl")
include("codes.jl")
include("parse.jl")
include("urls.jl")
include("session.jl")
include("cache.jl")
include("read.jl")
include("reshape.jl")
include("precompile.jl")

export HMDSession, hmd_login, read_HMD, read_JMD
export get_countries, get_tables, get_groups
export get_prefectures, get_jmd_tables, get_jmd_groups
export hmd_cache_dir, clear_hmd_cache
export age_by_year
export HMDAuthError, HMDRequestError

end # module HMD
