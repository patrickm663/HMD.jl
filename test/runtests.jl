using HMD
using ReTestItems

# Live tests against mortality.org and ipss.go.jp are skipped unless
# HMD_LIVE_TESTS=true; see test/live_tests.jl.
if get(ENV, "HMD_LIVE_TESTS", "") == "true"
  @info "Live tests enabled; HMD credentials set: $(!isempty(get(ENV, "HMD_USERNAME", "")) && !isempty(get(ENV, "HMD_PASSWORD", "")))"
else
  @warn "Live tests are skipped (shown as broken): set HMD_LIVE_TESTS=true to run them"
end
runtests(HMD)
