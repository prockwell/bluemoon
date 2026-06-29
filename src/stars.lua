-- Parallax starfield drifting behind everything.
local C = require "src.config"

local Stars = {}
Stars.__index = Stars

function Stars.new()
    local self = setmetatable({ list = {} }, Stars)
    for _ = 1, 90 do
        table.insert(self.list, {
            x = love.math.random(0, C.W),
            y = love.math.random(0, C.H),
            z = 0.2 + love.math.random() * 1.0, -- depth -> drift speed & size
            tw = love.math.random() * math.pi * 2,
        })
    end
    return self
end

function Stars:update(dt, speed)
    for _, s in ipairs(self.list) do
        s.x = s.x - speed * 0.12 * s.z * dt
        s.tw = s.tw + dt * (1 + s.z)
        if s.x < 0 then
            s.x = C.W
            s.y = love.math.random(0, C.H)
        end
    end
end

function Stars:draw()
    for _, s in ipairs(self.list) do
        local a = 0.35 + 0.45 * (0.5 + 0.5 * math.sin(s.tw))
        love.graphics.setColor(0.8, 0.85, 1.0, a * s.z)
        love.graphics.circle("fill", s.x, s.y, s.z * 1.4)
    end
end

return Stars
