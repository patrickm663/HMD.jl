using Documenter, HMD

DocMeta.setdocmeta!(HMD, :DocTestSetup, :(using HMD); recursive=true)

# Source links need the commit, which Documenter reads with the bundled git.
# Local preview builds skip them, so the docs also build where that git
# cannot run (for example on Termux).
on_ci = get(ENV, "CI", "false") == "true"
source_links = on_ci ? (; repo=Remotes.GitHub("patrickm663", "HMD.jl")) : (; remotes=nothing)

makedocs(;
  modules=[HMD],
  sitename="HMD.jl",
  authors="Patrick Moehrke <patrick@patrickmoehrke.com> and contributors",
  source_links...,
  format=Documenter.HTML(;
    prettyurls=on_ci,
    canonical="https://patrickm663.github.io/HMD.jl",
    edit_link="main",
  ),
  pages=[
    "Home" => "index.md",
    "Signing in to the HMD" => "signin.md",
    "Japanese Mortality Database" => "jmd.md",
    "Working with the data" => "data.md",
    "Countries, tables and groups" => "codes.md",
    "API reference" => "api.md",
  ],
  checkdocs=:exports,
)

deploydocs(; repo="github.com/patrickm663/HMD.jl", devbranch="main", push_preview=false)
