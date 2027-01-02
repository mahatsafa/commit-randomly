local Grid = require("src.grid")
local Sun = require("src.sun")
local Cloud = require("src.cloud")
local Season = require("src.season")

local WIDTH = 10
local HEIGHT = 10

local function draw_grid(grid, sun, cloud, season)
    local current_season = season:current()
    local cloud_pct = math.floor(current_season.cloud_density * 100)
    print("Season: " .. current_season.name .. " | Sun dir: " .. sun:direction() .. " | Cloud cover: " .. cloud_pct .. "%")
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

local function step(grid, sun, cloud, season)
    local current_season = season:current()
    for _ = 1, current_season.sun_steps do
        sun:advance()
    end
    cloud:update(current_season.cloud_density)
    grid:update_energy(sun, cloud)
    season:advance()
end

local function main()
    math.randomseed(os.time())
    local grid = Grid.new(WIDTH, HEIGHT)
    local sun = Sun.new()
    local cloud = Cloud.new(WIDTH, HEIGHT)
    local season = Season.new(2)
    cloud:update(season:current().cloud_density)

    print("Photosynthetic Cellular Automaton - Seasonal Biosphere")
    draw_grid(grid, sun, cloud, season)

    print("\nSimulating 8 steps across changing seasons...\n")
    for i = 1, 8 do
        print("--- Step " .. i .. " ---")
        step(grid, sun, cloud, season)
        draw_grid(grid, sun, cloud, season)
        print()
    end
end

main()
