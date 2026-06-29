-- The player orb: fixed in x, flips its gravity between the two surfaces.
local C = require "src.config"

local Player = {}
Player.__index = Player

function Player.new()
    return setmetatable({
        y = C.FLOOR - C.PLAYER_R,
        vy = 0,
        dir = 1,            -- gravity direction: 1 = down, -1 = up
        r = C.PLAYER_R,
        trail = {},         -- recent y positions, for a motion streak
    }, Player)
end

function Player:flip()
    self.dir = -self.dir
end

function Player:update(dt)
    self.vy = self.vy + C.GRAVITY * self.dir * dt
    self.y = self.y + self.vy * dt

    local top = C.CEIL + self.r
    local bot = C.FLOOR - self.r
    if self.y < top then self.y = top; self.vy = 0 end
    if self.y > bot then self.y = bot; self.vy = 0 end

    table.insert(self.trail, 1, self.y)
    if #self.trail > 14 then table.remove(self.trail) end
end

function Player:draw()
    local pal = C.palette
    local x = C.PLAYER_X

    -- motion trail
    for i, ty in ipairs(self.trail) do
        local a = (1 - i / 15) * 0.35
        love.graphics.setColor(pal.player[1], pal.player[2], pal.player[3], a)
        love.graphics.circle("fill", x - i * 5, ty, self.r * (1 - i / 22))
    end

    -- glow
    for g = 3, 1, -1 do
        love.graphics.setColor(pal.player[1], pal.player[2], pal.player[3], 0.12 * g)
        love.graphics.circle("fill", x, self.y, self.r + g * 6)
    end

    -- core
    love.graphics.setColor(pal.player)
    love.graphics.circle("fill", x, self.y, self.r)
    love.graphics.setColor(1, 1, 1, 0.9)
    love.graphics.circle("fill", x - 4, self.y - 4, self.r * 0.35)
end

return Player
