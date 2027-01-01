@testitem "Downloads are cached, refreshed and cleared" begin
  mktempdir() do dir
    withenv("HMD_CACHE_DIR" => dir) do
      @test hmd_cache_dir() == dir
      url = "https://www.mortality.org/File/GetDocument/hmd.v6/AUS/STATS/Mx_1x1.txt"
      fetches = Ref(0)
      fetch = () -> (fetches[] += 1; "data $(fetches[])")

      @test HMD.cached_text(fetch, url) == "data 1"        # downloaded
      @test HMD.cached_text(fetch, url) == "data 1"        # from the cache
      @test fetches[] == 1
      @test isfile(HMD.cache_path(url))
      @test HMD.cached_text(fetch, url; refresh=true) == "data 2"  # replaced
      @test HMD.cached_text(fetch, url) == "data 2"
      @test HMD.cached_text(fetch, url; cache=false) == "data 3"   # bypassed
      @test HMD.cached_text(fetch, url) == "data 2"        # and left alone
      @test fetches[] == 3

      # A failed download caches nothing
      other = "https://www.ipss.go.jp/p-toukei/JMD/13/STATS/Mx_1x1.txt"
      @test_throws ErrorException HMD.cached_text(() -> error("offline"), other)
      @test !isfile(HMD.cache_path(other))

      clear_hmd_cache()
      @test isempty(readdir(dir))
      @test HMD.cached_text(fetch, url) == "data 4"
    end
  end
end

@testitem "Cache paths stay inside the cache folder" begin
  mktempdir() do dir
    withenv("HMD_CACHE_DIR" => dir) do
      @test HMD.cache_path("https://www.mortality.org/File/GetDocument/hmd.v6/AUS/STATS/Mx_1x1.txt") ==
            joinpath(dir, "www.mortality.org", "File", "GetDocument", "hmd.v6", "AUS", "STATS", "Mx_1x1.txt")
      # a port's ':' is not allowed in Windows file names
      @test HMD.cache_path("http://127.0.0.1:8080/a.txt") == joinpath(dir, "127.0.0.1_8080", "a.txt")
      @test startswith(HMD.cache_path("http://host/../../etc/passwd"), dir)
      @test !occursin("..", HMD.cache_path("http://host/../../etc/passwd"))
    end
  end
end

@testitem "The default cache is a scratch space" begin
  withenv("HMD_CACHE_DIR" => nothing) do
    dir = hmd_cache_dir()
    @test isdir(dir)
    @test occursin("scratchspaces", dir)
  end
end
