@testitem "Getters list the valid inputs" begin
  @test get_countries()["Australia"] == "AUS"
  @test get_countries()["France (Civilian)"] == "FRACNP"
  @test get_tables()["Death Rates"] == "Mx"
  @test get_groups() == ["1x1", "1x5", "1x10", "5x1", "5x5", "5x10"]

end

@testitem "Names and codes resolve to codes" begin
  @test HMD.resolve_country("Australia") == HMD.resolve_country("AUS") == "AUS"
  @test HMD.resolve_table("Life tables: Females") == HMD.resolve_table("fltper") == "fltper"

  @test_throws ArgumentError HMD.resolve_country("Atlantis")
  @test_throws ArgumentError HMD.resolve_table("Mortality")
end
