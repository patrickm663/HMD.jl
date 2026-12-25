@testitem "age_by_year reshapes to age by year" begin
  using DataFrames
  df = read_HMD(pkgdir(HMD, "test", "data", "Mx_1x1.txt"))
  wide = age_by_year(df, :Male)
  years = unique(df.Year)
  @test names(wide) == ["Age"; string.(years)]
  @test nrow(wide) == length(unique(df.Age))
  @test wide[1, string(first(years))] == df[1, :Male]

  @test_throws ArgumentError age_by_year(df, :Year)
  @test_throws ArgumentError age_by_year(df, :Unknown)
  @test_throws ArgumentError age_by_year(DataFrame(a=1:3), :a)
end

@testitem "transform is a deprecated alias that no longer clashes with DataFrames" begin
  using DataFrames
  df = read_HMD(pkgdir(HMD, "test", "data", "Mx_1x1.txt"))
  @test isequal(HMD.transform(df, :Total), age_by_year(df, :Total))
  @test :transform ∉ names(HMD)
  # with both packages loaded, the unqualified name is DataFrames' own
  @test transform === DataFrames.transform
end
