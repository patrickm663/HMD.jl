@testitem "HMD download URLs" begin
  stub = "https://www.mortality.org/File/GetDocument/hmd.v6/"
  @test HMD.hmd_url("AUS", "Mx", "1x1") == stub * "AUS/STATS/Mx_1x1.txt"
  @test HMD.hmd_url("Australia", "Death Rates", "5x10") == stub * "AUS/STATS/Mx_5x10.txt"
  @test HMD.hmd_url("United Kingdom (England and Wales)", "Deaths by Lexis Triangle", "1x5") ==
        stub * "GBRTENW/STATS/Deaths_lexis.txt"
  @test HMD.hmd_url("AUS", "Births", "1x1") == stub * "AUS/STATS/Births.txt"
  @test HMD.hmd_url("AUS", "Population", "1x1") == stub * "AUS/STATS/Population.txt"
  @test HMD.hmd_url("AUS", "Population", "1x5") == stub * "AUS/STATS/Population5.txt"
  @test HMD.hmd_url("AUS", "E0per", "1x1") == stub * "AUS/STATS/E0per.txt"
  @test HMD.hmd_url("AUS", "E0per", "1x5") == stub * "AUS/STATS/E0per_1x5.txt"
  @test HMD.hmd_url("AUS", "Mx", "1x1"; base_url="http://127.0.0.1:8080") ==
        "http://127.0.0.1:8080/File/GetDocument/hmd.v6/AUS/STATS/Mx_1x1.txt"

  @test_throws ArgumentError HMD.hmd_url("AUS", "Mx", "2x2")
  @test_throws ArgumentError HMD.hmd_url("AUS", "Mx", "1x5c")  # JMD-only grouping
end

@testitem "JMD download URLs" begin
  stub = "https://www.ipss.go.jp/p-toukei/JMD/"
  @test HMD.jmd_url("Tokyo", "Mx", "1x1") == stub * "13/STATS/Mx_1x1.txt"
  @test HMD.jmd_url(13, "Death Rates", "1x5c") == stub * "13/STATS/Mx_1x5c.txt"
  @test HMD.jmd_url("All Japan", "bltper", "5x5") == stub * "00/STATS/bltper_5x5.txt"
  @test HMD.jmd_url(0, "Population", "1x5") == stub * "00/STATS/Population5.txt"
  @test HMD.jmd_url("01", "E0per", "1x1") == stub * "01/STATS/E0per.txt"

  # Census-centred groupings exist for the prefectures only
  @test_throws ArgumentError HMD.jmd_url(0, "Mx", "1x5c")
  @test_throws ArgumentError HMD.jmd_url("Tokyo", "Mx", "2x2")
  @test_throws ArgumentError HMD.jmd_url("Tokyo", "cMx", "1x1")
end
