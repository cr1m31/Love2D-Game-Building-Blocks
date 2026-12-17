io.stdout:setvbuf("no")

local playerModule = require("player")

function love.load()
  playerModule.load()
end

function love.update(dt)
  playerModule.update(dt)
end

function love.draw()
  playerModule.draw()
end

function love.keypressed(key, scancode, isrepeat)
  playerModule.handleKeyPressed(key)
end

