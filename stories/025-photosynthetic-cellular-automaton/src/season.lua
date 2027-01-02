local Season = {}
Season.__index = Season

local SEASONS = {
    { name = "Spring", cloud_density = 0.20, sun_steps = 1 },
    { name = "Summer", cloud_density = 0.05, sun_steps = 1 },
    { name = "Autumn", cloud_density = 0.35, sun_steps = 1 },
    { name = "Winter", cloud_density = 0.60, sun_steps = 2 }
}

function Season.new(steps_per_season)
    local self = setmetatable({}, Season)
    self.steps_per_season = steps_per_season or 2
    self.current_index = 1
    self.step_counter = 0
    return self
end

function Season:current()
    return SEASONS[self.current_index]
end

function Season:advance()
    self.step_counter = self.step_counter + 1
    if self.step_counter >= self.steps_per_season then
        self.step_counter = 0
        self.current_index = (self.current_index % #SEASONS) + 1
    end
end

return Season
