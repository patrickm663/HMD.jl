@testitem "Every HMD fixture parses" begin
  using DataFrames
  dir = pkgdir(HMD, "test", "data")
  files = filter(endswith(".txt"), readdir(dir))
  @test length(files) > 50
  for file in files
    df = read_HMD(joinpath(dir, file))
    @test nrow(df) > 0
    @test "Year" ∈ names(df)
  end
end

@testitem "HMD tables have the expected shape and types" begin
  using DataFrames
  dir = pkgdir(HMD, "test", "data")

  mx = read_HMD(joinpath(dir, "Mx_1x1.txt"))
  @test names(mx) == ["Year", "Age", "Female", "Male", "Total"]
  @test eltype(mx.Year) == Int && eltype(mx.Age) == Int
  @test eltype(mx.Total) == Float64
  @test maximum(mx.Age) == 110  # the open age group "110+"
  @test mx[1, :Total] ≈ 0.122259  # the fixture is Canada, 1921, age 0

  # Grouped periods such as "1921-1924" stay as plain strings
  mx5 = read_HMD(joinpath(dir, "Mx_1x5.txt"))
  @test eltype(mx5.Year) == String
  @test occursin(r"^\d{4}-\d{4}$", mx5.Year[1])

  births = read_HMD(joinpath(dir, "Aus_Births.txt"))
  @test names(births) == ["Year", "Female", "Male", "Total"]
  @test births[1, :Year] == 1860

  lexis = read_HMD(joinpath(dir, "Deaths_lexis.txt"))
  @test names(lexis) == ["Year", "Age", "Cohort", "Female", "Male", "Total"]
end

@testitem "Reading local files validates the path and can save a CSV" begin
  @test_throws ArgumentError read_HMD("not_a_data_file.csv")
  @test_throws ArgumentError read_HMD(joinpath(tempdir(), "does_not_exist.txt"))
  @test_throws ArgumentError HMD.process_raw_txt("<html>no data here</html>")

  mktempdir() do dir
    src = joinpath(dir, "Mx_1x1.txt")
    cp(pkgdir(HMD, "test", "data", "Mx_1x1.txt"), src)
    df = read_HMD(src; save=true)
    @test isfile(joinpath(dir, "Mx_1x1.csv"))
    @test countlines(joinpath(dir, "Mx_1x1.csv")) == size(df, 1) + 1
  end
end
