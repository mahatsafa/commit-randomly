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

return Grid
