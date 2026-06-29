-- The blue moon: purely a glowing backdrop that breathes slowly.
local C = require "src.config"

local Moon = {}
Moon.__index = Moon

function Moon.new()
    return setmetatable({
        t = 0,
        x = C.W * 0.5,
        y = C.H * 0.42,
        r = 96,
    }, Moon)
end

function Moon:update(dt)
    self.t = self.t + dt
end

function Moon:draw()
    local pal = C.palette
    local breathe = 0.5 + 0.5 * math.sin(self.t * 0.8) -- slow, ambient
    local r = self.r + breathe * 4

    -- outer glow
    for g = 6, 1, -1 do
        love.graphics.setColor(pal.moon[1], pal.moon[2], pal.moon[3], 0.05 + 0.015 * breathe)
        love.graphics.circle("fill", self.x, self.y, r + g * 16)
    end

    -- body
    love.graphics.setColor(pal.moon[1], pal.moon[2], pal.moon[3], 0.95)
    love.graphics.circle("fill", self.x, self.y, r)

    -- craters
    love.graphics.setColor(pal.bg2[1], pal.bg2[2], pal.bg2[3], 0.25)
    love.graphics.circle("fill", self.x - 34, self.y - 22, 18)
    love.graphics.circle("fill", self.x + 28, self.y + 14, 26)
    love.graphics.circle("fill", self.x + 8, self.y - 38, 11)

    -- soft halo ring
    love.graphics.setLineWidth(2)
    love.graphics.setColor(1, 1, 1, 0.08 + 0.05 * breathe)
    love.graphics.circle("line", self.x, self.y, r + 20)
end

return Moon
