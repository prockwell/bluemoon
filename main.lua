-- Lunar Tide -- a gravity-flip runner that rewards flipping on the beat.
local C = require "src.config"
local Player = require "src.player"
local World = require "src.world"
local Moon = require "src.moon"
local Stars = require "src.stars"
local Audio = require "src.audio"

local STATE = { MENU = "menu", PLAY = "play", DEAD = "dead" }
local game = {}

local function loadHigh()
    if love.filesystem.getInfo("highscore") then
        return tonumber(love.filesystem.read("highscore")) or 0
    end
    return 0
end

local function saveHigh(n)
    love.filesystem.write("highscore", tostring(math.floor(n)))
end

local function reset()
    game.player = Player.new()
    game.world = World.new()
    game.moon = Moon.new()
    game.score = 0
    game.mult = 1
    game.flash = 0
    game.shake = 0
    game.popup = 0      -- "on beat!" feedback timer
end

function love.load()
    love.graphics.setDefaultFilter("nearest", "nearest")
    Audio.load()
    game.fontBig = love.graphics.newFont(48)
    game.fontMed = love.graphics.newFont(24)
    game.fontSmall = love.graphics.newFont(16)
    game.stars = Stars.new()
    game.high = loadHigh()
    game.state = STATE.MENU
    reset()
end

local function flip()
    game.player:flip()
    Audio.play("flip")
end

function love.keypressed(key)
    if key == "escape" then love.event.quit() end
    if key == "m" then Audio.toggle() end

    if game.state == STATE.MENU then
        if key == "space" or key == "return" then
            game.state = STATE.PLAY
        end
    elseif game.state == STATE.PLAY then
        if key == "space" or key == "up" or key == "w" then
            flip()
        end
    elseif game.state == STATE.DEAD then
        if key == "space" or key == "return" or key == "r" then
            reset()
            game.state = STATE.PLAY
        end
    end
end

function love.mousepressed()
    if game.state == STATE.PLAY then flip() end
end

function love.update(dt)
    dt = math.min(dt, 1 / 30) -- guard against big hitches
    game.flash = math.max(0, game.flash - dt * 2)
    game.shake = math.max(0, game.shake - dt * 30)
    game.popup = math.max(0, game.popup - dt)

    local speed = game.state == STATE.PLAY and game.world.speed or C.START_SPEED
    game.stars:update(dt, speed)
    game.moon:update(dt)

    if game.state ~= STATE.PLAY then return end

    game.player:update(dt)
    game.world:update(dt)

    -- The multiplier is fed by shards and bleeds back toward x1 over time,
    -- so the score hook is "keep diving for shards to keep it high."
    game.mult = math.max(1, game.mult - dt * 0.35)

    game.score = game.score + game.world.speed * dt * 0.05 * game.mult
    local got = game.world:collect(C.PLAYER_X, game.player.y, game.player.r)
    if got > 0 then
        game.score = game.score + got * 40 * game.mult
        game.flash = math.max(game.flash, 0.2)
        Audio.play("shard", 0.7)
        local before = math.floor(game.mult)
        game.mult = math.min(game.mult + got, 9)
        if math.floor(game.mult) > before then
            game.popup = 0.6
            Audio.play("reward", 0.6)
        end
    end

    if game.world:hits(C.PLAYER_X, game.player.y, game.player.r) then
        game.shake = 16
        game.state = STATE.DEAD
        Audio.play("death")
        if game.score > game.high then
            game.high = game.score
            saveHigh(game.high)
        end
    end
end

local function drawHud()
    local pal = C.palette
    love.graphics.setFont(game.fontMed)
    love.graphics.setColor(pal.text)
    love.graphics.print("SCORE  " .. math.floor(game.score), 20, 14)

    love.graphics.setFont(game.fontSmall)
    love.graphics.setColor(pal.text[1], pal.text[2], pal.text[3], 0.7)
    love.graphics.printf("BEST  " .. math.floor(game.high), C.W - 220, 18, 200, "right")

    -- multiplier
    local m = math.floor(game.mult)
    local mc = m > 1 and pal.shard or pal.text
    love.graphics.setFont(game.fontMed)
    love.graphics.setColor(mc)
    love.graphics.print("x" .. m, 20, 44)

    if game.popup > 0 then
        love.graphics.setFont(game.fontMed)
        love.graphics.setColor(pal.shard[1], pal.shard[2], pal.shard[3], math.min(1, game.popup * 2))
        love.graphics.printf("x" .. m .. "!", 0, 120, C.W, "center")
    end
end

local function drawCenter(lines, font, y0)
    love.graphics.setFont(font)
    local pal = C.palette
    for i, l in ipairs(lines) do
        love.graphics.setColor(l.c or pal.text)
        love.graphics.printf(l.t, 0, y0 + (i - 1) * (font:getHeight() + 8), C.W, "center")
    end
end

function love.draw()
    local pal = C.palette
    love.graphics.clear(pal.bg)

    love.graphics.push()
    if game.shake > 0 then
        love.graphics.translate(
            love.math.random(-game.shake, game.shake) * 0.4,
            love.math.random(-game.shake, game.shake) * 0.4)
    end

    game.moon:draw()
    game.stars:draw()
    game.world:draw()
    if game.state ~= STATE.MENU then
        game.player:draw()
    end

    love.graphics.pop()

    -- beat flash overlay
    if game.flash > 0 then
        love.graphics.setColor(0.7, 0.85, 1.0, game.flash * 0.5)
        love.graphics.rectangle("fill", 0, 0, C.W, C.H)
    end

    if game.state == STATE.PLAY then
        drawHud()
    elseif game.state == STATE.MENU then
        drawCenter({
            { t = "LUNAR TIDE", c = pal.player },
        }, game.fontBig, 150)
        drawCenter({
            { t = "Tap SPACE to flip your gravity." },
            { t = "Dodge the spikes -- the safe surface always swaps." },
            { t = "Grab gold shards to build your x multiplier." },
            { t = "" },
            { t = "Press SPACE to begin", c = pal.shard },
            { t = "" },
            { t = "( M mutes sound )" },
        }, game.fontSmall, 250)
    elseif game.state == STATE.DEAD then
        love.graphics.setColor(0, 0, 0, 0.45)
        love.graphics.rectangle("fill", 0, 0, C.W, C.H)
        drawCenter({ { t = "WIPED OUT", c = pal.spike } }, game.fontBig, 150)
        drawCenter({
            { t = "Score  " .. math.floor(game.score) },
            { t = "Best   " .. math.floor(game.high), c = pal.shard },
            { t = "" },
            { t = "Press SPACE to fly again" },
        }, game.fontMed, 240)
    end
end
