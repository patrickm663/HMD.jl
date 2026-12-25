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
  @test nonmissingtype(eltype(mx.Total)) == Float64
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

@testitem "JMD files parse, including Windows line endings" begin
  using DataFrames
  dir = pkgdir(HMD, "test", "data", "jmd")

  mx = read_HMD(joinpath(dir, "Tokyo_Mx_1x1.txt"))
  @test names(mx) == ["Year", "Age", "Female", "Male", "Total"]
  @test nrow(mx) == 3 * 111
  @test mx[1, :Year] == 1947
  @test mx[1, :Total] ≈ 0.061026
  @test nonmissingtype(eltype(mx.Total)) == Float64
  @test maximum(mx.Age) == 110

  centred = read_HMD(joinpath(dir, "Tokyo_Mx_1x5c.txt"))
  @test centred.Year[1] == "1947-1947"
  @test "1948-1952" ∈ centred.Year

  e0 = read_HMD(joinpath(dir, "Tokyo_E0per.txt"))
  @test names(e0) == ["Year", "Female", "Male", "Total"]
  @test e0[1, :Female] ≈ 58.93

  lt = read_HMD(joinpath(dir, "Tokyo_bltper_5x1.txt"))
  @test "ex" ∈ names(lt)
  @test eltype(lt.Age) == String  # "0", "1-4", "5-9", ..., "110"

  lexis = read_HMD(joinpath(dir, "Japan_Deaths_lexis.txt"))
  @test names(lexis) == ["Year", "Age", "Cohort", "Female", "Male", "Total"]
end

@testitem "Unavailable values are missing unless a value is given" begin
  using DataFrames
  dir = pkgdir(HMD, "test", "data")

  # The fixture marks 98 female, 98 male and 64 total rates with "."
  mx = read_HMD(joinpath(dir, "Mx_1x1.txt"))
  @test count(ismissing, mx.Female) == 98
  @test count(ismissing, mx.Total) == 64
  @test eltype(mx.Total) == Union{Missing, Float64}

  filled = read_HMD(joinpath(dir, "Mx_1x1.txt"); missingvalue=0.0)
  @test eltype(filled.Total) == Float64
  @test count(iszero, filled.Total) >= 64
  @test isequal(coalesce.(mx.Total, 0.0), filled.Total)
  @test all(isnan, read_HMD(joinpath(dir, "Mx_1x1.txt"); missingvalue=NaN).Total[ismissing.(mx.Total)])

  # An integer column keeps its type with missing values, and becomes Float64
  # when filled with 0.0, as in HMD.jl 0.3
  lexis = read_HMD(joinpath(dir, "Deaths_lexis.txt"))
  @test eltype(lexis.Cohort) == Union{Missing, Int}
  @test count(ismissing, lexis.Cohort) == 100
  @test eltype(read_HMD(joinpath(dir, "Deaths_lexis.txt"); missingvalue=0.0).Cohort) == Float64
  @test eltype(read_HMD(joinpath(dir, "Deaths_lexis.txt"); missingvalue=0).Cohort) == Int

  # Columns without unavailable values are untouched
  @test eltype(read_HMD(joinpath(dir, "E0per.txt")).Total) == Float64
  @test HMD.fill_missing(Missing[missing, missing], 0.0) == [0.0, 0.0]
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
