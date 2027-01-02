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

local function is_shadowed(self, x, y, sun, cloud)
    if cloud and cloud:is_cloud_at(x, y) then
        return true
    end

    local dx, dy = sun:delta()
    local cx, cy = x - dx, y - dy
    while cx >= 1 and cx <= self.width and cy >= 1 and cy <= self.height do
        local c = self:get(cx, cy)
        if (c and c.energy > 0) or (cloud and cloud:is_cloud_at(cx, cy)) then
            return true
        end
        cx = cx - dx
        cy = cy - dy
    end
    return false
end

function Grid:update_energy(sun, cloud)
    local new_cells = {}
    for y = 1, self.height do
        new_cells[y] = {}
        for x = 1, self.width do
            local cell = self:get(x, y)
            local shadowed = is_shadowed(self, x, y, sun, cloud)
            local new_energy = cell.energy
            if not shadowed then
                new_energy = new_energy + 1
            end
            new_cells[y][x] = { energy = new_energy }
        end
    end
    for y = 1, self.height do
        for x = 1, self.width do
            self.cells[y][x].energy = new_cells[y][x].energy
        end
    end
end

return Grid
