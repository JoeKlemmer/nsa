import "CoreLibs/graphics"

local gfx <const> = playdate.graphics
playdate.display.setRefreshRate(10)
local pixievalFont = gfx.font.new("whiteglove-stroked-table-12-15")

local displayHeight <const> = playdate.display.getHeight()
local displayWidth <const> = playdate.display.getWidth()

local synth = playdate.sound.synth.new(playdate.sound.kWaveSine)
math.randomseed(playdate.getSecondsSinceEpoch())

local meter = {
    x = displayWidth / 2,
    y = 0,
    w = 5,
    h = displayHeight,
    speed = 1,
    acceleration = 0.5,
}

local gameOver = false
local score = 0
local finalScore = 0

-- Main game update loop
function playdate.update()
    local time = playdate.getTime()
    if time.second / 60 then
        meter.speed += 0.1
        if not gameOver then
            score += 1
        end
    end

    -- Reset game on B button press
    if playdate.buttonJustPressed(playdate.kButtonB) then
        meter.x = displayWidth / 2
        meter.speed = 1
        meter.acceleration = 0.5
        score = 0
        gameOver = false
    end

    -- Move meter based on button input
    if playdate.buttonIsPressed(playdate.kButtonLeft) then
        meter.x -= 5
    end
    if playdate.buttonIsPressed(playdate.kButtonRight) then
        meter.x += 5
    end

    moveMeter()
    isHacked()

    -- Draw game over screen
    if gameOver then
        gfx.clear()
        gfx.drawText("The *NSA* has taken control of your device!", displayWidth / 2 - 160, displayHeight / 2 - 20)
        gfx.drawText("Final Score: *" .. finalScore .. "*", displayWidth / 2 - 65, displayHeight / 2)
        gfx.drawText("Press *B* to reset.", displayWidth / 2 - 80, displayHeight / 2 + 20)
        return
    end

    draw()
end

-- Draw the game elements
function draw()
    local bgImage = gfx.image.new("images/nsa-screen-bg")
    bgImage:draw(0, 0)

    gfx.fillRect(meter.x, meter.y, meter.w, meter.h)
    gfx.drawText("Score: " .. score, 10, 10)
end

-- Move the meter based on speed and acceleration
function moveMeter()
    local radians = math.rad(meter.acceleration)
    meter.x = meter.x + math.cos(radians) * meter.speed

    local direction = math.random(0, 1)
    meter.acceleration = 180 - meter.acceleration
    if direction == 0 then
        meter.x -= math.cos(radians) * meter.speed
    else
        meter.x += math.cos(radians) * meter.speed
    end
end

-- Check if the meter has reached the edges
function isHacked()
    if meter.x <= 0 or meter.x >= displayWidth then
        --playSFX("C4")
        meter.speed = 0
        meter.acceleration = 0
        finalScore = score
        gameOver = true
    end
end

-- Play sound effect
function playSFX(frequency)
    synth:playNote(frequency, 0.1, 0.25)
end
