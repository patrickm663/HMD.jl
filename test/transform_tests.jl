@testitem "transform reshapes to age by year" begin
  using DataFrames
  df = read_HMD(pkgdir(HMD, "test", "data", "Mx_1x1.txt"))
  wide = HMD.transform(df, :Male)
  years = unique(df.Year)
  @test names(wide) == ["Age"; string.(years)]
  @test nrow(wide) == length(unique(df.Age))
  @test wide[1, string(first(years))] == df[1, :Male]

  @test_throws ArgumentError HMD.transform(df, :Year)
  @test_throws ArgumentError HMD.transform(df, :Unknown)
  @test_throws ArgumentError HMD.transform(DataFrame(a=1:3), :a)
end
