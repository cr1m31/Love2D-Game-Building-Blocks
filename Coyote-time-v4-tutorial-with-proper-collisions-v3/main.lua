io.stdout:setvbuf("no") -- sets print directly in console while playing

local playerModule = require("player")
local tilesModule = require("tiles")

function love.load()
  tilesModule.load()
  playerModule.load()
end

function love.update(dt)
  playerModule.update(dt)
end

function love.draw()
  playerModule.draw()
  tilesModule.draw()
end

function love.keypressed(key, scancode, isrepeat)
  playerModule.handleKeypressed(key)
end


