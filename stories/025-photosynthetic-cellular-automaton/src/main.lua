local Grid = require("src.grid")
local Sun = require("src.sun")
local Cloud = require("src.cloud")

local WIDTH = 10
local HEIGHT = 10

local function draw_grid(grid, sun, cloud)
    print("Sun direction: " .. sun:direction())
    for y = 1, grid.height do
        local row = {}
        for x = 1, grid.width do
            local cell = grid:get(x, y)
            local is_cloud = cloud and cloud:is_cloud_at(x, y)
            local symbol = "."
            if is_cloud then
                symbol = "~"
            elseif cell.energy <= 0 then
                symbol = "."
            elseif cell.energy <= 3 then
                symbol = "*"
            else
                symbol = "#"
            end
            table.insert(row, symbol)
        end
        print(table.concat(row, " "))
    end
end

local function step(grid, sun, cloud)
    sun:advance()
    cloud:update()
    grid:update_energy(sun, cloud)
end

local function main()
    math.randomseed(os.time())
    local grid = Grid.new(WIDTH, HEIGHT)
    local sun = Sun.new()
    local cloud = Cloud.new(WIDTH, HEIGHT)
    cloud:update()

    print("Photosynthetic Cellular Automaton - Plant Grid")
    draw_grid(grid, sun, cloud)

    print("\nSimulating 3 steps with sunlight and cloud cover...\n")
    for i = 1, 3 do
        print("--- Step " .. i .. " ---")
        step(grid, sun, cloud)
        draw_grid(grid, sun, cloud)
        print()
    end
end

main()
