local Cloud = {}
Cloud.__index = Cloud

function Cloud.new(width, height)
    local self = setmetatable({}, Cloud)
    self.width = width
    self.height = height
    self.active_clouds = {}
    self.density = 0.15
    return self
end

function Cloud:update(density)
    if density then
        self.density = density
    end
    self.active_clouds = {}
    for y = 1, self.height do
        for x = 1, self.width do
            if math.random() < self.density then
                self.active_clouds[x .. "," .. y] = true
            end
        end
    end
end

function Cloud:is_cloud_at(x, y)
    return self.active_clouds[x .. "," .. y] == true
end

return Cloud
