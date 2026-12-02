module HaikuPatternDrawer

export generate_haiku_grid, display_haiku_grid

using Random

"""
    generate_haiku_grid()

Creates a 5-7-5 grid matrix with each element as a box drawing Unicode character,
randomized per position. Returns a 2D array of characters.
"""
function generate_haiku_grid()
    # Define grid row sizes for 5-7-5 structure
    grid_rows = [5, 7, 5]
    # Define a small palette of Unicode tiles
    tile_palette = [
        '■', '□', '◆', '◇', '▲', '△', '●', '○', '▣', '▤', '▥', '▦', '▧', '▨', '▩'
    ]
    # Build the grid as an array of Char arrays, randomizing each element
    grid = Vector{Vector{Char}}()
    for n in grid_rows
        push!(grid, [rand(tile_palette) for _=1:n])
    end
    return grid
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

end # module
