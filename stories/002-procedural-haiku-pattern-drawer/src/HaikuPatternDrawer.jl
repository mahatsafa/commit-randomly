module HaikuPatternDrawer

export generate_haiku_grid, display_haiku_grid, export_haiku_grid

using Random
using Dates
using SHA

"""
    phrase_to_seed(phrase::AbstractString)

Convert a phrase into a deterministic UInt seed using SHA-1.
"""
function phrase_to_seed(phrase::AbstractString)
    h = sha1(phrase)
    # Take the first 8 bytes for UInt64 seed (Julia expects 64-bit seed)
    seed = reinterpret(UInt64, h[1:8])[1]
    return seed
end

"""
    with_rng_seed(f::Function, seed)

Utility: runs function f() with the RNG seeded, restoring RNG after.
"""
function with_rng_seed(f::Function, seed)
    rng = MersenneTwister(seed)
    return f(rng)
end

"""
    generate_haiku_grid(; phrase=nothing)

Creates a 5-7-5 grid matrix with each element as a box drawing Unicode character,
randomized per position. If `phrase` is given, uses it as a seed for deterministic output.
Returns a 2D array of characters.
"""
function generate_haiku_grid(; phrase=nothing)
    # Define grid row sizes for 5-7-5 structure
    grid_rows = [5, 7, 5]
    # Define a small palette of Unicode tiles
    tile_palette = [
        '■', '□', '◆', '◇', '▲', '△', '●', '○', '▣', '▤', '▥', '▦', '▧', '▨', '▩'
    ]
    # Internal pattern generator function
    function _build_grid(rng)
        grid = Vector{Vector{Char}}()
        for n in grid_rows
            push!(grid, [rand(rng, tile_palette) for _=1:n])
        end
        return grid
    end
    if isnothing(phrase)
        # No phrase, use global RNG as before
        return _build_grid(Random.GLOBAL_RNG)
    else
        seed = phrase_to_seed(phrase)
        return with_rng_seed(_build_grid, seed)
    end
end

"""
    display_haiku_grid(grid)

Displays the haiku grid in the console.
"""
function display_haiku_grid(grid)
    for row in grid
        # Center each row based on the longest (middle) row
        maxlen = maximum(length.(grid))
        pad = div(maxlen - length(row), 2)
        print(" "^pad)
        println(join(row, " "))
    end
end

"""
    export_haiku_grid(grid; dir="output", phrase=nothing)

Exports the haiku grid as a plain text file in the specified output directory.
If `phrase` is given, includes a hashed identifier in filename.
Returns the filepath.
"""
function export_haiku_grid(grid; dir="output", phrase=nothing)
    # Ensure output directory exists
    if !isdir(dir)
        mkpath(dir)
    end
    # Prepare the pattern as strings, centered
    maxlen = maximum(length.(grid))
    lines = String[]
    for row in grid
        pad = div(maxlen - length(row), 2)
        push!(lines, " "^pad * join(row, " "))
    end
    # Filename includes timestamp and, if phrase, a short hash
    timestamp = Dates.format(now(), "yyyymmdd_HHMMSS")
    if isnothing(phrase)
        filename = joinpath(dir, "haiku_pattern_$timestamp.txt")
    else
        h = bytes2hex(sha1(phrase))[1:8]
        filename = joinpath(dir, "haiku_pattern_${timestamp}_$h.txt")
    end
    open(filename, "w") do io
        for line in lines
            println(io, line)
        end
    end
    return filename
end

end # module
