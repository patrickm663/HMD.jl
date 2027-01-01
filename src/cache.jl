# License: MIT
# A local cache of downloaded data files

"""
    hmd_cache_dir()::String

Return the folder in which downloaded HMD and JMD files are cached, creating
it if needed.

By default this is a Julia scratch space belonging to HMD.jl, which `Pkg.gc()`
removes once the package is uninstalled. Set the `HMD_CACHE_DIR` environment
variable to use another folder.
"""
function hmd_cache_dir()::String
  dir = get(ENV, "HMD_CACHE_DIR", "")
  return isempty(dir) ? @get_scratch!("downloads") : mkpath(dir)
end

"""
    clear_hmd_cache()

Delete every cached download, so that the next read of each table fetches it
again. To refresh a single table instead, pass `refresh=true` to
[`read_HMD`](@ref) or [`read_JMD`](@ref).
"""
function clear_hmd_cache()
  for entry in readdir(hmd_cache_dir(); join=true)
    rm(entry; recursive=true, force=true)
  end
  return nothing
end

# Where the file downloaded from `url` is cached: the host and path of the
# URL below the cache folder, with every character that is unsafe in a file
# name (such as the ':' of a port, which Windows rejects) replaced by '_'.
function cache_path(url::AbstractString)::String
  rest = replace(url, r"^[A-Za-z][A-Za-z0-9+.-]*://" => "")
  parts = [replace(p, r"[^A-Za-z0-9._-]" => "_") for p in split(rest, '/'; keepempty=false)]
  parts = [p ∈ (".", "..") ? "_" : p for p in parts]
  return joinpath(hmd_cache_dir(), parts...)
end

# The text of the file at `url`: from the cache when allowed and present,
# otherwise from `fetch()`, whose result is then cached. A cache that cannot
# be written only warns, since the download itself succeeded.
function cached_text(fetch, url::AbstractString; cache::Bool=true, refresh::Bool=false,
                     verbose::Bool=false)::String
  cache || return fetch()
  path = cache_path(url)
  if !refresh && isfile(path)
    verbose && println("Using the cached copy of ", url)
    return read(path, String)
  end
  txt = fetch()
  try
    mkpath(dirname(path))
    tmp = tempname(dirname(path); cleanup=false)
    write(tmp, txt)
    mv(tmp, path; force=true)  # atomic, so a partial file is never cached
  catch err
    @warn "Could not cache the download" path exception=err
  end
  return txt
end
