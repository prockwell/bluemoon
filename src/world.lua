-- Scrolling hazards (spikes) and collectible moon-shards.
local C = require "src.config"

local World = {}
World.__index = World

local function circleRect(cx, cy, r, rx, ry, rw, rh)
    local nx = math.max(rx, math.min(cx, rx + rw))
    local ny = math.max(ry, math.min(cy, ry + rh))
    local dx, dy = cx - nx, cy - ny
    return dx * dx + dy * dy <= r * r
end

function World.new()
    return setmetatable({
        speed = C.START_SPEED,
        spikes = {},
        shards = {},
        spawnTimer = 0.8,
        spawnGap = 0.95,
        t = 0,
    }, World)
end

function World:spawn()
    -- Spikes only ever appear on ONE surface per cluster, so the opposite
    -- surface is always a fair escape.
    local surface = love.math.random() < 0.5 and "floor" or "ceil"
    local n = love.math.random(1, 3)
    local x = C.W + 40
    for _ = 1, n do
        table.insert(self.spikes, { x = x, surface = surface })
        x = x + C.SPIKE_W + 2
    end

    -- Reward flipping by floating a shard on the safe side or mid-screen.
    if love.math.random() < 0.65 then
        local sy
        if love.math.random() < 0.5 then
            sy = (C.CEIL + C.FLOOR) / 2 + love.math.random(-70, 70)
        else
            sy = surface == "floor" and (C.CEIL + 28) or (C.FLOOR - 28)
        end
        table.insert(self.shards, {
            x = C.W + 60 + love.math.random(0, 90),
            y = sy,
            spin = love.math.random() * math.pi,
        })
    end
end

function World:update(dt)
    self.t = self.t + dt
    self.speed = math.min(self.speed + 7 * dt, C.MAX_SPEED)

    for i = #self.spikes, 1, -1 do
        local s = self.spikes[i]
        s.x = s.x - self.speed * dt
        if s.x < -60 then table.remove(self.spikes, i) end
    end
    for i = #self.shards, 1, -1 do
        local s = self.shards[i]
        s.x = s.x - self.speed * dt
        s.spin = s.spin + dt * 3
        if s.x < -60 then table.remove(self.shards, i) end
    end

    self.spawnTimer = self.spawnTimer - dt
    if self.spawnTimer <= 0 then
        self:spawn()
        self.spawnGap = math.max(0.5, self.spawnGap - 0.012)
        self.spawnTimer = self.spawnGap + love.math.random() * 0.35
    end
end

-- Returns true if the player circle is touching any spike.
function World:hits(px, py, pr)
    local r = pr - 3 -- a touch forgiving
    for _, s in ipairs(self.spikes) do
        local rx, ry
        if s.surface == "floor" then
            rx, ry = s.x - C.SPIKE_W / 2, C.FLOOR - C.SPIKE_H
        else
            rx, ry = s.x - C.SPIKE_W / 2, C.CEIL
        end
        if circleRect(px, py, r, rx, ry, C.SPIKE_W, C.SPIKE_H) then
            return true
        end
    end
    return false
end

-- Collects any overlapping shards; returns how many were grabbed.
function World:collect(px, py, pr)
    local got = 0
    for i = #self.shards, 1, -1 do
        local s = self.shards[i]
        local dx, dy = px - s.x, py - s.y
        if dx * dx + dy * dy <= (pr + 10) ^ 2 then
            table.remove(self.shards, i)
            got = got + 1
        end
    end
    return got
end

function World:draw()
    local pal = C.palette

    -- surfaces
    love.graphics.setColor(pal.surface)
    love.graphics.setLineWidth(3)
    love.graphics.line(0, C.CEIL, C.W, C.CEIL)
    love.graphics.line(0, C.FLOOR, C.W, C.FLOOR)
    love.graphics.setColor(pal.surface[1], pal.surface[2], pal.surface[3], 0.25)
    love.graphics.rectangle("fill", 0, 0, C.W, C.CEIL)
    love.graphics.rectangle("fill", 0, C.FLOOR, C.W, C.H - C.FLOOR)

    -- spikes
    for _, s in ipairs(self.spikes) do
        local hw = C.SPIKE_W / 2
        love.graphics.setColor(pal.spike)
        if s.surface == "floor" then
            love.graphics.polygon("fill",
                s.x - hw, C.FLOOR, s.x + hw, C.FLOOR, s.x, C.FLOOR - C.SPIKE_H)
        else
            love.graphics.polygon("fill",
                s.x - hw, C.CEIL, s.x + hw, C.CEIL, s.x, C.CEIL + C.SPIKE_H)
        end
    end

    -- shards (spinning diamonds)
    for _, s in ipairs(self.shards) do
        love.graphics.push()
        love.graphics.translate(s.x, s.y)
        love.graphics.rotate(s.spin)
        love.graphics.setColor(pal.shard[1], pal.shard[2], pal.shard[3], 0.25)
        love.graphics.circle("fill", 0, 0, 16)
        love.graphics.setColor(pal.shard)
        love.graphics.polygon("fill", 0, -9, 7, 0, 0, 9, -7, 0)
        love.graphics.pop()
    end
end

return World
