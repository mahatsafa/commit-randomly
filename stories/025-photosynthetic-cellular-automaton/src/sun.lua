local Sun = {}
Sun.__index = Sun

local directions = { "E", "S", "W", "N" }
local deltas = {
    E = {1, 0},
    S = {0, 1},
    W = {-1, 0},
    N = {0, -1}
}

function Sun.new()
    local self = setmetatable({}, Sun)
    self.step = 1 -- 1-based index for directions
    return self
end

function Sun:direction()
    return directions[self.step]
end

function Sun:delta()
    -- Returns delta x,y for current direction
    return deltas[self:direction()][1], deltas[self:direction()][2]
end

function Sun:advance()
    self.step = self.step % #directions + 1
end

-- For later: get sun vector, etc.

return Sun
