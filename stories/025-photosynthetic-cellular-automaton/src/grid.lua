local Grid = {}
Grid.__index = Grid

function Grid.new(width, height)
    local self = setmetatable({}, Grid)
    self.width = width
    self.height = height
    self.cells = {}
    for y = 1, height do
        self.cells[y] = {}
        for x = 1, width do
            -- Each cell: { energy = integer }
            self.cells[y][x] = { energy = math.random(2, 5) }
        end
    end
    return self
end

function Grid:get(x, y)
    if x < 1 or x > self.width or y < 1 or y > self.height then
        return nil
    end
    return self.cells[y][x]
end

function Grid:set(x, y, value)
    if x >= 1 and x <= self.width and y >= 1 and y <= self.height then
        self.cells[y][x] = value
    end
end

function Grid:eachCell(fn)
    for y = 1, self.height do
        for x = 1, self.width do
            fn(x, y, self.cells[y][x])
        end
    end
end

-- Returns true if there is ANY neighbor (N/S/E/W) plant with energy > 0
local function has_neighboring_plant(self, x, y)
    local deltas = {
        {0, -1}, -- N
        {0, 1},  -- S
        {-1, 0}, -- W
        {1, 0}   -- E
    }
    for _, d in ipairs(deltas) do
        local nx, ny = x + d[1], y + d[2]
        local ncell = self:get(nx, ny)
        if ncell and ncell.energy > 0 then
            return true
        end
    end
    return false
end

-- Plants gain 1 energy if NOT shadowed (i.e., no adjacent plant)
-- Now accepts sun (for future sunlight logic)
function Grid:update_energy(sun)
    -- Use a copy to store new energies to make update synchronous
    local new_cells = {}
    for y = 1, self.height do
        new_cells[y] = {}
        for x = 1, self.width do
            local cell = self:get(x, y)
            local shadowed = has_neighboring_plant(self, x, y)
            local new_energy = cell.energy
            if not shadowed then
                new_energy = new_energy + 1
            end
            new_cells[y][x] = { energy = new_energy }
        end
    end
    -- Copy new_cells to self.cells
    for y = 1, self.height do
        for x = 1, self.width do
            self.cells[y][x].energy = new_cells[y][x].energy
        end
    end
end

return Grid
