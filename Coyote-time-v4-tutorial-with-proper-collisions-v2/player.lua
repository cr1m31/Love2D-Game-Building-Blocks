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
  gravity = 480,
  speed = 200,
  jumpForce = 200,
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

function checkCollision(aa, bb)
  return aa.x < bb.x + bb.width and
    aa.x + aa.width > bb.x and
    aa.y < bb.y + bb.height and
    aa.y + aa.height > bb.y
end

function checkTilesCollision()
  for i, tile in ipairs(tiles) do
    if checkCollision(player, tile) then
      return true
    end
  end
  return false
end


function movePlayer(dt)
  local oldPlayerX = player.x
  local oldPlayerY = player.y
  
  -- move player horizontally
  if love.keyboard.isDown("a") then
    player.x = player.x - player.speed * dt
  end
  
  if love.keyboard.isDown("d") then
    player.x = player.x + player.speed * dt
  end
  
  -- check horizontal collision
  if checkTilesCollision() then
    player.x = oldPlayerX
  end
  
  -- push player down, add gravity before moving his position
  addGravity(dt)
  
  player.y = player.y + player.velocity.y * dt
  
  if checkTilesCollision() then 
    -- !! NEED TO DIFFERENTIATE WHEN COLLIDING WITH CEILIING OR FLOOR !!
    
    player.y = oldPlayerY
    player.velocity.y = 0
  end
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
  
  -- debug forces
  love.graphics.print("velY : " .. player.velocity.y, 200, 300)
end

function love.keypressed(key, scan, isrepeat)
  if key == "space" then
    player.velocity.y = - player.jumpForce
  end
end


return playerMod