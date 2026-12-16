local playerMod = {}

local player = {
  x = 100,
  y = 100,
  width = 30,
  height = 50,
  velocity = {
    x = 0,
    y = 0,
  },
  gravity = 8,
}

local tiles = {}

local wall = {
  x = 0,
  y = 80,
  height = 200,
  width = 30,
}

local lowerPlatform = {
  x = 100,
  y = 300,
  width = love.graphics.getWidth() - 100,
  height = 30,
}

local ceilingPlatform = {
  x = 150,
  y = 200,
  width = love.graphics.getWidth() - 150,
  height = 30,
}

function playerMod.load()
  table.insert(tiles, 1, wall)
  table.insert(tiles, 2, lowerPlatform)
  table.insert(tiles, 3, ceilingPlatform)
end

function addGravity(dt)
  player.velocity.y = player.velocity.y + player.gravity * dt
end

function movePlayer(dt)
  -- push player down, add gravity before moving his position
  addGravity(dt)
  
  player.y = player.y + player.velocity.y * dt
end


function playerMod.update(dt)
  movePlayer(dt)
end

function drawTiles()
  for i, tile in ipairs(tiles) do
    love.graphics.rectangle("line", tile.x, tile.y, tile.width, tile.height)
  end
end

function playerMod.draw()
  love.graphics.rectangle("line", player.x, player.y, player.width, player.height)
  
  drawTiles()
end


return playerMod