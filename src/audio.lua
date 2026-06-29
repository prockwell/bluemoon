-- Sound effects are synthesized at load time -- no asset files needed.
local Audio = {
    enabled = true,
    bank = {},
}

local RATE = 44100

-- Builds a one-shot Source by sampling fn(t, progress) -> amplitude (-1..1).
local function make(dur, fn)
    local n = math.floor(RATE * dur)
    local data = love.sound.newSoundData(n, RATE, 16, 1)
    for i = 0, n - 1 do
        local t = i / RATE
        local v = fn(t, i / n)
        if v > 1 then v = 1 elseif v < -1 then v = -1 end
        data:setSample(i, v)
    end
    local src = love.audio.newSource(data, "static")
    return src
end

function Audio.load()
    -- Gravity flip: short upward chirp.
    Audio.bank.flip = make(0.09, function(t)
        local f = 320 + 620 * (t / 0.09)
        local env = math.exp(-t * 28)
        local s = math.sin(2 * math.pi * f * t)
        return (s > 0 and 0.55 or -0.55) * env -- squarish
    end)

    -- Multiplier milestone: bright ascending sting.
    Audio.bank.reward = make(0.32, function(t)
        local env = math.exp(-t * 8)
        local f = 660 + 700 * math.min(1, t / 0.32)
        return (math.sin(2 * math.pi * f * t)
            + 0.4 * math.sin(2 * math.pi * f * 1.5 * t)) * env * 0.5
    end)

    -- Shard pickup: clean two-tone ding.
    Audio.bank.shard = make(0.26, function(t)
        local env = math.exp(-t * 11)
        return (math.sin(2 * math.pi * 880 * t) * 0.5
            + math.sin(2 * math.pi * 1320 * t) * 0.4) * env
    end)

    -- Wipeout: noisy descending crunch.
    Audio.bank.death = make(0.55, function(t)
        local env = math.exp(-t * 4.5)
        local noise = (love.math.random() * 2 - 1) * 0.4
        local f = 220 * math.exp(-t * 3)
        return (noise + math.sin(2 * math.pi * f * t) * 0.6) * env
    end)
end

local function fire(src, vol, pitch)
    if not Audio.enabled or not src then return end
    local c = src:clone() -- clone so overlapping hits don't cut each other
    c:setVolume(vol or 1)
    if pitch then c:setPitch(pitch) end
    c:play()
end

function Audio.play(name, vol, pitch)
    fire(Audio.bank[name], vol, pitch)
end

function Audio.toggle()
    Audio.enabled = not Audio.enabled
    return Audio.enabled
end

return Audio
