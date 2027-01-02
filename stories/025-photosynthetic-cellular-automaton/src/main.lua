local Grid = require("src.grid")

local WIDTH = 10
local HEIGHT = 10

local function draw_grid(grid)
    for y = 1, grid.height do
        local row = {}
        for x = 1, grid.width do
            local cell = grid:get(x, y)
            -- Represent energy: 0=., 1-3=*, 4+=#
            local symbol = "."
            if cell.energy <= 0 then symbol = "." 
            elseif cell.energy <= 3 then symbol = "*" 
            else symbol = "#" end
            table.insert(row, symbol)
        end
        print(table.concat(row, " "))
    end
end

local function step(grid)
    grid:update_energy()
end

local function main()
    math.randomseed(os.time())
    local grid = Grid.new(WIDTH, HEIGHT)
    print("Photosynthetic Cellular Automaton - Plant Grid")
    draw_grid(grid)
    print("\nStep 1: Plant energy update (basic rules)...\n")
    step(grid)
    draw_grid(grid)
    -- Will run sim loop next step
end

main()
