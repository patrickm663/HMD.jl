@testitem "Getters list the valid inputs" begin
  @test get_countries()["Australia"] == "AUS"
  @test get_countries()["France (Civilian)"] == "FRACNP"
  @test get_tables()["Death Rates"] == "Mx"
  @test get_groups() == ["1x1", "1x5", "1x10", "5x1", "5x5", "5x10"]

  prefectures = get_prefectures()
  @test length(unique(values(prefectures))) == 48
  @test prefectures["All Japan"] == prefectures["Japan"] == "00"
  @test prefectures["Tokyo"] == "13"
  @test prefectures["Okinawa"] == "47"

  @test issubset(values(get_jmd_tables()), values(get_tables()))
  @test "Mx" ∈ values(get_jmd_tables())
  @test !any(startswith("c"), values(get_jmd_tables()))  # no cohort tables
  @test get_jmd_groups() == [get_groups(); "1x5c"; "5x5c"]
end

@testitem "Names and codes resolve to codes" begin
  @test HMD.resolve_country("Australia") == HMD.resolve_country("AUS") == "AUS"
  @test HMD.resolve_table("Life tables: Females") == HMD.resolve_table("fltper") == "fltper"
  @test HMD.resolve_prefecture("Tokyo") == HMD.resolve_prefecture("13") == HMD.resolve_prefecture(13) == "13"
  @test HMD.resolve_prefecture(0) == "00"
  @test HMD.resolve_jmd_table("Death Rates") == "Mx"

  @test_throws ArgumentError HMD.resolve_country("Atlantis")
  @test_throws ArgumentError HMD.resolve_table("Mortality")
  @test_throws ArgumentError HMD.resolve_prefecture("Seoul")
  @test_throws ArgumentError HMD.resolve_prefecture(48)
  @test_throws ArgumentError HMD.resolve_jmd_table("cMx")  # cohort tables are HMD-only
end
