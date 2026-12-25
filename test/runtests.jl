using HMD
using ReTestItems

# Live tests against mortality.org and ipss.go.jp are skipped unless
# HMD_LIVE_TESTS=true; see test/live_tests.jl.
runtests(HMD)
